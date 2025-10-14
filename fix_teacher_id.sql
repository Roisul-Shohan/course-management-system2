UPDATE announcements SET teacher_id = '0' WHERE teacher_id NOT REGEXP '^[0-9]+$';
ALTER TABLE announcements MODIFY COLUMN teacher_id BIGINT;