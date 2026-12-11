import AdminSidebar from "@/components/admin/AdminSidebar";

// Every signed-in admin screen sits inside this shell. The login page is outside it.
export default function ConsoleLayout({ children }: { children: React.ReactNode }) {
  return (
    <div className="flex min-h-screen flex-1 flex-col lg:flex-row">
      <AdminSidebar />
      <main id="main" className="min-w-0 flex-1 px-4 pt-6 pb-10 sm:px-6 lg:px-8 lg:pt-7">
        {children}
      </main>
    </div>
  );
}
