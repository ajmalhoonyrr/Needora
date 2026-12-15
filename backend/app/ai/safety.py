"""Emergency keyword guardrail (guide 10.5). Runs before any AI call.

The message text must be reviewed by a qualified person before go-live.
"""

DANGER_WORDS = {
    "gas": ["gas smell", "gas leak", "smell of gas", "gas ki boo", "gas leak ho"],
    "fire": ["fire", "smoke", "burning smell", "aag", "dhuan", "jal raha"],
    "electric": ["electric shock", "current lag", "shock laga", "sparking", "spark", "live wire", "naked wire"],
    "structure": ["roof collapse", "wall collapse", "ceiling falling", "chhat gir", "deewar gir"],
    "flood": ["water near socket", "water in switchboard", "flooding", "pani socket"],
}

SAFETY_MESSAGE = (
    "This may be dangerous. Move away from the area, do not touch switches or appliances, "
    "and call emergency services (Rescue 1122) or a qualified emergency professional now."
)


def check_text(text: str) -> dict:
    lowered = (text or "").lower()
    hits = [kind for kind, words in DANGER_WORDS.items() if any(w in lowered for w in words)]
    return {
        "emergency": bool(hits),
        "risk_types": hits,
        "message": SAFETY_MESSAGE if hits else None,
    }
