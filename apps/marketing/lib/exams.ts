import data from "./exams.generated.json";

/** The exam catalogue (generated from the app's catalogue by tools/gen-tracks-sql.mts). */
export interface SiteExam {
  code: string;
  name: string;
  category: "school" | "entrance" | "university" | "government" | "professional" | "others";
  conductingBody: string;
  officialUrl: string;
  description: string;
  fullCourse: boolean;
  audience?: "adult" | "minor";
  pattern?: { mode: "omr" | "cbt"; questions: number; minutes: number; negative: boolean } | null;
}

export const EXAMS = data as SiteExam[];

export const CATEGORIES: { key: SiteExam["category"]; label: string; blurb: string }[] = [
  { key: "government", label: "Government jobs", blurb: "UPSC, SSC, banking, railways, state PSCs, defence, teaching and judiciary." },
  { key: "entrance", label: "Entrance exams", blurb: "JEE, NEET, CUET, CLAT and NDA." },
  { key: "university", label: "College and university", blurb: "Degree studies, GATE, CAT and placements." },
  { key: "professional", label: "Professional courses", blurb: "CA, CS, CMA, ACCA, UGC NET and NEET-PG." },
  { key: "school", label: "School", blurb: "Classes 1 to 12 and board exams." },
  { key: "others", label: "Study abroad and skills", blurb: "IELTS, GRE, GMAT, languages and certifications." },
];

export function examByCode(code: string): SiteExam | undefined {
  return EXAMS.find((e) => e.code === code);
}
