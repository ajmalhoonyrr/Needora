"""Finds the published knowledge items closest to a text (TF-IDF, no outside service)."""

from sqlalchemy import select
from sqlalchemy.orm import Session

from app.ai.text import clean
from app.db.models import KnowledgeItem


def search(db: Session, text: str, category_id=None, limit: int = 3) -> list[tuple[KnowledgeItem, float]]:
    from sklearn.feature_extraction.text import TfidfVectorizer

    q = select(KnowledgeItem).where(KnowledgeItem.status == "PUBLISHED")
    if category_id:
        q = q.where((KnowledgeItem.category_id == category_id) | KnowledgeItem.category_id.is_(None))
    items = db.scalars(q).all()
    if not items or not clean(text):
        return []
    vectors = TfidfVectorizer(analyzer="char_wb", ngram_range=(3, 5), sublinear_tf=True)
    docs = vectors.fit_transform([clean(f"{i.title} {i.tags} {i.body}") or "-" for i in items])
    scores = (docs @ vectors.transform([clean(text)]).T).toarray().ravel()
    best = sorted(zip(items, scores), key=lambda p: p[1], reverse=True)[:limit]
    return [(item, round(float(score), 2)) for item, score in best if score >= 0.05]
