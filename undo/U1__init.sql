-- Зворотний крок для V1: повне видалення схем. Знищує ВСІ дані — лише для середовища розробки.
--   psql -h localhost -U anastasiia -d college_migr -v ON_ERROR_STOP=1 -1 -f undo/U1__init.sql
DROP SCHEMA college CASCADE;
DROP SCHEMA library CASCADE;
DELETE FROM public.flyway_schema_history WHERE version = '1';
