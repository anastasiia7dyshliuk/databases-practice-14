-- Крок 2 (не міграція, а разове завдання). Заповнення наявних рядків пакетами з COMMIT після кожного,
-- щоб не тримати довгу транзакцію й блокування на всій таблиці.
--   psql -h localhost -U anastasiia -d college_migr -f step6/backfill_graded_by.sql
DO $$
DECLARE n int;
BEGIN
  LOOP
    UPDATE college.enrollments e SET graded_by = c.teacher_id
    FROM college.courses c
    WHERE c.course_id = e.course_id
      AND (e.student_id, e.course_id) IN (SELECT student_id, course_id FROM college.enrollments
                                          WHERE graded_by IS NULL LIMIT 1000);
    GET DIAGNOSTICS n = ROW_COUNT;
    RAISE NOTICE 'заповнено пакет: % рядків', n;
    EXIT WHEN n = 0;
    COMMIT;
  END LOOP;
END $$;
