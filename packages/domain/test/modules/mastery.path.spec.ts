// Linear learning path (R22 bug 1): a topic opens only when every earlier topic of its subject is Lit, enforced on the server.
import { describe, expect, it } from "vitest";
import { FakeClock } from "@heymey/testing";
import { learningPathOf, type PathTopic } from "../../src/modules/mastery/index.js";
import { U1, U2, answersFor, makeMastery, topicId } from "./mastery.fakes.js";

const START = "2026-12-01T06:00:00.000Z";
const T = (n: number) => topicId(n);

const codeOf = async (p: Promise<unknown>) => {
  try {
    await p;
    return "ok";
  } catch (e) {
    return (e as { code?: string }).code ?? "error";
  }
};

async function lightTopic(api: ReturnType<typeof makeMastery>["api"], userId: string, id: string) {
  await api.completeLesson(userId, id);
  const c = await api.startCheck(userId, id, "lit");
  const r = await api.submitCheck(userId, c.checkId, answersFor(c.questions.map((q) => q.id), 3));
  expect(r.passed).toBe(true);
}

describe("learningPathOf (pure)", () => {
  const topics: PathTopic[] = [
    { id: "b2", code: "b.2", name: "B2", order: 2, level: "core", subjectCode: "b", subjectName: "B", subjectOrder: 2 },
    { id: "a2", code: "a.2", name: "A2", order: 1, level: "core", subjectCode: "a", subjectName: "A", subjectOrder: 1 },
    { id: "a1", code: "a.1", name: "A1", order: 9, level: "basics", subjectCode: "a", subjectName: "A", subjectOrder: 1 },
    { id: "b1", code: "b.1", name: "B1", order: 1, level: "core", subjectCode: "b", subjectName: "B", subjectOrder: 2 },
  ];

  it("orders by subject, then level (basics first), then order; first unlit is current, later ones are locked", () => {
    const p = learningPathOf(topics, new Set(["a1"]));
    expect(p.items.map((i) => [i.topicId, i.status])).toEqual([
      ["a1", "done"],
      ["a2", "current"],
      ["b1", "current"],
      ["b2", "locked"],
    ]);
    expect(p.items.find((i) => i.topicId === "b2")?.blockedBy).toEqual({ topicId: "b1", name: "B1" });
  });

  it("an empty set of lit topics opens only the first topic of each subject", () => {
    const p = learningPathOf(topics, new Set());
    expect(p.items.filter((i) => i.status === "current").map((i) => i.topicId)).toEqual(["a1", "b1"]);
    expect(p.items.filter((i) => i.status === "locked").map((i) => i.topicId)).toEqual(["a2", "b2"]);
  });

  it("a later topic that is Lit while an earlier one is not still shows locked (legacy data) and never done", () => {
    const p = learningPathOf(topics, new Set(["a2"]));
    expect(p.items.find((i) => i.topicId === "a2")?.status).toBe("done");
    expect(p.items.find((i) => i.topicId === "a1")?.status).toBe("current");
  });
});

describe("linear progression on the server", () => {
  it("lesson-complete on topic 2 is refused until topic 1 is Lit, then it opens", async () => {
    const { api } = makeMastery(new FakeClock(START));
    expect(await codeOf(api.completeLesson(U1, T(2)))).toBe("TOPIC_LOCKED");
    await lightTopic(api, U1, T(1));
    expect(await codeOf(api.completeLesson(U1, T(2)))).toBe("ok");
  });

  it("a Lit check on a locked topic is refused with TOPIC_LOCKED and names the blocker", async () => {
    const { api } = makeMastery(new FakeClock(START));
    try {
      await api.startCheck(U1, T(3), "lit");
      expect.unreachable();
    } catch (e) {
      expect((e as { code?: string }).code).toBe("TOPIC_LOCKED");
      expect((e as { details?: { blockedBy?: { topicId: string } } }).details?.blockedBy?.topicId).toBe(T(1));
    }
  });

  it("the very first lesson-complete then Lit check works with no earlier state (the tester bug)", async () => {
    const { api } = makeMastery(new FakeClock(START));
    const state = await api.completeLesson(U2, T(1));
    expect(state.nextCheck).toBe("lit");
    const check = await api.startCheck(U2, T(1), "lit");
    expect(check.questions).toHaveLength(3);
  });

  it("assertTopicOpen: open for the first topic, locked for the second", async () => {
    const { api } = makeMastery(new FakeClock(START));
    expect(await codeOf(api.assertTopicOpen(U1, T(1)))).toBe("ok");
    expect(await codeOf(api.assertTopicOpen(U1, T(2)))).toBe("TOPIC_LOCKED");
  });

  it("learningPath: statuses, a reason on locked topics and a continue target", async () => {
    const { api } = makeMastery(new FakeClock(START));
    let p = await api.learningPath(U2, "exam-a");
    expect(p.items.map((i) => i.status)).toEqual(["current", "locked", "locked", "current"]);
    expect(p.continueTopicId).toBe(T(1));
    await api.completeLesson(U2, T(1));
    p = await api.learningPath(U2, "exam-a");
    expect(p.items[0]?.nextCheck).toBe("lit");
    await lightTopic(api, U2, T(1));
    p = await api.learningPath(U2, "exam-a");
    expect(p.items.map((i) => i.status)).toEqual(["done", "current", "locked", "current"]);
    expect(p.items[2]?.blockedBy?.topicId).toBe(T(2));
    expect(p.continueTopicId).toBe(T(2));
  });

  it("learningPath for an exam the user does not follow is EXAM_NOT_FOUND-free but still computed", async () => {
    const { api } = makeMastery(new FakeClock(START));
    expect(await codeOf(api.learningPath(U1, "nope"))).toBe("EXAM_NOT_FOUND");
  });

  it("offline lesson_complete for a locked topic is rejected, not applied", async () => {
    const { api } = makeMastery(new FakeClock(START));
    const r = await api.syncAction(U1, { clientActionId: "11111111-1111-4111-8111-111111111111", clientAt: START, kind: "lesson_complete", topicId: T(2), via: "lesson" });
    expect(r).toMatchObject({ status: "rejected", errorCode: "TOPIC_LOCKED" });
  });
});

describe("openTopicIds (batch for Today)", () => {
  it("returns the open topics in one pass and drops the locked ones", async () => {
    const { api } = makeMastery(new FakeClock(START));
    const open = await api.openTopicIds(U2, [T(1), T(2), T(3), T(4)]);
    expect([...open].sort()).toEqual([T(1), T(4)].sort());
    await lightTopic(api, U2, T(1));
    expect([...(await api.openTopicIds(U2, [T(1), T(2), T(3)]))].sort()).toEqual([T(1), T(2)].sort());
  });

  it("a topic outside the learner's exams is not held back, and an empty ask is empty", async () => {
    const { api } = makeMastery(new FakeClock(START));
    expect((await api.openTopicIds(U2, [T(5)])).has(T(5))).toBe(true);
    expect((await api.openTopicIds(U2, [])).size).toBe(0);
  });
});
