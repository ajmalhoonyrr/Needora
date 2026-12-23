// Built-in help articles. Questions added in the admin portal show under them (MoreQuestions).

export type HelpTopic = {
  slug: string;
  name: string;
  text: string;
  icon: string;
};

export type Article = {
  slug: string;
  topic: string;
  question: string;
  summary: string;
  sections: { heading: string; body: string }[];
  related: string[];
};

export const topics: HelpTopic[] = [
  { slug: "getting-started", name: "Getting started", text: "Create an account and send a request.", icon: "/icons/home-blue.svg" },
  { slug: "payments", name: "Payments", text: "Pay, refunds and receipts.", icon: "/icons/wallet.svg" },
  { slug: "jobs", name: "Jobs", text: "Quotes, tracking and cancelling.", icon: "/icons/clock.svg" },
  { slug: "account", name: "Account", text: "Profile and settings.", icon: "/icons/user.svg" },
  { slug: "safety", name: "Safety", text: "Verification and reporting.", icon: "/icons/shield.svg" },
  { slug: "professionals", name: "Professionals", text: "Joining and getting paid.", icon: "/icons/chat.svg" },
];

export const articles: Article[] = [
  {
    slug: "how-do-i-pay-for-a-job",
    topic: "payments",
    question: "How do I pay for a job?",
    summary: "You can pay through the app once the job is marked complete.",
    sections: [
      {
        heading: "Paying in the app",
        body: "After the professional marks the job complete, open the job and choose a payment method.",
      },
      {
        heading: "If something looks wrong",
        body: "Report the issue from the job screen before paying and our team will review it.",
      },
      { heading: "Receipts", body: "A receipt is available in the app once the payment is recorded." },
    ],
    related: ["refunds", "cancelling-a-job", "how-do-i-report-a-problem"],
  },
  {
    slug: "how-do-i-report-a-problem",
    topic: "safety",
    question: "How do I report a problem?",
    summary: "Open the job in the app and choose Report an issue.",
    sections: [
      { heading: "From the job screen", body: "Open the job in the app and choose Report an issue." },
      { heading: "What happens next", body: "Either side may raise an issue, which our team reviews." },
    ],
    related: ["refunds", "how-do-i-pay-for-a-job", "are-professionals-verified"],
  },
  {
    slug: "how-do-i-change-my-number",
    topic: "account",
    question: "How do I change my number?",
    summary: "Go to Profile, then Settings.",
    sections: [{ heading: "Changing your number", body: "Go to Profile, then Settings." }],
    related: ["how-do-i-request-a-service", "how-do-i-report-a-problem", "how-do-i-pay-for-a-job"],
  },
  {
    slug: "refunds",
    topic: "payments",
    question: "Refunds",
    summary: "How refunds are reviewed.",
    sections: [
      {
        heading: "How refunds are reviewed",
        body: "Report the issue from the job screen. Our team reviews both sides before any refund is decided.",
      },
    ],
    related: ["how-do-i-pay-for-a-job", "how-do-i-report-a-problem", "cancelling-a-job"],
  },
  {
    slug: "cancelling-a-job",
    topic: "jobs",
    question: "Cancelling a job",
    summary: "Before and after work starts.",
    sections: [
      { heading: "Before work starts", body: "You can cancel a request before the job starts. Rules are shown in the app." },
      { heading: "After work starts", body: "Raise an issue from the job screen and our team will help." },
    ],
    related: ["refunds", "how-do-i-pay-for-a-job", "what-if-no-one-is-available"],
  },
  {
    slug: "how-do-i-request-a-service",
    topic: "getting-started",
    question: "How do I request a service?",
    summary: "Open the app, describe the problem and send your request.",
    sections: [
      { heading: "Sending a request", body: "Open the app, describe the problem and send your request." },
      { heading: "Adding details", body: "Add a short note and photos so the right professional is matched." },
    ],
    related: ["what-if-no-one-is-available", "can-i-chat-with-the-professional", "how-do-i-pay-for-a-job"],
  },
  {
    slug: "what-if-no-one-is-available",
    topic: "jobs",
    question: "What if no one is available?",
    summary: "We widen the search and tell you if no match is found.",
    sections: [{ heading: "No match found", body: "We widen the search and tell you if no match is found." }],
    related: ["how-do-i-request-a-service", "cancelling-a-job", "can-i-chat-with-the-professional"],
  },
  {
    slug: "can-i-chat-with-the-professional",
    topic: "jobs",
    question: "Can I chat with the professional?",
    summary: "Yes, chat is available inside the app once a job is accepted.",
    sections: [{ heading: "In-app chat", body: "Yes, chat is available inside the app once a job is accepted." }],
    related: ["how-do-i-request-a-service", "how-do-i-report-a-problem", "how-do-i-pay-for-a-job"],
  },
  {
    slug: "are-professionals-verified",
    topic: "safety",
    question: "Are professionals verified?",
    summary: "Professionals submit documents that our team reviews before they go live.",
    sections: [
      {
        heading: "Document review",
        body: "Professionals submit documents that our team reviews before they go live.",
      },
      { heading: "What we check", body: "Identity check, trade documents and a second-reviewer approval." },
    ],
    related: ["how-do-i-report-a-problem", "how-do-i-join-as-a-professional", "refunds"],
  },
  {
    slug: "how-do-i-join-as-a-professional",
    topic: "professionals",
    question: "How do I join as a professional?",
    summary: "Share your trade and area, upload your documents and wait for approval.",
    sections: [
      { heading: "Applying", body: "Share your trade and area, then upload your documents." },
      { heading: "Getting approved", body: "Our team reviews your profile. Once approved you receive matched requests." },
    ],
    related: ["are-professionals-verified", "how-do-i-pay-for-a-job", "how-do-i-report-a-problem"],
  },
];

// shown on the help centre before any search
export const popularSlugs = [
  "how-do-i-request-a-service",
  "how-do-i-pay-for-a-job",
  "how-do-i-report-a-problem",
  "cancelling-a-job",
  "are-professionals-verified",
  "how-do-i-change-my-number",
];

export function getArticle(slug: string) {
  return articles.find((a) => a.slug === slug);
}
