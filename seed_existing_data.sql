-- Дані, які «вже є в робочій базі» між V1 і V2: на них перевіряється, що V2 і V3 враховують наявні рядки.
INSERT INTO college.departments (code, name) VALUES ('IT', 'Інформаційні технології'), ('FIZ', 'Фізика');
INSERT INTO college.courses (department_id, code, title, credits, tuition_fee) VALUES
    (1, 'DB', 'Бази даних', 4, 1600), (1, 'WEB', 'Вебтехнології', 3, 1200), (2, 'PHYS', 'Загальна фізика', 5, 1500);
INSERT INTO college.students (last_name, first_name, group_code, email) VALUES
    ('Коваль', 'Олена', 'ІПЗ-41', 'koval@college.edu'), ('Мельник', 'Андрій', 'ІПЗ-41', 'melnyk@college.edu'),
    ('Шевченко', 'Ірина', 'ІПЗ-42', 'shevchenko@college.edu');
INSERT INTO college.enrollments (student_id, course_id, grade) VALUES (1, 1, 92), (2, 1, 78), (1, 2, NULL), (3, 3, 83);

INSERT INTO library.category VALUES ('004', 'Інформатика', NULL);
INSERT INTO library.book (isbn, title, pub_year, publisher, category_code)
    VALUES ('9786170000011', 'Основи баз даних', 2022, 'Знання', '004');
INSERT INTO library.copy (inv_no, isbn, shelf) VALUES ('INV-000001', '9786170000011', 'A-1'), ('INV-000002', '9786170000011', 'A-1');
INSERT INTO library.reader (card_no, full_name, category, group_or_dept, email, status) VALUES
    ('R-000001', 'Коваль Олена',   'студент', 'ІПЗ-41', 'koval@college.edu',  'активний'),
    ('R-000002', 'Мельник Андрій', 'студент', 'ІПЗ-41', 'melnyk@college.edu', 'заблокований'),  -- є несплачений штраф
    ('R-000003', 'Ткач Марія',     'студент', 'ІПЗ-42', 'tkach@college.edu',  'заблокований');  -- штраф сплачено, статус забули змінити
INSERT INTO library.loan (inv_no, card_no, issued_on, due_on, returned_on, fine_amount, fine_paid_on) VALUES
    ('INV-000001', 'R-000002', '2026-09-01', '2026-09-15', '2026-10-01', 32.00, NULL),
    ('INV-000002', 'R-000003', '2026-09-01', '2026-09-15', '2026-09-20', 10.00, '2026-09-21');
