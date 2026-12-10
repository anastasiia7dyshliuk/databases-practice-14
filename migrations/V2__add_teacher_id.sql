-- V2. Обов'язковий викладач курсу: courses.teacher_id NOT NULL + FK на нову таблицю teachers.
-- У courses уже є рядки, тож одразу ADD COLUMN ... NOT NULL неможливий (значення NULL).
-- Константний DEFAULT теж не підходить: потрібен існуючий teacher_id того самого підрозділу.
-- Тому порядок кроків: таблиця → технічний викладач «Не призначено» в кожному підрозділі →
-- стовпець без NOT NULL → заповнення → NOT NULL і FK. Усе в одній транзакції Flyway.

CREATE TABLE college.teachers (
    teacher_id    INTEGER GENERATED ALWAYS AS IDENTITY,
    full_name     VARCHAR(100) NOT NULL,
    department_id INTEGER      NOT NULL,
    CONSTRAINT pk_teachers PRIMARY KEY (teacher_id),
    CONSTRAINT uq_teachers_dept_name UNIQUE (department_id, full_name),
    CONSTRAINT fk_teachers_department FOREIGN KEY (department_id)
        REFERENCES college.departments (department_id) ON DELETE RESTRICT
);

INSERT INTO college.teachers (full_name, department_id)
SELECT 'Не призначено', department_id FROM college.departments;

ALTER TABLE college.courses ADD COLUMN teacher_id INTEGER;

UPDATE college.courses c
SET teacher_id = t.teacher_id
FROM college.teachers t
WHERE t.department_id = c.department_id AND t.full_name = 'Не призначено';

ALTER TABLE college.courses
    ALTER COLUMN teacher_id SET NOT NULL,
    ADD CONSTRAINT fk_courses_teacher FOREIGN KEY (teacher_id)
        REFERENCES college.teachers (teacher_id) ON DELETE RESTRICT;

CREATE INDEX ix_courses_teacher ON college.courses (teacher_id);
