-- 仅用于尚未添加 user_id 的 pages 表。迁移时暂停页面写入。
-- 有旧页面时，须先确认它们都属于 users 中唯一的账号。
ALTER TABLE pages
  ADD COLUMN user_id INT UNSIGNED NULL,
  ADD INDEX idx_pages_user_id_id (user_id, id),
  ADD CONSTRAINT fk_pages_user FOREIGN KEY (user_id) REFERENCES users (id);

-- 多个账号时子查询会报错，避免把旧页面随意分给某个账号。
-- 显式保留 updated_at，避免归属迁移改动页面的编辑时间。
UPDATE pages
SET user_id = (SELECT id FROM users),
    updated_at = updated_at
WHERE user_id IS NULL;

ALTER TABLE pages MODIFY COLUMN user_id INT UNSIGNED NOT NULL;
