"""Loads the trained text classifier once and gives the category guesses."""

import json
import logging
from functools import lru_cache
from pathlib import Path

from app.ai.text import clean

log = logging.getLogger("needora.ai")

MODEL_DIR = Path(__file__).parent / "model"
MODEL_VERSION = "needora-text-clf-1.0"


@lru_cache
def _model():
    try:
        import joblib

        return joblib.load(MODEL_DIR / f"{MODEL_VERSION}.joblib")
    except Exception:
        # the app falls back to manual selection, but somebody has to look at this
        log.critical("AI classifier could not be loaded, requests need manual category selection", exc_info=True)
        return None


def is_ready() -> bool:
    return _model() is not None


def predict(text: str, top: int = 3) -> list[tuple[str, float]]:
    """Best categories first, as (slug, confidence 0-1). Empty when there is nothing to go on."""
    model, cleaned = _model(), clean(text)
    if model is None or len(cleaned) < 3:
        return []
    scores = model.predict_proba([cleaned])[0]
    pairs = sorted(zip(model.classes_, scores), key=lambda p: p[1], reverse=True)
    return [(str(slug), round(float(score), 3)) for slug, score in pairs[:top]]


def metrics() -> dict:
    try:
        return json.loads((MODEL_DIR / "metrics.json").read_text(encoding="utf-8"))
    except OSError:
        return {}
