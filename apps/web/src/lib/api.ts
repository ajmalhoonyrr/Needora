const API_BASE = process.env.NEXT_PUBLIC_API_BASE_URL;

// false until NEXT_PUBLIC_API_BASE_URL points at the FastAPI backend.
// Forms check this and show a "coming soon" message instead of sending.
export const apiReady = Boolean(API_BASE);

// Posts a public form to the backend.
export async function submitForm(path: string, data: Record<string, string>) {
  if (!API_BASE) {
    throw new Error("API is not connected yet");
  }

  const res = await fetch(`${API_BASE}${path}`, {
    method: "POST",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify(data),
  });

  if (!res.ok) {
    throw new Error("Request failed");
  }
}

// Reads public content (help answers, policy text). Null when the backend can't be reached,
// the page then simply keeps its built-in text.
export async function getPublic<T>(path: string): Promise<T | null> {
  if (!API_BASE) return null;
  try {
    const res = await fetch(`${API_BASE}/api/v1${path}`);
    return res.ok ? ((await res.json()) as T) : null;
  } catch {
    return null;
  }
}
