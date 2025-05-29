ALTER TABLE requests DROP CONSTRAINT IF EXISTS check_total_positive;
ALTER TABLE request_items DROP CONSTRAINT IF EXISTS check_price_positive;

ALTER TABLE requests DROP COLUMN IF EXISTS total;
ALTER TABLE request_items DROP COLUMN IF EXISTS price;
