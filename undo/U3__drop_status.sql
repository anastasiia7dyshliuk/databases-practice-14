-- Зворотний крок для V3: повернути library.reader.status зі збережених значень.
-- Flyway OSS не виконує undo-міграції (це функція Teams), тому файл запускається через psql:
--   psql -h localhost -U anastasiia -d college_migr -v ON_ERROR_STOP=1 -1 -f undo/U3__drop_status.sql
ALTER TABLE library.reader
    ADD COLUMN status VARCHAR(12) NOT NULL DEFAULT 'активний',
    ADD CONSTRAINT chk_reader_status CHECK (status IN ('активний', 'заблокований'));

UPDATE library.reader r SET status = b.status
FROM library.reader_status_backup b WHERE b.card_no = r.card_no;

DROP VIEW library.reader_state;
DROP TABLE library.reader_status_backup;

-- версія 3 знову «не застосована»: наступний flyway migrate виконає V3 повторно
DELETE FROM public.flyway_schema_history WHERE version = '3';
