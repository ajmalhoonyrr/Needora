import type { Tone } from "./admin";

// Shapes of /api/v1/admin/ai/* (A-07..A-09, A-31..A-34)

export type AiRequest = {
  id: string;
  code: string;
  text: string;
  language: string;
  category: string | null;
  confidence: number | null;
  decision: "SUGGEST" | "CHOOSE" | "MANUAL" | null;
  risk_types: string[];
  urgency: string | null;
  customer_category: string | null;
  corrected_category: string | null;
  review_status: "NONE" | "PENDING" | "RESOLVED";
  review_decision: string | null;
  created_at: string;
};

export type Guess = { slug: string; name: string; confidence: number };

export type AiRequestDetail = AiRequest & {
  guesses: Guess[];
  questions: { text: string; options: string[] }[];
  model_version: string;
  llm_used: boolean;
  latency_ms: number;
  customer: { id: string; name: string };
  job: { id: string; code: string; status: string } | null;
  review_note: string | null;
  reviewed_by: string | null;
  reviewed_at: string | null;
};

export type AiModels = {
  classifier: {
    version: string;
    ready: boolean;
    enabled: boolean;
    metrics: {
      trained_at?: string;
      rows?: { train: number };
      test_macro_f1?: number;
      test_accuracy?: number;
      test_top2_accuracy?: number;
      high_confidence?: { accuracy: number | null };
      per_class?: Record<string, { precision: number; recall: number; f1: number }>;
    };
  };
  llm: { model: string; configured: boolean; enabled: boolean };
  last_30_days: { requests: number; customer_answered: number; agreed: number | null; llm_used: number };
  pending_reviews: number;
};

export type AiTestResult = {
  decision: "SUGGEST" | "CHOOSE" | "MANUAL";
  emergency: boolean;
  risk_types: string[];
  guesses: Guess[];
  knowledge: { id: string; title: string; score: number }[];
};

export type KnowledgeItem = {
  id: string;
  title: string;
  body: string;
  tags: string;
  source: string;
  language: string;
  category: string;
  status: "DRAFT" | "PUBLISHED" | "RETIRED";
  updated_at: string;
};

export const knowledgeTone: Record<KnowledgeItem["status"], Tone> = { DRAFT: "amber", PUBLISHED: "green", RETIRED: "blue" };

export function percent(value: number | null | undefined) {
  return value == null ? "-" : `${Math.round(value * 100)}%`;
}

export function languageName(code: string) {
  return { en: "English", ur: "Urdu", roman: "Roman Urdu" }[code] ?? code;
}

export function reviewReason(r: AiRequest) {
  if (r.risk_types.length) return "Safety";
  if (r.customer_category && r.customer_category !== r.category) return "Changed by customer";
  return r.decision === "MANUAL" ? "Low confidence" : "Sent by staff";
}

export function requestFilter(r: AiRequest) {
  return reviewReason(r) === "Sent by staff" ? "" : reviewReason(r);
}

export function reviewTone(r: AiRequest): Tone {
  return { NONE: "blue", PENDING: "amber", RESOLVED: "green" }[r.review_status] as Tone;
}
