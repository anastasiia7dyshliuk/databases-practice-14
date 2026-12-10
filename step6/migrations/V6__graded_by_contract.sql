-- Крок 4 (contract). Увімкнення NOT NULL без довгого ексклюзивного блокування:
-- CHECK NOT VALID → VALIDATE (сканує таблицю, але не блокує запис) → SET NOT NULL
-- (PostgreSQL 12+ бачить перевірене обмеження й не сканує таблицю повторно) → CHECK більше не потрібен.
ALTER TABLE college.enrollments
    ADD CONSTRAINT chk_enrollments_graded_by_nn CHECK (graded_by IS NOT NULL) NOT VALID;
ALTER TABLE college.enrollments VALIDATE CONSTRAINT chk_enrollments_graded_by_nn;
ALTER TABLE college.enrollments VALIDATE CONSTRAINT fk_enrollments_graded_by;
ALTER TABLE college.enrollments ALTER COLUMN graded_by SET NOT NULL;
ALTER TABLE college.enrollments DROP CONSTRAINT chk_enrollments_graded_by_nn;
