import re

ROMAN_WORDS = {"hai", "hain", "nahi", "ka", "ki", "ke", "mein", "karwana", "karwani", "raha", "rahi", "gaya", "gayi",
               "se", "par", "chahiye", "ho", "kar", "aur", "lagwana", "kharab"}


def clean(text: str) -> str:
    """Lower case, one space, no punctuation. Urdu letters are kept as they are."""
    text = (text or "").lower().replace("ي", "ی").replace("ك", "ک")
    return re.sub(r"\s+", " ", re.sub(r"[^\w\s]|_", " ", text)).strip()


def language_of(text: str) -> str:
    if re.search(r"[\u0600-\u06ff]", text or ""):
        return "ur"
    words = clean(text).split()
    return "roman" if sum(w in ROMAN_WORDS for w in words) >= max(1, len(words) * 0.15) else "en"


def hide_personal(text: str) -> str:
    """Takes out emails, phone numbers and CNICs before text leaves our server."""
    text = re.sub(r"\S+@\S+", "[email]", text)
    return re.sub(r"\+?\d[\d\s-]{8,}\d", "[number]", text)
