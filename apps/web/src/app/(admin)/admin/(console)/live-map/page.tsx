"use client";

import Link from "next/link";
import { PageHeader, ButtonLink, Card, Pill } from "@/components/admin/ui";
import { FilterBar, useListFilter } from "@/components/admin/interactive";
import AdminIcon from "@/components/admin/AdminIcon";
import { tones } from "@/data/admin";
import { mapPins, pinTone, mapLegend, liveAlerts } from "@/data/admin-jobs";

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
  const list = useListFilter(
    mapPins,
    (p) => `${p.label} ${p.id}`,
    (p) => p.category,
  );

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
        filters={["All", "Plumbing", "Electrical", "AC"]}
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
          <p className="absolute right-3 bottom-3 rounded-lg bg-white/85 px-2.5 py-1 text-[11px] font-medium text-muted">Refreshed just now</p>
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
              {liveAlerts.map((alert) => (
                <li key={alert.title}>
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
