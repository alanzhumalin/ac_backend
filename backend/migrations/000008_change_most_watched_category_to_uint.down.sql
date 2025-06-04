ALTER TABLE users DROP CONSTRAINT IF EXISTS fk_users_most_watched_category;

ALTER TABLE users ALTER COLUMN most_watched_category TYPE TEXT USING most_watched_category::text;

ALTER TABLE users ALTER COLUMN most_watched_category SET DEFAULT NULL;
