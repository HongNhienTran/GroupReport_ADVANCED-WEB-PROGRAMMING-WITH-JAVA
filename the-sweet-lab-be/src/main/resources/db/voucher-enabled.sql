-- Manual migration for voucher management.
ALTER TABLE vouchers
    ADD COLUMN IF NOT EXISTS enabled
    BOOLEAN NOT NULL DEFAULT TRUE;
