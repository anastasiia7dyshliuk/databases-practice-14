-- Крок 1 (expand). Новий стовпець без NOT NULL: лише зміна метаданих, миттєво навіть на мільйонах рядків.
-- FK з NOT VALID перевіряє лише нові та змінені рядки й не сканує таблицю під блокуванням.
ALTER TABLE college.enrollments ADD COLUMN graded_by INTEGER;
ALTER TABLE college.enrollments
    ADD CONSTRAINT fk_enrollments_graded_by FOREIGN KEY (graded_by)
        REFERENCES college.teachers (teacher_id) NOT VALID;
-- Після цього кроку розгортається нова версія застосунку, яка заповнює graded_by для нових записів.
