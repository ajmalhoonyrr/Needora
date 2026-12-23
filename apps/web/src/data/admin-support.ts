import type { Tone } from "./admin";

// Shapes and colours for the support screens.

export type ApiTicket = {
  id: string;
  code: string;
  topic: string;
  subject: string;
  status: string;
  priority: string;
  user: string | null;
  user_id: string;
  created_at: string;
};

export type ApiTicketDetail = Omit<ApiTicket, "user"> & {
  job_id: string | null;
  user: { id: string; full_name: string | null; phone: string; roles: string[] };
  messages: { id: string; body: string; from_staff: boolean; attachments: string[]; created_at: string }[];
};

export type ApiLead = {
  id: string;
  kind: string;
  name: string;
  phone: string | null;
  email: string | null;
  city: string | null;
  category: string | null;
  company: string | null;
  message: string;
  extra: Record<string, string>;
  status: string;
  created_at: string;
};

export const leadStatuses = ["NEW", "CONTACTED", "CONVERTED", "CLOSED"];

export function supportTone(status: string): Tone {
  if (status === "OPEN" || status === "NEW") return "amber";
  if (status === "ANSWERED" || status === "CONVERTED") return "green";
  return "blue";
}
