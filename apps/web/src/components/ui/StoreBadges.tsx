"use client";

import { useState } from "react";
import ComingSoonDialog from "@/components/ui/ComingSoonDialog";
import { storeLinks } from "@/data/site";

function AppleIcon() {
  return (
    <svg width="24" height="24" viewBox="0 0 24 24" fill="currentColor" aria-hidden="true">
      <path d="M16.37 1.43c0 1.14-.49 2.27-1.18 3.08-.74.9-1.99 1.57-2.99 1.57-.12 0-.23-.02-.3-.03-.01-.06-.04-.22-.04-.39 0-1.15.57-2.27 1.21-2.98.8-.94 2.14-1.64 3.25-1.68.03.13.05.28.05.43zm4.56 15.71c-.03.07-.46 1.58-1.52 3.12-.94 1.34-1.94 2.71-3.43 2.71-1.52 0-1.9-.88-3.63-.88-1.7 0-2.3.91-3.67.91-1.38 0-2.33-1.26-3.43-2.8-1.29-1.82-2.32-4.63-2.32-7.28 0-4.28 2.8-6.55 5.55-6.55 1.45 0 2.68.95 3.6.95.87 0 2.22-1.01 3.9-1.01.61 0 2.89.06 4.37 2.19-.13.09-2.38 1.37-2.38 4.19 0 3.26 2.85 4.42 2.96 4.45z" />
    </svg>
  );
}

function PlayIcon() {
  return (
    <svg width="22" height="22" viewBox="0 0 24 24" aria-hidden="true">
      <path fill="#4285F4" d="M3.6 1.8C3.2 2 3 2.4 3 2.9v18.2c0 .5.2.9.6 1.1L13.6 12 3.6 1.8z" />
      <path fill="#34A853" d="M3.6 1.8 13.6 12l3.3-3.3L5.2 2c-.6-.35-1.2-.4-1.6-.2z" />
      <path fill="#FBBC04" d="M16.9 8.7 13.6 12l3.3 3.3 3.8-2.2c1.1-.6 1.1-1.6 0-2.2l-3.8-2.2z" />
      <path fill="#EA4335" d="M13.6 12 3.6 22.2c.4.2 1 .15 1.6-.2l11.7-6.7L13.6 12z" />
    </svg>
  );
}

const stores = [
  { name: "App Store", caption: "Download on the", href: storeLinks.appStore, icon: <AppleIcon /> },
  { name: "Google Play", caption: "Get it on", href: storeLinks.googlePlay, icon: <PlayIcon /> },
];

const badgeClass =
  "relative inline-flex items-center gap-2.5 rounded-xl bg-ink px-3.5 py-2.5 sm:min-w-[172px] sm:gap-3 sm:px-4 text-left text-white ring-1 ring-white/10 transition-all duration-200 hover:-translate-y-0.5 hover:bg-[#102a4d] hover:shadow-[0_10px_24px_-10px_rgba(10,31,64,0.6)]";

// Store buttons. Until a store link is added in data/site.ts the button
// opens a "coming soon" message instead of going anywhere.
export default function StoreBadges() {
  const [open, setOpen] = useState(false);
  const [storeName, setStoreName] = useState(stores[0].name);

  return (
    <>
      {stores.map((store) => {
        const label = (
          <>
            {store.icon}
            <span className="flex flex-col leading-tight">
              <span className="text-[11px] text-white/75">{store.caption}</span>
              <span className="font-display text-[15px] font-semibold sm:text-[17px]">{store.name}</span>
            </span>
          </>
        );

        if (store.href) {
          return (
            <a key={store.name} href={store.href} target="_blank" rel="noopener noreferrer" className={badgeClass}>
              {label}
            </a>
          );
        }

        return (
          <button
            key={store.name}
            type="button"
            className={badgeClass}
            onClick={() => {
              setStoreName(store.name);
              setOpen(true);
            }}
          >
            {label}
            <span className="absolute -top-2 -right-2 rounded-full bg-white px-2 py-0.5 text-[10px] font-bold tracking-wide text-brand uppercase shadow-[0_2px_6px_rgba(10,31,64,0.2)] ring-1 ring-line">
              Soon
            </span>
          </button>
        );
      })}

      <ComingSoonDialog
        open={open}
        onClose={() => setOpen(false)}
        title={`Needora is coming to ${storeName === "App Store" ? "the App Store" : storeName}`}
        text="We are putting the final touches on the app. It will be available to download here very soon."
      />
    </>
  );
}
