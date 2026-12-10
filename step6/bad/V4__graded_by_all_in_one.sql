-- Спроба зробити все однією міграцією: додати обов'язковий стовпець graded_by до великої таблиці
-- enrollments, заповнити його, проіндексувати без блокування й увімкнути NOT NULL.
-- CREATE INDEX CONCURRENTLY не може виконуватися всередині транзакції, а решта команд мусить —
-- Flyway відмовляється змішувати їх в одній міграції.
ALTER TABLE college.enrollments ADD COLUMN graded_by INTEGER;
UPDATE college.enrollments e SET graded_by = c.teacher_id FROM college.courses c WHERE c.course_id = e.course_id;
CREATE INDEX CONCURRENTLY ix_enrollments_graded_by ON college.enrollments (graded_by);
ALTER TABLE college.enrollments ALTER COLUMN graded_by SET NOT NULL;
