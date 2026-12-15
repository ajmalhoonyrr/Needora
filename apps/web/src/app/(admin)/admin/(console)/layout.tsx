import { Suspense } from "react";
import AdminSidebar from "@/components/admin/AdminSidebar";
import RequireStaff from "@/components/admin/RequireStaff";

// Every signed-in admin screen sits inside this shell. The login page is outside it.
// Sidebar and pages read the URL (usePathname / useParams), so they sit inside Suspense.
export default function ConsoleLayout({ children }: { children: React.ReactNode }) {
  return (
    <RequireStaff>
      <div className="flex min-h-screen flex-1 flex-col lg:flex-row">
        <Suspense>
          <AdminSidebar />
        </Suspense>
        <main id="main" className="min-w-0 flex-1 px-4 pt-6 pb-10 sm:px-6 lg:px-8 lg:pt-7">
          <Suspense>{children}</Suspense>
        </main>
      </div>
    </RequireStaff>
  );
}
