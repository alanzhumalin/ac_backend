ALTER TABLE requests
ADD COLUMN total NUMERIC(10, 2) NOT NULL DEFAULT 0,
ADD CONSTRAINT check_total_positive CHECK (total >= 0);

ALTER TABLE request_items
ADD COLUMN price NUMERIC(10, 2) NOT NULL DEFAULT 0,
ADD CONSTRAINT check_price_positive CHECK (price >= 0);
