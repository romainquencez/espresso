-- Add image columns to item
ALTER TABLE item ADD COLUMN image TEXT;
ALTER TABLE item ADD COLUMN image_source TEXT;

-- Add unique constraint on guid for upsert
ALTER TABLE item ADD CONSTRAINT item_guid_unique UNIQUE (guid);

-- Drop enclosure table
DROP TABLE IF EXISTS enclosure;
