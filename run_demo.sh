#!/bin/bash
# Практична робота №14. Відтворює журнал migration_log.txt на чистій базі college_migr.
# Потрібні: PostgreSQL 16 (роль anastasiia з CREATEDB), Flyway CLI 11 у PATH або змінна FLYWAY,
# паролі в змінних середовища PGPASSWORD і FLYWAY_PASSWORD.
cd "$(dirname "$0")"
FLYWAY=${FLYWAY:-flyway}
PSQL="psql -h localhost -U anastasiia -d college_migr -X -q -v ON_ERROR_STOP=1"
fw()   { echo "\$ flyway $*"; $FLYWAY "$@" 2>&1 | grep -v -E "^(See release notes|Flyway OSS Edition|$)"; echo; }
sql()  { echo "\$ psql: $1"; $PSQL -c "$1"; }
step() { echo; echo "======================================================================"; echo "$*"; echo "======================================================================"; }

step "0. Чиста база college_migr"
psql -h localhost -U anastasiia -d postgres -X -q -c "DROP DATABASE IF EXISTS college_migr" -c "CREATE DATABASE college_migr" 2>&1 | grep -v NOTICE
fw info

step "1. V1__init — початковий стан (таблиці з практичної №8)"
fw migrate -target=1
sql "SELECT table_schema, count(*) AS tables FROM information_schema.tables WHERE table_schema IN ('college','library') GROUP BY 1 ORDER BY 1"
echo "-- наповнення даними, які вже є в робочій базі (seed_existing_data.sql)"
$PSQL -f seed_existing_data.sql && echo "OK"

step "2. V2__add_teacher_id — обов'язковий teacher_id у courses"
fw migrate -target=2
sql "\d college.courses"
sql "SELECT c.code, c.department_id, c.teacher_id, t.full_name FROM college.courses c JOIN college.teachers t USING (teacher_id) ORDER BY c.code"
echo "-- новий курс без викладача тепер відхиляється:"
$PSQL -c "INSERT INTO college.courses (department_id, code, title, credits) VALUES (1, 'OS', 'Операційні системи', 5)" 2>&1

step "3. V3__drop_status — видалення library.reader.status"
echo "-- до V3: ручний статус і фактичний стан розходяться (R-000003 штраф сплатила, але заблокована)"
sql "SELECT card_no, status FROM library.reader ORDER BY 1"
fw migrate
sql "SELECT column_name FROM information_schema.columns WHERE table_schema = 'library' AND table_name = 'reader' ORDER BY ordinal_position"
sql "SELECT * FROM library.reader_state ORDER BY 1"
sql "SELECT * FROM library.reader_status_backup ORDER BY 1"

step "4. Повторне застосування: виконані версії пропускаються"
fw migrate
fw info
sql "SELECT installed_rank, version, description, script, checksum, success FROM flyway_schema_history ORDER BY installed_rank"

step "5. Змінений файл уже застосованої міграції розпізнається за контрольною сумою"
TMP=$(mktemp -d /tmp/changed-migrations.XXXX); cp migrations/*.sql "$TMP"/; echo "-- випадкова правка" >> "$TMP"/V2__add_teacher_id.sql
fw validate -locations="filesystem:$TMP"
rm -rf "$TMP"

step "6. Зворотний крок для V3 (undo/U3__drop_status.sql) і повторне застосування V3"
$PSQL -1 -f undo/U3__drop_status.sql && echo "undo V3: OK"
sql "SELECT card_no, status FROM library.reader ORDER BY 1"
fw info
fw migrate
fw info

step "7. Зміна, яку не можна виконати однією атомарною міграцією"
echo "-- 7а. Усе в одному файлі (step6/bad/V4__graded_by_all_in_one.sql):"
fw migrate -locations=filesystem:migrations,filesystem:step6/bad
sql "SELECT column_name FROM information_schema.columns WHERE table_schema = 'college' AND table_name = 'enrollments' AND column_name = 'graded_by'"
echo "-- 7б. Розбиття на кроки expand → backfill → index → contract:"
fw migrate -locations=filesystem:migrations,filesystem:step6/migrations -target=4
echo "\$ psql -f step6/backfill_graded_by.sql"
psql -h localhost -U anastasiia -d college_migr -X -q -v ON_ERROR_STOP=1 -f step6/backfill_graded_by.sql 2>&1
fw migrate -locations=filesystem:migrations,filesystem:step6/migrations
sql "\d college.enrollments"
fw info -locations=filesystem:migrations,filesystem:step6/migrations
