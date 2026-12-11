import type { Tone } from "./admin";

// AI operations and knowledge base (A-07, A-08, A-09, A-31..A-34).
// Demo records until the admin AI endpoints are live. Gemini keys stay on the
// server, so nothing in here (or on screen) ever holds a secret.

// ---- A-07 requests + A-31 case detail ----

export type AiRequest = {
  id: string;
  title: string; // short label used in the review queue
  text: string;
  photos: number;
  language: string;
  submitted: string;
  category: string; // "Plumbing / Tap leak"
  confidence: number;
  urgency: string;
  urgencyConfidence: number;
  safetyFlag: "None" | "Possible";
  reviewed: "Auto" | "Pending" | "Corrected";
  status: "Resolved" | "Review" | "Escalated";
  filter?: "Low confidence" | "Corrected" | "Escalated";
  model: string;
  prompt: string;
  latency: string;
  customerId: string;
};

export const requestStatusTone: Record<AiRequest["status"], Tone> = { Resolved: "green", Review: "amber", Escalated: "red" };

export function confidenceTone(value: number): Tone {
  if (value >= 80) return "green";
  if (value >= 65) return "amber";
  return "red";
}

// label shown next to a confidence score on the case screen
export function confidenceLabel(value: number) {
  return value >= 80 ? "High" : "Check";
}

export const aiRequests: AiRequest[] = [
  {
    id: "REQ-2041",
    title: "Kitchen tap",
    text: "Kitchen tap leaking under sink",
    photos: 2,
    language: "English",
    submitted: "Today 10:42",
    category: "Plumbing / Tap leak",
    confidence: 94,
    urgency: "Medium",
    urgencyConfidence: 71,
    safetyFlag: "None",
    reviewed: "Auto",
    status: "Resolved",
    model: "gemini-2.5-flash",
    prompt: "v3.2",
    latency: "1.8 s",
    customerId: "CUS-0412",
  },
  {
    id: "REQ-2040",
    title: "Electrical wiring",
    text: "Bedroom socket sparks when the fan is switched on",
    photos: 1,
    language: "Roman Urdu",
    submitted: "Today 10:35",
    category: "Electrical / Wiring",
    confidence: 61,
    urgency: "High",
    urgencyConfidence: 82,
    safetyFlag: "Possible",
    reviewed: "Pending",
    status: "Review",
    filter: "Low confidence",
    model: "gemini-2.5-flash",
    prompt: "v3.2",
    latency: "2.4 s",
    customerId: "CUS-0418",
  },
  {
    id: "REQ-2039",
    title: "AC not cooling",
    text: "AC runs but the air is not cold",
    photos: 0,
    language: "English",
    submitted: "Today 10:22",
    category: "AC / Not cooling",
    confidence: 88,
    urgency: "Low",
    urgencyConfidence: 84,
    safetyFlag: "None",
    reviewed: "Auto",
    status: "Resolved",
    model: "gemini-2.5-flash",
    prompt: "v3.2",
    latency: "1.6 s",
    customerId: "CUS-0431",
  },
  {
    id: "REQ-2037",
    title: "Water heater",
    text: "Geyser not heating, photo attached",
    photos: 1,
    language: "Urdu",
    submitted: "Today 09:58",
    category: "Plumbing / Geyser",
    confidence: 54,
    urgency: "Medium",
    urgencyConfidence: 66,
    safetyFlag: "None",
    reviewed: "Pending",
    status: "Review",
    filter: "Low confidence",
    model: "gemini-2.5-flash",
    prompt: "v3.2",
    latency: "2.1 s",
    customerId: "CUS-0447",
  },
  {
    id: "REQ-2033",
    title: "Ceiling fan",
    text: "Ceiling fan wobbles and makes noise",
    photos: 0,
    language: "English",
    submitted: "Today 09:20",
    category: "Carpentry / Fixing",
    confidence: 69,
    urgency: "Low",
    urgencyConfidence: 80,
    safetyFlag: "None",
    reviewed: "Pending",
    status: "Review",
    model: "gemini-2.5-flash",
    prompt: "v3.2",
    latency: "1.9 s",
    customerId: "CUS-0452",
  },
];

// A-07 table rows (Figma shows these three)
export const requestRows = aiRequests.filter((r) => ["REQ-2041", "REQ-2040", "REQ-2039"].includes(r.id));

export function getAiRequest(id: string) {
  return aiRequests.find((r) => r.id === id);
}

// ---- A-08 review queue ----

export const reviewStats: { label: string; value: string; note?: string; tone: Tone; icon: "alert" | "chart" | "star" }[] = [
  { label: "Waiting", value: "14", note: "3 high risk", tone: "red", icon: "alert" },
  { label: "Avg wait", value: "18 min", tone: "amber", icon: "chart" },
  { label: "Resolved today", value: "42", tone: "green", icon: "star" },
];

export const reviewCases: { id: string; title: string; reason: string; risk: "High risk" | "Review"; waitingMin: number }[] = [
  { id: "REQ-2040", title: "Electrical wiring", reason: "Confidence 61% · possible safety risk", risk: "High risk", waitingMin: 34 },
  { id: "REQ-2037", title: "Water heater", reason: "Photo unclear · low confidence", risk: "Review", waitingMin: 22 },
  { id: "REQ-2033", title: "Ceiling fan", reason: "Category mismatch suggested", risk: "Review", waitingMin: 9 },
];

// ---- A-32 registry (Gemini is the approved provider) ----

export const registry: { name: string; provider: string; version: string; use: string; status: "Active" | "Draft" }[] = [
  { name: "Request classifier", provider: "Gemini 2.5 Flash", version: "v3.2", use: "Category", status: "Active" },
  { name: "Urgency scorer", provider: "Gemini 2.5 Flash", version: "v1.4", use: "Urgency", status: "Active" },
  { name: "Chat reply", provider: "Gemini 2.5 Flash-Lite", version: "v0.9", use: "Draft", status: "Draft" },
];

// ---- A-33 thresholds ----

export const thresholds = { minConfidence: "70", keywords: "gas, fire, shock", autoReview: "60", maxPhotos: "6" };

// ---- A-09 / A-34 knowledge base ----

export type KnowledgeItem = {
  id: string;
  title: string;
  category: string;
  language: string;
  index: "Indexed" | "Queued";
  updated: string;
  status: "Published" | "Draft" | "Retired";
  tags: string;
  body: string;
};

export const kbStatusTone: Record<KnowledgeItem["status"], Tone> = { Published: "green", Draft: "amber", Retired: "red" };

export const knowledgeItems: KnowledgeItem[] = [
  {
    id: "KB-101",
    title: "Leaking tap basics",
    category: "Plumbing",
    language: "EN / UR",
    index: "Indexed",
    updated: "Today",
    status: "Published",
    tags: "tap, leak, washer",
    body: "Turn off the water supply under the sink, then check the washer for wear. A worn washer is the most common cause of a dripping tap.",
  },
  {
    id: "KB-102",
    title: "Tripping breaker guide",
    category: "Electrical",
    language: "EN",
    index: "Indexed",
    updated: "Yesterday",
    status: "Published",
    tags: "breaker, trip, overload",
    body: "If the breaker trips again right after reset, unplug heavy appliances and call an electrician. Do not hold the switch up.",
  },
  {
    id: "KB-103",
    title: "Gas smell safety",
    category: "Safety",
    language: "EN / UR",
    index: "Queued",
    updated: "2 d ago",
    status: "Draft",
    tags: "gas, smell, safety",
    body: "Close the main gas valve, open the windows and do not use any switch. Leave the house and contact support.",
  },
];

// blank draft used by /admin/ai/knowledge/new
export const newKnowledgeItem: KnowledgeItem = {
  id: "new",
  title: "",
  category: "",
  language: "EN",
  index: "Queued",
  updated: "—",
  status: "Draft",
  tags: "",
  body: "",
};

export function getKnowledgeItem(id: string) {
  if (id === "new") return newKnowledgeItem;
  return knowledgeItems.find((k) => k.id === id);
}

export const kbCategories = ["Plumbing", "Electrical", "AC repair", "Carpentry", "Painting", "Cleaning", "Safety"];
export const kbStatuses = ["Draft", "Published", "Retired"];

// chunks the retrieval test searches (the real search uses Gemini embeddings)
export const retrievalChunks = [
  { title: "Stop a leaking tap", text: "tap dripping leak night washer turn off supply" },
  { title: "Washer replacement", text: "replace tap washer dripping worn rubber" },
  { title: "Tripping breaker guide", text: "breaker trip overload electrician switch" },
  { title: "Gas smell safety", text: "gas smell valve windows leave house" },
];

// first result shown before the admin runs their own query
export const sampleRetrieval = {
  query: "tap dripping at night",
  matches: [
    { title: "Stop a leaking tap", score: 0.91 },
    { title: "Washer replacement", score: 0.78 },
  ],
};

// ---- bottom cards (Recent activity + Related records) ----

export const caseActivity = [
  { title: "Request received", text: "Customer sent text and photos", meta: "2 min ago" },
  { title: "AI result ready", text: "Category and urgency predicted", meta: "18 min ago" },
  { title: "Status updated", text: "Moved to the next stage", meta: "1 h ago" },
  { title: "Note added", text: "Internal comment saved", meta: "3 h ago" },
];

export function caseRelated(requestId: string, customerId: string) {
  return [
    { title: "Customer", text: "Open the customer profile", meta: "View", href: `/admin/customers/${customerId}` },
    { title: "Professional", text: "Open the professional profile", meta: "View", href: "/admin/professionals" },
    { title: "AI analysis", text: "Open the request analysis", meta: "View", href: `/admin/ai/${requestId}` },
    { title: "Payment", text: "Open the transaction", meta: "Open", href: "/admin/payments" },
  ];
}

export const configActivity = [
  { title: "Draft saved", text: "By an AI reviewer", meta: "2 min ago" },
  { title: "Change reviewed", text: "By a second approver", meta: "18 min ago" },
  { title: "Version published", text: "Live in all apps", meta: "1 h ago" },
  { title: "Audit entry", text: "Recorded automatically", meta: "3 h ago" },
];

export const configRelated = [
  { title: "Version history", text: "Open earlier versions", meta: "View", href: "/admin/ai/models" },
  { title: "Safety rules", text: "Thresholds and keywords", meta: "View", href: "/admin/ai/safety" },
  { title: "Audit trail", text: "See every change", meta: "View", href: "/admin/staff" },
  { title: "Knowledge base", text: "Articles the AI can use", meta: "Open", href: "/admin/ai/knowledge" },
];
