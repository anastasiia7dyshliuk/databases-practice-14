-- Зворотний крок для V2: прибрати courses.teacher_id і таблицю teachers.
-- Увага: призначення викладачів курсам буде втрачено — перед запуском зробіть резервну копію
-- (наприклад, CREATE TABLE college.course_teacher_backup AS SELECT course_id, teacher_id FROM college.courses).
--   psql -h localhost -U anastasiia -d college_migr -v ON_ERROR_STOP=1 -1 -f undo/U2__add_teacher_id.sql
ALTER TABLE college.courses DROP COLUMN teacher_id;   -- разом із fk_courses_teacher і ix_courses_teacher
DROP TABLE college.teachers;
DELETE FROM public.flyway_schema_history WHERE version = '2';
