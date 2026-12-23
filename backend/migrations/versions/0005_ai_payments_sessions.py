"""AI results and review, knowledge base, online checkouts, signed in devices

Revision ID: 0005
Revises: 0004
Create Date: 2026-12-23 10:05:46.707414
"""
from alembic import op
import sqlalchemy as sa


revision = '0005'
down_revision = '0004'
branch_labels = None
depends_on = None


def upgrade():
    op.create_table('knowledge_items',
    sa.Column('title', sa.String(length=120), nullable=False),
    sa.Column('category_id', sa.Uuid(), nullable=True),
    sa.Column('language', sa.String(length=10), nullable=False),
    sa.Column('body', sa.Text(), nullable=False),
    sa.Column('tags', sa.String(length=200), nullable=False),
    sa.Column('source', sa.String(length=200), nullable=False),
    sa.Column('status', sa.String(length=20), nullable=False),
    sa.Column('approved_by', sa.Uuid(), nullable=True),
    sa.Column('approved_at', sa.DateTime(timezone=True), nullable=True),
    sa.Column('id', sa.Uuid(), nullable=False),
    sa.Column('created_at', sa.DateTime(timezone=True), nullable=False),
    sa.Column('updated_at', sa.DateTime(timezone=True), nullable=False),
    sa.ForeignKeyConstraint(['approved_by'], ['profiles.id'], ),
    sa.ForeignKeyConstraint(['category_id'], ['service_categories.id'], ),
    sa.PrimaryKeyConstraint('id'),
    sa.UniqueConstraint('title')
    )
    op.create_table('user_sessions',
    sa.Column('user_id', sa.Uuid(), nullable=False),
    sa.Column('device', sa.String(length=80), nullable=False),
    sa.Column('created_at', sa.DateTime(timezone=True), nullable=False),
    sa.Column('last_seen_at', sa.DateTime(timezone=True), nullable=False),
    sa.Column('revoked_at', sa.DateTime(timezone=True), nullable=True),
    sa.Column('id', sa.Uuid(), nullable=False),
    sa.ForeignKeyConstraint(['user_id'], ['profiles.id'], ),
    sa.PrimaryKeyConstraint('id')
    )
    with op.batch_alter_table('user_sessions', schema=None) as batch_op:
        batch_op.create_index(batch_op.f('ix_user_sessions_user_id'), ['user_id'], unique=False)

    op.create_table('payment_checkouts',
    sa.Column('payment_id', sa.Uuid(), nullable=False),
    sa.Column('provider', sa.String(length=30), nullable=False),
    sa.Column('ref', sa.String(length=120), nullable=False),
    sa.Column('channel', sa.String(length=20), nullable=False),
    sa.Column('amount', sa.Integer(), nullable=False),
    sa.Column('currency', sa.String(length=3), nullable=False),
    sa.Column('url', sa.Text(), nullable=False),
    sa.Column('status', sa.String(length=20), nullable=False),
    sa.Column('expires_at', sa.DateTime(timezone=True), nullable=False),
    sa.Column('created_at', sa.DateTime(timezone=True), nullable=False),
    sa.Column('id', sa.Uuid(), nullable=False),
    sa.ForeignKeyConstraint(['payment_id'], ['payments.id'], ),
    sa.PrimaryKeyConstraint('id'),
    sa.UniqueConstraint('ref')
    )
    with op.batch_alter_table('payment_checkouts', schema=None) as batch_op:
        batch_op.create_index(batch_op.f('ix_payment_checkouts_payment_id'), ['payment_id'], unique=False)

    with op.batch_alter_table('professional_profiles', schema=None) as batch_op:
        batch_op.add_column(sa.Column('sub_skills', sa.JSON(), nullable=False, server_default="[]"))
        batch_op.add_column(sa.Column('equipment', sa.JSON(), nullable=False, server_default="[]"))

    with op.batch_alter_table('ai_assessments', schema=None) as batch_op:
        batch_op.add_column(sa.Column('code', sa.String(length=20), nullable=True))
        batch_op.add_column(sa.Column('description', sa.Text(), nullable=False, server_default=""))
        batch_op.add_column(sa.Column('language', sa.String(length=10), nullable=False, server_default="en"))
        batch_op.add_column(sa.Column('llm_used', sa.Boolean(), nullable=False, server_default=sa.false()))
        batch_op.add_column(sa.Column('latency_ms', sa.Integer(), nullable=False, server_default="0"))
        batch_op.add_column(sa.Column('review_status', sa.String(length=20), nullable=False, server_default="NONE"))
        batch_op.add_column(sa.Column('review_decision', sa.String(length=20), nullable=True))
        batch_op.add_column(sa.Column('corrected_category_id', sa.Uuid(), nullable=True))
        batch_op.add_column(sa.Column('review_note', sa.String(length=300), nullable=True))
        batch_op.add_column(sa.Column('reviewed_by', sa.Uuid(), nullable=True))
        batch_op.add_column(sa.Column('reviewed_at', sa.DateTime(timezone=True), nullable=True))
        batch_op.create_index(batch_op.f('ix_ai_assessments_review_status'), ['review_status'], unique=False)
        batch_op.create_foreign_key('fk_ai_assessments_corrected_category', 'service_categories', ['corrected_category_id'], ['id'])
        batch_op.create_foreign_key('fk_ai_assessments_reviewed_by', 'profiles', ['reviewed_by'], ['id'])



def downgrade():
    with op.batch_alter_table('professional_profiles', schema=None) as batch_op:
        batch_op.drop_column('equipment')
        batch_op.drop_column('sub_skills')

    with op.batch_alter_table('ai_assessments', schema=None) as batch_op:
        batch_op.drop_constraint('fk_ai_assessments_reviewed_by', type_='foreignkey')
        batch_op.drop_constraint('fk_ai_assessments_corrected_category', type_='foreignkey')
        batch_op.drop_index(batch_op.f('ix_ai_assessments_review_status'))
        batch_op.drop_column('reviewed_at')
        batch_op.drop_column('reviewed_by')
        batch_op.drop_column('review_note')
        batch_op.drop_column('corrected_category_id')
        batch_op.drop_column('review_decision')
        batch_op.drop_column('review_status')
        batch_op.drop_column('latency_ms')
        batch_op.drop_column('llm_used')
        batch_op.drop_column('language')
        batch_op.drop_column('description')
        batch_op.drop_column('code')

    with op.batch_alter_table('payment_checkouts', schema=None) as batch_op:
        batch_op.drop_index(batch_op.f('ix_payment_checkouts_payment_id'))

    op.drop_table('payment_checkouts')
    with op.batch_alter_table('user_sessions', schema=None) as batch_op:
        batch_op.drop_index(batch_op.f('ix_user_sessions_user_id'))

    op.drop_table('user_sessions')
    op.drop_table('knowledge_items')
