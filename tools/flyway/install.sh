#!/bin/bash
# Завантажує Flyway OSS 11.20 (CLI) і драйвер PostgreSQL з Maven Central у tools/flyway/lib
# та створює запускач tools/flyway/flyway. Потрібні Java 17+ і Maven.
set -e
cd "$(dirname "$0")"
mvn -q -B dependency:copy-dependencies -DoutputDirectory=lib
cat > flyway <<'SH'
#!/bin/bash
DIR="$(cd "$(dirname "$0")" && pwd)"
exec java -Djava.util.logging.SimpleFormatter.format='%5$s%6$s%n' -cp "$DIR/lib/*" org.flywaydb.commandline.Main "$@"
SH
chmod +x flyway
./flyway -v
