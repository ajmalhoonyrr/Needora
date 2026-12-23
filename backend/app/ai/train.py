"""Builds the 16 category dataset and trains the text classifier (guide 7.3 - 7.6).

    python -m app.ai.train

complaints.txt holds independent complaints written by the team. Each one is a
"family": the script adds a few natural variations (greeting, typo, urgency) and
the whole family stays in one split, so near copies never leak into the test set.
The rows are synthetic, so the scores only say how the model does on this data.
"""

import csv
import json
import random
from datetime import datetime, timezone
from pathlib import Path

import joblib
import sklearn
from sklearn.dummy import DummyClassifier
from sklearn.feature_extraction.text import TfidfVectorizer
from sklearn.linear_model import LogisticRegression
from sklearn.metrics import classification_report, confusion_matrix, f1_score
from sklearn.pipeline import FeatureUnion, Pipeline

from app.ai.text import clean, language_of

HERE = Path(__file__).parent
MODEL_VERSION = "needora-text-clf-1.0"
MODEL_FILE = HERE / "model" / f"{MODEL_VERSION}.joblib"
METRICS_FILE = HERE / "model" / "metrics.json"
DATASET_FILE = HERE / "dataset" / "requests_v1.csv"

BEFORE = {
    "en": ["hello, ", "hi please help, ", "urgent: ", "since yesterday ", "in my house "],
    "roman": ["salam, ", "bhai ", "jaldi aa jayen, ", "kal se ", "mere ghar mein "],
    "ur": ["السلام علیکم، ", "براہ کرم ", "کل سے ", "جلدی آئیں، ", "میرے گھر میں "],
}
AFTER = {
    "en": [", please send someone", ", can you come today", ", what will it cost", ", need it fixed soon"],
    "roman": [", koi banda bhej den", ", aaj aa sakte hain", ", kitne paise lagenge", ", jaldi theek kar den"],
    "ur": ["، کسی کو بھیج دیں", "، آج آ سکتے ہیں", "، کتنے پیسے لگیں گے", "، جلدی کر دیں"],
}


def read_families() -> list[tuple[str, str]]:
    rows, category = [], ""
    for line in (HERE / "dataset" / "complaints.txt").read_text(encoding="utf-8").splitlines():
        line = line.strip()
        if not line or line.startswith("#"):
            continue
        if line.startswith("@"):
            category = line[1:]
        else:
            rows.append((category, line))
    return rows


def read_glossary() -> list[tuple[str, str]]:
    rows = []
    for line in (HERE / "dataset" / "glossary.txt").read_text(encoding="utf-8").splitlines():
        if line.strip() and not line.startswith("#"):
            category, words = line.split(":", 1)
            rows += [(category, w.strip()) for w in words.split(",")]
    return rows


def typo(text: str, rng: random.Random) -> str:
    """Swaps two neighbouring letters inside one longer word."""
    words = text.split()
    longer = [i for i, w in enumerate(words) if len(w) > 4]
    if not longer:
        return text
    i = rng.choice(longer)
    w = words[i]
    j = rng.randrange(1, len(w) - 2)
    words[i] = w[:j] + w[j + 1] + w[j] + w[j + 2:]
    return " ".join(words)


def build_dataset() -> list[dict]:
    rng = random.Random(102)
    by_category: dict[str, list[str]] = {}
    for category, text in read_families():
        by_category.setdefault(category, []).append(text)

    rows = []
    for category, texts in by_category.items():
        order = list(range(len(texts)))
        rng.shuffle(order)
        test_n = val_n = round(len(texts) * 0.15)
        for place, idx in enumerate(order):
            split = "test" if place < test_n else "validation" if place < test_n + val_n else "train"
            text = texts[idx]
            lang = language_of(text)
            versions = [
                text,
                rng.choice(BEFORE[lang]) + text,
                text + rng.choice(AFTER[lang]),
                typo(text, rng),
                rng.choice(BEFORE[lang]) + typo(text, rng) + rng.choice(AFTER[lang]),
            ]
            for n, version in enumerate(dict.fromkeys(versions)):
                rows.append({
                    "sample_id": f"{category}-{idx + 1:02d}-{n}", "family_id": f"{category}-{idx + 1:02d}",
                    "text_raw": version, "text_normalized": clean(version), "language": lang,
                    "category": category, "source_type": "synthetic", "split": split,
                })
    for n, (category, word) in enumerate(read_glossary()):
        rows.append({
            "sample_id": f"{category}-word-{n}", "family_id": f"{category}-word-{n}", "text_raw": word,
            "text_normalized": clean(word), "language": language_of(word), "category": category,
            "source_type": "glossary", "split": "train",
        })
    return rows


def make_model(c: float) -> Pipeline:
    return Pipeline([
        ("features", FeatureUnion([
            ("word", TfidfVectorizer(ngram_range=(1, 2), sublinear_tf=True)),
            ("char", TfidfVectorizer(analyzer="char_wb", ngram_range=(3, 5), sublinear_tf=True)),
        ])),
        ("classifier", LogisticRegression(max_iter=1500, class_weight="balanced", alpha=1 / c)),
    ])


def main():
    rows = build_dataset()
    DATASET_FILE.parent.mkdir(exist_ok=True)
    with open(DATASET_FILE, "w", newline="", encoding="utf-8") as f:
        writer = csv.DictWriter(f, fieldnames=list(rows[0]))
        writer.writeheader()
        writer.writerows(rows)

    def part(name):
        chosen = [r for r in rows if r["split"] == name]
        return [r["text_normalized"] for r in chosen], [r["category"] for r in chosen]

    x_train, y_train = part("train")
    x_val, y_val = part("validation")
    x_test, y_test = part("test")

    # C is picked on validation only, the test set is used once at the end
    scores = {c: f1_score(y_val, make_model(c).fit(x_train, y_train).predict(x_val), average="macro") for c in (1, 5, 20, 60)}
    best = max(scores, key=scores.get)
    model = make_model(best).fit(x_train, y_train)

    labels = sorted(set(y_train))
    guess = model.predict(x_test)
    proba = model.predict_proba(x_test)
    classes = list(model.classes_)
    top2 = sum(y in [classes[i] for i in p.argsort()[-2:]] for y, p in zip(y_test, proba)) / len(y_test)
    sure = [(y, g) for y, g, p in zip(y_test, guess, proba) if p.max() >= 0.75]
    report = classification_report(y_test, guess, output_dict=True, zero_division=0)
    baseline = DummyClassifier(strategy="most_frequent").fit(x_train, y_train).predict(x_test)

    metrics = {
        "model_version": MODEL_VERSION,
        "trained_at": datetime.now(timezone.utc).isoformat(timespec="seconds"),
        "library": f"scikit-learn {sklearn.__version__}",
        "data": "synthetic complaints written by the team, not real customer requests",
        "rows": {"total": len(rows), "train": len(x_train), "validation": len(x_val), "test": len(x_test)},
        "families": len(read_families()),
        "best_c": best,
        "validation_macro_f1": round(scores[best], 3),
        "test_macro_f1": round(report["macro avg"]["f1-score"], 3),
        "test_accuracy": round(report["accuracy"], 3),
        "test_top2_accuracy": round(top2, 3),
        "baseline_macro_f1": round(f1_score(y_test, baseline, average="macro"), 3),
        "high_confidence": {"share": round(len(sure) / len(y_test), 3),
                            "accuracy": round(sum(y == g for y, g in sure) / len(sure), 3) if sure else None},
        "per_class": {c: {"precision": round(report[c]["precision"], 3), "recall": round(report[c]["recall"], 3),
                          "f1": round(report[c]["f1-score"], 3)} for c in labels},
        "labels": labels,
        "confusion": confusion_matrix(y_test, guess, labels=labels).tolist(),
    }
    MODEL_FILE.parent.mkdir(exist_ok=True)
    joblib.dump(model, MODEL_FILE)
    METRICS_FILE.write_text(json.dumps(metrics, indent=1), encoding="utf-8")
    print(json.dumps({k: v for k, v in metrics.items() if k not in ("confusion", "labels")}, indent=1))


if __name__ == "__main__":
    main()
