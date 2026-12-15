"""saved professionals on the profile

Revision ID: 0003
Revises: 0002
Create Date: 2026-12-15 18:00:00
"""
from alembic import op
import sqlalchemy as sa


revision = '0003'
down_revision = '0002'
branch_labels = None
depends_on = None


def upgrade():
    with op.batch_alter_table('profiles', schema=None) as batch_op:
        batch_op.add_column(sa.Column('saved_pro_ids', sa.JSON(), nullable=False, server_default='[]'))


def downgrade():
    with op.batch_alter_table('profiles', schema=None) as batch_op:
        batch_op.drop_column('saved_pro_ids')
