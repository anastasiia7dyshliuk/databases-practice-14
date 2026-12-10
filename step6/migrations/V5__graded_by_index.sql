-- Крок 3. Індекс без блокування запису. CREATE INDEX CONCURRENTLY не працює в транзакції,
-- тому це окрема міграція: Flyway розпізнає команду й виконує файл поза транзакцією.
CREATE INDEX CONCURRENTLY ix_enrollments_graded_by ON college.enrollments (graded_by);
