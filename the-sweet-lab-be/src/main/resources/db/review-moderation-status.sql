-- Manual migration for review moderation.
ALTER TABLE reviews
    ADD COLUMN IF NOT EXISTS moderation_status
    ENUM('VISIBLE', 'HIDDEN') NOT NULL DEFAULT 'VISIBLE';
