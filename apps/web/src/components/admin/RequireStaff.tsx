"use client";

import { useEffect } from "react";
import { useRouter } from "next/navigation";
import { getToken } from "@/lib/admin-api";

// Sends anyone without a staff token back to the login page.
// The page still renders (its data calls need the token anyway), so there is no blank flash.
export default function RequireStaff({ children }: { children: React.ReactNode }) {
  const router = useRouter();

  useEffect(() => {
    if (!getToken()) router.replace("/admin/login");
  }, [router]);

  return <>{children}</>;
}
