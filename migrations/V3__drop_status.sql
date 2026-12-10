-- V3. Видалення стовпця library.reader.status.
-- Стан читача — похідне значення: читач заблокований, якщо має несплачений штраф.
-- Ручний стовпець дублював цей факт і розходився з ним (див. журнал), тому замість нього —
-- представлення reader_state. Перед видаленням значення зберігаються для зворотного кроку.

CREATE TABLE library.reader_status_backup AS
SELECT card_no, status FROM library.reader;

CREATE VIEW library.reader_state AS
SELECT r.card_no,
       CASE WHEN EXISTS (SELECT 1 FROM library.loan l
                         WHERE l.card_no = r.card_no
                           AND l.fine_amount > 0 AND l.fine_paid_on IS NULL)
            THEN 'заблокований' ELSE 'активний' END AS status
FROM library.reader r;

-- разом зі стовпцем PostgreSQL видаляє обмеження chk_reader_status
ALTER TABLE library.reader DROP COLUMN status;
