// Placeholder legal text. Must be replaced with reviewed copy before launch.
// Versions should match the consent versions used in the apps.

export type LegalDoc = {
  slug: string;
  title: string;
  version: string;
  effective: string;
  sections: { heading: string; body: string }[];
};

export const legalDocs: LegalDoc[] = [
  {
    slug: "terms",
    title: "Terms of Use",
    version: "0.1",
    effective: "December 2026",
    sections: [
      {
        heading: "Using Needora",
        body: "Needora connects customers with independent professionals. By using the app you agree to these terms.",
      },
      { heading: "Accounts", body: "You must give accurate details and keep your account secure." },
      { heading: "Jobs and payments", body: "Job details, quotes and payments are recorded in the app." },
      { heading: "Disputes", body: "Either side may raise an issue, which our team reviews." },
      { heading: "Changes", body: "We may update these terms and will show the latest version here." },
    ],
  },
  {
    slug: "privacy",
    title: "Privacy Policy",
    version: "0.1",
    effective: "December 2026",
    sections: [
      {
        heading: "What we collect",
        body: "Your name, phone number, address and the details and photos you add to a request.",
      },
      { heading: "Why we use it", body: "To match you with a professional, run the job and keep a record of it." },
      {
        heading: "Who can see it",
        body: "Your contact details are shared with a professional only after they accept your job.",
      },
      { heading: "Your choices", body: "You can update your details in the app or ask us to delete your account." },
      { heading: "Changes", body: "We may update this policy and will show the latest version here." },
    ],
  },
  {
    slug: "professional-agreement",
    title: "Professional Agreement",
    version: "0.1",
    effective: "December 2026",
    sections: [
      {
        heading: "Joining",
        body: "Professionals apply with their trade and area and upload documents for review.",
      },
      { heading: "Verification", body: "Only verified professionals receive requests in the categories they are approved for." },
      { heading: "Quotes and work", body: "Quotes must be shown to the customer and approved before work starts." },
      { heading: "Ratings", body: "Customers rate each finished job. Ratings build your trust score." },
    ],
  },
  {
    slug: "community-guidelines",
    title: "Community Guidelines",
    version: "0.1",
    effective: "December 2026",
    sections: [
      { heading: "Be respectful", body: "Treat customers and professionals politely in chat and at the job." },
      { heading: "Be honest", body: "Describe problems and quotes clearly and accurately." },
      { heading: "Stay safe", body: "Follow the safety checks shown in the app for higher-risk jobs." },
      { heading: "Report problems", body: "Use Report an issue in the app if something goes wrong." },
    ],
  },
  {
    slug: "cancellation-policy",
    title: "Cancellation and Dispute Policy",
    version: "0.1",
    effective: "December 2026",
    sections: [
      { heading: "Before the job starts", body: "You can cancel a request before the job starts. Rules are shown in the app." },
      { heading: "After the job starts", body: "Raise an issue from the job screen and our team will help." },
      { heading: "Disputes", body: "Either side may raise an issue, which our team reviews." },
    ],
  },
];

export function getLegalDoc(slug: string) {
  return legalDocs.find((d) => d.slug === slug);
}
