import { z } from "../zod.js";

/** `notifications` (blueprint §19.8 Q78, §17.1 step 11, §6, §36): tokens, alert settings, budget, quiet hours. */

export const RegisterPushTokenBody = z
  .object({
    deviceId: z.string().min(8).max(128),
    platform: z.enum(["android", "ios"]),
    token: z.string().min(16).max(4096),
  })
  .openapi("RegisterPushTokenBody");

export const PushTokenAck = z.object({ deviceId: z.string(), registeredAt: z.iso.datetime() }).openapi("PushTokenAck");

/** Minutes after midnight, Asia/Kolkata. */
const MinuteOfDay = z.number().int().min(0).max(1439);

export const AlertSettings = z
  .object({
    studyReminders: z.boolean(),
    examAlerts: z.boolean(),
    /** Offers are opt-in only and also need the `offers` consent (§17.1 step 8, §19.8 Q78). */
    offers: z.boolean(),
    /** New-follower pushes. On by default; older apps that do not send it keep it on. */
    socialAlerts: z.boolean().default(true),
    quietHours: z.object({ enabled: z.boolean(), startMinute: MinuteOfDay, endMinute: MinuteOfDay }),
    morningAlertMinute: MinuteOfDay,
    /** Non-exam alerts per IST day (max 3, §19.8 Q78). */
    dailyLimit: z.number().int().min(0).max(3),
  })
  .openapi("AlertSettings");

export const PutAlertSettingsBody = AlertSettings.openapi("PutAlertSettingsBody");

/** One thing in the in-app inbox (r22), such as a new follower. Display names only. */
export const Notice = z
  .object({
    id: z.uuid(),
    kind: z.enum(["new_follower"]),
    /** The person who caused it, when there is one. The app opens their profile. */
    actorId: z.uuid().nullable(),
    title: z.string(),
    body: z.string(),
    createdAt: z.iso.datetime(),
    read: z.boolean(),
  })
  .openapi("Notice");

export const NoticePage = z
  .object({ items: z.array(Notice), nextCursor: z.string().nullable(), unread: z.number().int().min(0) })
  .openapi("NoticePage");

export const NoticesRead = z.object({ marked: z.number().int().min(0) }).openapi("NoticesRead");
