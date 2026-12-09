-- Filtering or grouping by tag parsed the tags JSON of every photo; this table lets SQLite seek by tag.
CREATE TABLE photo_tags (
  tag TEXT NOT NULL,
  photo_id TEXT NOT NULL REFERENCES photos (id) ON DELETE CASCADE,
  PRIMARY KEY (tag, photo_id)
) WITHOUT ROWID;

CREATE INDEX photo_tags_photo ON photo_tags (photo_id);

INSERT OR IGNORE INTO photo_tags (tag, photo_id) SELECT tags.value, p.id FROM photos p, json_each(p.tags) AS tags;

CREATE TRIGGER photos_tags_insert AFTER INSERT ON photos BEGIN
  INSERT OR IGNORE INTO photo_tags (tag, photo_id) SELECT value, NEW.id FROM json_each(NEW.tags);
END;

CREATE TRIGGER photos_tags_update AFTER UPDATE OF tags ON photos WHEN OLD.tags IS NOT NEW.tags BEGIN
  DELETE FROM photo_tags WHERE photo_id = NEW.id;
  INSERT OR IGNORE INTO photo_tags (tag, photo_id) SELECT value, NEW.id FROM json_each(NEW.tags);
END;
