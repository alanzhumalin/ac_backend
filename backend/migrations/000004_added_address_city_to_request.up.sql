ALTER TABLE requests
ADD COLUMN address TEXT;

ALTER TABLE requests
ADD COLUMN city_id INTEGER;

ALTER TABLE requests
ADD CONSTRAINT fk_city_in_requests
FOREIGN KEY (city_id) REFERENCES cities(id) ON DELETE SET NULL;
