ALTER TABLE requests
DROP CONSTRAINT fk_city_in_requests;

ALTER TABLE requests
DROP COLUMN city_id;

ALTER TABLE requests
DROP COLUMN address;
