"use client";

import { useEffect, useState } from "react";
import { getPublic } from "@/lib/api";
import FaqSection from "./FaqSection";

type ApiFaq = { id: string; question: string; answer: string };

// Questions the team publishes from the admin portal. Shows nothing when there are none.
export default function MoreQuestions({ q }: { q: string }) {
  const [faqs, setFaqs] = useState<ApiFaq[]>([]);

  useEffect(() => {
    getPublic<{ items: ApiFaq[] }>("/faqs").then((data) => setFaqs(data?.items ?? []));
  }, []);

  const words = q.toLowerCase();
  const list = faqs.filter((f) => !words || `${f.question} ${f.answer}`.toLowerCase().includes(words));
  if (list.length === 0) return null;

  return <FaqSection title={q ? "More answers" : "More questions"} items={list.map((f) => ({ question: f.question, answer: f.answer }))} />;
}
