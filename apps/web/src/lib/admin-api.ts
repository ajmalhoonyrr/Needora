"use client";

import { useCallback, useEffect, useMemo, useRef, useState, useSyncExternalStore } from "react";

// Client for the admin portal. Token is kept in localStorage after staff login.
// Every list/detail screen uses useAdminData(), which refetches when a live event arrives.

const API_BASE = process.env.NEXT_PUBLIC_API_BASE_URL ?? "";
const TOKEN_KEY = "needora_admin_token";
const USER_KEY = "needora_admin_user";

export type StaffUser = { id: string; full_name: string | null; phone: string; roles: string[] };

export class ApiError extends Error {
  status: number;
  code: string;
  constructor(status: number, code: string, message: string) {
    super(message);
    this.status = status;
    this.code = code;
  }
}

export function getToken() {
  if (typeof window === "undefined") return null;
  return localStorage.getItem(TOKEN_KEY);
}

export function getStaffUser(): StaffUser | null {
  if (typeof window === "undefined") return null;
  const raw = localStorage.getItem(USER_KEY);
  return raw ? (JSON.parse(raw) as StaffUser) : null;
}

// reads the saved staff user without a setState-in-effect round trip
const noSubscribe = () => () => {};
export function useStaffUser(): StaffUser | null {
  const raw = useSyncExternalStore(noSubscribe, () => localStorage.getItem(USER_KEY), () => null);
  return useMemo(() => (raw ? (JSON.parse(raw) as StaffUser) : null), [raw]);
}

export function saveSession(token: string, user: StaffUser) {
  localStorage.setItem(TOKEN_KEY, token);
  localStorage.setItem(USER_KEY, JSON.stringify(user));
}

export function clearSession() {
  localStorage.removeItem(TOKEN_KEY);
  localStorage.removeItem(USER_KEY);
}

export async function api<T = unknown>(path: string, options: { method?: string; body?: unknown } = {}): Promise<T> {
  const token = getToken();
  const res = await fetch(`${API_BASE}/api/v1${path}`, {
    method: options.method ?? (options.body ? "POST" : "GET"),
    headers: {
      "Content-Type": "application/json",
      ...(token ? { Authorization: `Bearer ${token}` } : {}),
    },
    body: options.body ? JSON.stringify(options.body) : undefined,
  });
  if (res.status === 401 && typeof window !== "undefined" && !path.startsWith("/auth/")) {
    clearSession();
    window.location.href = "/admin/login";
  }
  const data = res.status === 204 ? null : await res.json().catch(() => null);
  if (!res.ok) {
    const err = data?.error ?? {};
    throw new ApiError(res.status, err.code ?? "ERROR", err.message ?? "Something went wrong. Please try again.");
  }
  return data as T;
}

// ---------- live updates ----------

type LiveEvent = { type: string; [key: string]: unknown };
type Listener = (event: LiveEvent) => void;

const listeners = new Set<Listener>();
let socket: WebSocket | null = null;
let retry: ReturnType<typeof setTimeout> | null = null;

function connect() {
  const token = getToken();
  if (!token || !API_BASE || socket) return;
  const url = API_BASE.replace(/^http/, "ws") + `/api/v1/ws?token=${token}`;
  socket = new WebSocket(url);
  const ping = setInterval(() => socket?.readyState === WebSocket.OPEN && socket.send("ping"), 25000);
  socket.onmessage = (msg) => {
    if (msg.data === "pong") return;
    try {
      const event = JSON.parse(msg.data) as LiveEvent;
      listeners.forEach((fn) => fn(event));
    } catch {
      // ignore anything that is not json
    }
  };
  socket.onclose = () => {
    clearInterval(ping);
    socket = null;
    if (listeners.size && getToken()) retry = setTimeout(connect, 3000);
  };
}

export function useLive(handler: Listener) {
  const ref = useRef(handler);
  useEffect(() => {
    ref.current = handler;
  });
  useEffect(() => {
    const fn: Listener = (e) => ref.current(e);
    listeners.add(fn);
    connect();
    return () => {
      listeners.delete(fn);
      if (!listeners.size) {
        if (retry) clearTimeout(retry);
        socket?.close();
        socket = null;
      }
    };
  }, []);
}

// Loads a GET endpoint and keeps it fresh. `events` limits which live events cause a refetch
// (by type prefix, e.g. ["job.", "dispute."]); leave it out to refetch on every event.
export function useAdminData<T>(path: string | null, events?: string[]) {
  const [data, setData] = useState<T | null>(null);
  const [error, setError] = useState<ApiError | null>(null);
  const [loading, setLoading] = useState(true);

  const load = useCallback(async () => {
    if (!path) return;
    try {
      const result = await api<T>(path);
      setData(result);
      setError(null);
    } catch (e) {
      setError(e instanceof ApiError ? e : new ApiError(0, "NETWORK", "Could not reach the server."));
    } finally {
      setLoading(false);
    }
  }, [path]);

  useEffect(() => {
    // load() only sets state after the fetch resolves
    // eslint-disable-next-line react-hooks/set-state-in-effect
    load();
  }, [load]);

  useLive((event) => {
    if (event.type === "connected") return;
    if (!events || events.some((prefix) => event.type.startsWith(prefix))) load();
  });

  return { data, error, loading, reload: load, setData };
}

// ---------- small formatters shared by the screens ----------

export function rupees(amount: number | null | undefined) {
  if (amount == null) return "-";
  return `Rs ${amount.toLocaleString("en-PK")}`;
}

export function shortDate(iso: string | null | undefined) {
  if (!iso) return "-";
  return new Date(iso).toLocaleDateString("en-PK", { day: "numeric", month: "short", year: "numeric" });
}

export function timeAgo(iso: string | null | undefined) {
  if (!iso) return "-";
  const mins = Math.round((Date.now() - new Date(iso).getTime()) / 60000);
  if (mins < 1) return "just now";
  if (mins < 60) return `${mins} min ago`;
  const hours = Math.round(mins / 60);
  if (hours < 24) return `${hours} h ago`;
  return `${Math.round(hours / 24)} d ago`;
}

// "PENDING_MATCH" -> "Pending match"
export function label(status: string | null | undefined) {
  if (!status) return "-";
  const text = status.toLowerCase().replace(/_/g, " ");
  return text.charAt(0).toUpperCase() + text.slice(1);
}
