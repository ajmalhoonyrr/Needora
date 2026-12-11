import { ImageResponse } from "next/og";
import { readFile } from "node:fs/promises";
import { join } from "node:path";

// The preview card shown when a Needora link is shared (WhatsApp, LinkedIn, etc.)
export const alt = "Needora - Reliable home services, one request away";
export const size = { width: 1200, height: 630 };
export const contentType = "image/png";

async function asDataUrl(file: string) {
  const data = await readFile(join(process.cwd(), "public/images", file));
  return `data:image/png;base64,${data.toString("base64")}`;
}

export default async function OpengraphImage() {
  const [logo, phone] = await Promise.all([asDataUrl("logo-mark.png"), asDataUrl("app/figma-home.png")]);

  return new ImageResponse(
    (
      <div
        style={{
          width: "100%",
          height: "100%",
          display: "flex",
          alignItems: "center",
          justifyContent: "space-between",
          padding: "0 80px",
          backgroundImage: "linear-gradient(135deg, #0b1f3a 0%, #0a3a7a 70%, #0062f0 100%)",
          color: "white",
        }}
      >
        <div style={{ display: "flex", flexDirection: "column", maxWidth: 640 }}>
          <div style={{ display: "flex", alignItems: "center", gap: 18 }}>
            {/* eslint-disable-next-line @next/next/no-img-element -- ImageResponse only supports plain img */}
            <img src={logo} width={64} height={64} style={{ borderRadius: 16 }} alt="" />
            <span style={{ fontSize: 44, fontWeight: 700 }}>Needora</span>
          </div>
          <div style={{ marginTop: 40, fontSize: 60, fontWeight: 700, lineHeight: 1.15 }}>
            Reliable home services, one request away
          </div>
          <div style={{ marginTop: 24, fontSize: 28, color: "#9fb3d1", lineHeight: 1.4 }}>
            Describe the problem, get matched with a verified professional and track the job from your phone.
          </div>
        </div>
        {/* eslint-disable-next-line @next/next/no-img-element -- ImageResponse only supports plain img */}
        <img src={phone} width={262} height={550} style={{ marginTop: 160, borderRadius: 39 }} alt="" />
      </div>
    ),
    size,
  );
}
