-- Add image columns to item
ALTER TABLE item ADD COLUMN image TEXT;
ALTER TABLE item ADD COLUMN image_source TEXT;

-- Add unique constraint on (feed_id, guid) for upsert
-- A same article can appear in multiple feeds from the same source
ALTER TABLE item ADD CONSTRAINT item_feed_guid_unique UNIQUE (feed_id, guid);

-- Drop enclosure table
DROP TABLE IF EXISTS enclosure;
