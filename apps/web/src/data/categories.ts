// Sample catalogue for the website. Later this comes from GET /api/v1/cms/categories.
// Sub-services are taken from the subcategory tables in the UI/UX spec.

export type Category = {
  slug: string;
  name: string;
  short: string;
  icon: string;
  pro: string; // what we call the professional, e.g. "plumber"
  heroText: string;
  covers: { title: string; text: string }[];
};

export const categories: Category[] = [
  {
    slug: "plumbing",
    name: "Plumbing",
    short: "Taps, drains, geysers and pipes.",
    icon: "/icons/wrench.svg",
    pro: "plumber",
    heroText: "Fix leaks, drains and geysers with verified professionals.",
    covers: [
      { title: "Tap and leak repair", text: "Dripping or broken taps." },
      { title: "Drain blocked", text: "Sinks, floors and bathrooms." },
      { title: "Geyser", text: "Fitting and repair." },
    ],
  },
  {
    slug: "electrical",
    name: "Electrical",
    short: "Wiring, fans, switches and lighting.",
    icon: "/icons/home-blue.svg",
    pro: "electrician",
    heroText: "Sort out wiring faults, tripping breakers and fans with verified electricians.",
    covers: [
      { title: "Wiring faults", text: "Short circuits and burning wires." },
      { title: "Switches and sockets", text: "Loose, sparking or broken points." },
      { title: "Fans and lighting", text: "Repair and installation." },
    ],
  },
  {
    slug: "ac-repair",
    name: "AC repair",
    short: "Servicing and repairs.",
    icon: "/icons/home-blue.svg",
    pro: "technician",
    heroText: "Get your AC serviced or repaired by verified technicians.",
    covers: [
      { title: "AC not cooling", text: "Fault finding and gas charging." },
      { title: "Servicing", text: "Filter and deep cleaning." },
      { title: "Water leaks and noise", text: "Drain line and fan motor issues." },
    ],
  },
  {
    slug: "carpentry",
    name: "Carpentry",
    short: "Doors, shelves and fittings.",
    icon: "/icons/wrench.svg",
    pro: "carpenter",
    heroText: "Repair doors, furniture and cupboards with verified carpenters.",
    covers: [
      { title: "Doors and windows", text: "Stuck or damaged frames." },
      { title: "Furniture repair", text: "Chairs, beds and tables." },
      { title: "Locks and hinges", text: "Fixing or replacing fittings." },
    ],
  },
  {
    slug: "painting",
    name: "Painting",
    short: "Walls, ceilings and touch-ups.",
    icon: "/icons/home-blue.svg",
    pro: "painter",
    heroText: "Refresh rooms, walls and woodwork with verified painters.",
    covers: [
      { title: "Interior painting", text: "Rooms and ceilings." },
      { title: "Wall finishing", text: "Putty and texture work." },
      { title: "Touch-ups", text: "Small repaints and patches." },
    ],
  },
  {
    slug: "cleaning",
    name: "Cleaning",
    short: "Deep clean for homes.",
    icon: "/icons/home-blue.svg",
    pro: "cleaner",
    heroText: "Book regular or deep cleaning from verified cleaners.",
    covers: [
      { title: "Deep cleaning", text: "Whole home, top to bottom." },
      { title: "Kitchen cleaning", text: "Grease, hob and chimney." },
      { title: "Bathroom cleaning", text: "Tiles and descaling." },
    ],
  },
];

export function getCategory(slug: string) {
  return categories.find((c) => c.slug === slug);
}

// "a plumber" / "an electrician"
export function withArticle(word: string) {
  return /^[aeiou]/i.test(word) ? `an ${word}` : `a ${word}`;
}
