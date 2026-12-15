"use client";

import Link from "next/link";
import { PageHeader, ButtonLink, Card, Pill, InfoNote } from "@/components/admin/ui";
import { FilterBar, useListFilter } from "@/components/admin/interactive";
import AdminIcon from "@/components/admin/AdminIcon";
import { useAdminData, label } from "@/lib/admin-api";
import { tones } from "@/data/admin";
import { pinTone, type LiveData, type PinKind } from "@/data/admin-jobs";
import AdminLoading from "../loading";

type Pin = { id: string; kind: PinKind; category: string; label: string; lat: number; lng: number; href: string };

// GET /admin/live -> pins with real coordinates (jobs or pros without a location are left out)
function toPins(live: LiveData): Pin[] {
  const pins: Pin[] = [];
  live.jobs.forEach((j) => {
    if (j.lat == null || j.lng == null) return;
    pins.push({
      id: j.id,
      kind: j.kind,
      category: j.category.name,
      label: `${j.code} · ${j.category.name}, ${label(j.status).toLowerCase()}`,
      lat: j.lat,
      lng: j.lng,
      href: j.kind === "alert" ? `/admin/live-map/incident?job=${j.id}` : `/admin/jobs/${j.id}`,
    });
  });
  live.pros.forEach((p) => {
    if (p.lat == null || p.lng == null) return;
    pins.push({ id: p.id, kind: "pro", category: "", label: `${p.name} · online`, lat: p.lat, lng: p.lng, href: `/admin/professionals/${p.id}` });
  });
  return pins;
}

// turns lat/lng into percent positions inside the map panel, with a margin around the edges
function placePins(pins: Pin[]) {
  const lats = pins.map((p) => p.lat);
  const lngs = pins.map((p) => p.lng);
  const minLat = Math.min(...lats);
  const maxLat = Math.max(...lats);
  const minLng = Math.min(...lngs);
  const maxLng = Math.max(...lngs);
  return pins.map((p) => ({
    ...p,
    x: maxLng > minLng ? 8 + ((p.lng - minLng) / (maxLng - minLng)) * 84 : 50,
    y: maxLat > minLat ? 8 + ((maxLat - p.lat) / (maxLat - minLat)) * 84 : 50,
  }));
}

// streets and parks drawn on the map panel (percent positions)
const roadsX = [8.5, 40.5, 71];
const roadsY = [31, 70];
const parks = [
  { left: 23.5, top: 9, width: 12.5, height: 12 },
  { left: 83, top: 14, width: 12.5, height: 12 },
  { left: 55.5, top: 60, width: 12.5, height: 12 },
];

// A-11 Live operations map. No map library yet: a simple drawn panel with pins.
export default function LiveMapPage() {
  // pro.location events move the green pins, job. events change the rest
  const { data, error, loading } = useAdminData<LiveData>("/admin/live", ["job.", "pro.", "dispute."]);
  const mapPins = data ? placePins(toPins(data)) : [];
  const list = useListFilter(
    mapPins,
    (p) => `${p.label} ${p.id}`,
    (p) => p.category,
  );

  if (loading) return <AdminLoading />;
  if (!data) return <InfoNote tone="red">{error?.message}</InfoNote>;

  const categories = [...new Set(data.jobs.map((j) => j.category.name))];
  const mapLegend = [
    { label: "Active jobs", value: String(data.jobs.filter((j) => j.kind === "job").length), kind: "job" as PinKind },
    { label: "Online professionals", value: String(data.pros.length), kind: "pro" as PinKind },
    { label: "Unassigned", value: String(data.jobs.filter((j) => j.kind === "unassigned").length), kind: "unassigned" as PinKind },
  ];
  const liveAlerts = data.jobs
    .filter((j) => j.kind === "alert")
    .map((j) => ({
      id: j.id,
      title: `${j.code} · ${j.category.name}`,
      text: j.status === "DISPUTED" ? "Job is disputed" : "Emergency request",
      meta: "Alert",
      tone: "red" as const,
      href: `/admin/live-map/incident?job=${j.id}`,
    }));

  return (
    <>
      <PageHeader
        title="Live Operations Map"
        text="Active jobs and professionals right now"
        actions={
          <ButtonLink href="/admin/live-map/incident" variant="primary" icon="alert">
            Open incident
          </ButtonLink>
        }
      />

      <FilterBar
        query={list.query}
        onQuery={list.setQuery}
        placeholder="Search area or job"
        filters={["All", ...categories]}
        active={list.filter}
        onFilter={list.setFilter}
      />

      <div className="grid items-start gap-4 xl:grid-cols-[minmax(0,1fr)_389px]">
        <section aria-label="Map" className="relative aspect-[4/3] overflow-hidden rounded-[18px] border border-line bg-[linear-gradient(180deg,#e3edf9,#d6e5f5)] sm:aspect-[723/430]">
          {roadsX.map((x) => (
            <span key={x} className="absolute top-0 bottom-0 w-2 bg-white" style={{ left: `${x}%` }} aria-hidden="true" />
          ))}
          {roadsY.map((y) => (
            <span key={y} className="absolute right-0 left-0 h-2 bg-white" style={{ top: `${y}%` }} aria-hidden="true" />
          ))}
          {parks.map((p) => (
            <span
              key={p.left}
              className="absolute rounded-lg bg-[#cfe5d6]"
              style={{ left: `${p.left}%`, top: `${p.top}%`, width: `${p.width}%`, height: `${p.height}%` }}
              aria-hidden="true"
            />
          ))}

          {list.filtered.map((pin) => (
            <Link
              key={pin.id}
              href={pin.href}
              aria-label={pin.label}
              className="group absolute -translate-x-1/2 -translate-y-1/2 rounded-full p-1.5 outline-none focus-visible:ring-2 focus-visible:ring-brand"
              style={{ left: `${pin.x}%`, top: `${pin.y}%` }}
            >
              <span className={`block size-4 rounded-full border-[3px] border-white shadow-[0_2px_6px_rgba(11,31,58,0.3)] ${pinTone[pin.kind].dot}`} />
              {/* label appears on hover or keyboard focus */}
              <span
                className={`pointer-events-none absolute bottom-full mb-1 hidden rounded-lg ${
                  pin.x > 70 ? "right-0" : pin.x < 25 ? "left-0" : "left-1/2 -translate-x-1/2"
                } bg-ink px-2.5 py-1.5 text-[11.5px] font-medium whitespace-nowrap text-white group-hover:block group-focus-visible:block`}
              >
                {pin.label}
              </span>
            </Link>
          ))}

          {list.filtered.length === 0 && (
            <p className="absolute inset-x-4 top-1/2 -translate-y-1/2 text-center text-[13.5px] font-medium text-muted">
              Nothing on the map matches this search.
            </p>
          )}
          <p className="absolute right-3 bottom-3 rounded-lg bg-white/85 px-2.5 py-1 text-[11px] font-medium text-muted">Updates live</p>
        </section>

        <div className="flex min-w-0 flex-col gap-4">
          <Card title="Legend">
            <ul className="divide-y divide-[#eef2f8]">
              {mapLegend.map((item) => (
                <li key={item.label} className="flex items-center justify-between gap-3 py-3 text-[13.5px]">
                  <span className="flex items-center gap-2.5 text-muted">
                    <span className={`size-2.5 rounded-full ${pinTone[item.kind].dot}`} aria-hidden="true" />
                    {item.label}
                  </span>
                  {item.kind === "unassigned" ? (
                    <Pill tone="red">{item.value}</Pill>
                  ) : (
                    <span className="font-display font-semibold text-ink">{item.value}</span>
                  )}
                </li>
              ))}
            </ul>
          </Card>

          <Card title="Alerts">
            <ul className="flex flex-col gap-2.5">
              {liveAlerts.length === 0 && <li className="text-[13px] text-muted">No alerts right now.</li>}
              {liveAlerts.map((alert) => (
                <li key={alert.id}>
                  <Link href={alert.href} className="flex items-center gap-3 rounded-xl bg-canvas px-3 py-3 hover:bg-[#eaf0f8]">
                    <span className={`flex size-9 shrink-0 items-center justify-center rounded-[10px] ${tones[alert.tone].icon}`}>
                      <AdminIcon name="alert" className="size-4" />
                    </span>
                    <span className="min-w-0 flex-1">
                      <span className="block text-[13px] font-semibold text-ink">{alert.title}</span>
                      <span className="block text-[12px] text-muted">{alert.text}</span>
                    </span>
                    <Pill tone={alert.tone}>{alert.meta}</Pill>
                  </Link>
                </li>
              ))}
            </ul>
          </Card>
        </div>
      </div>
    </>
  );
}
