ALTER TABLE users ALTER COLUMN most_watched_category DROP DEFAULT;

ALTER TABLE users ALTER COLUMN most_watched_category TYPE INTEGER USING most_watched_category::integer;

ALTER TABLE users ALTER COLUMN most_watched_category SET DEFAULT NULL;

ALTER TABLE users ADD CONSTRAINT fk_users_most_watched_category FOREIGN KEY (most_watched_category) REFERENCES categories(id) ON DELETE SET NULL;
