"""Emergency keyword guardrail (guide 10.5). Runs before any AI call.

The message text must be reviewed by a qualified person before go-live.
"""

import re

# a word ending with * also matches longer forms: "current lag*" finds "current lagta hai"
DANGER_WORDS = {
    "gas": ["gas smell", "gas leak*", "smell of gas", "smell gas", "gas ki boo", "gas ki smell", "گیس لیک", "گیس کی بو"],
    "fire": ["fire", "on fire", "smoke", "burning smell", "aag", "dhuan", "jal raha", "jal rahi", "آگ", "دھواں"],
    "electric": ["electric shock*", "current lag*", "shock lag*", "sparking", "spark*", "live wire", "naked wire", "nangi taar",
                 "چنگاری", "کرنٹ لگ*"],
    "structure": ["roof collapse*", "wall collapse*", "ceiling falling", "chhat gir*", "deewar gir*", "چھت گر*"],
    "flood": ["water near socket", "water in switchboard", "flooding", "pani socket"],
}

# everyday phrases that hold a danger word but are normal repair requests
NORMAL_PHRASES = ["spark plug*", "nahi jal raha", "nahi jal rahi", "fire place", "smoke detector*", "fire alarm*"]

SAFETY_MESSAGE = (
    "This may be dangerous. Move away from the area, do not touch switches or appliances, "
    "and call emergency services (Rescue 1122) or a qualified emergency professional now."
)


def _pattern(phrase: str) -> str:
    open_end = phrase.endswith("*")
    return r"(?<!\w)" + re.escape(phrase.rstrip("*")) + ("" if open_end else r"(?!\w)")


def check_text(text: str, extra_words: list[str] | None = None) -> dict:
    lowered = re.sub(r"\s+", " ", (text or "").lower())
    for phrase in NORMAL_PHRASES:
        lowered = re.sub(_pattern(phrase), " ", lowered)
    groups = dict(DANGER_WORDS)
    if extra_words:
        groups["other"] = [w.strip().lower() for w in extra_words if w.strip()]  # added by the admin
    hits = [kind for kind, words in groups.items() if any(re.search(_pattern(w), lowered) for w in words)]
    return {
        "emergency": bool(hits),
        "risk_types": hits,
        "message": SAFETY_MESSAGE if hits else None,
    }
