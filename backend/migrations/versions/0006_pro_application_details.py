"""CNIC number, date of birth and asked rates of a professional

Revision ID: 0006
Revises: 0005
Create Date: 2026-12-23 12:10:00
"""
from alembic import op
import sqlalchemy as sa


revision = '0006'
down_revision = '0005'
branch_labels = None
depends_on = None


def upgrade():
    with op.batch_alter_table('professional_profiles', schema=None) as batch_op:
        batch_op.add_column(sa.Column('cnic_number', sa.String(length=15), nullable=True))
        batch_op.add_column(sa.Column('date_of_birth', sa.Date(), nullable=True))
        batch_op.add_column(sa.Column('asked_visit_fee', sa.Integer(), nullable=True))
        batch_op.add_column(sa.Column('hourly_rate', sa.Integer(), nullable=True))


def downgrade():
    with op.batch_alter_table('professional_profiles', schema=None) as batch_op:
        batch_op.drop_column('hourly_rate')
        batch_op.drop_column('asked_visit_fee')
        batch_op.drop_column('date_of_birth')
        batch_op.drop_column('cnic_number')
