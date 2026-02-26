#!/bin/bash
set -e

# Удалить существующий server.pid если есть
rm -f /app/tmp/pids/server.pid

# Ждать готовности БД
echo "Waiting for database..."
until nc -z -v -w30 db 5432
do
  echo "Waiting for database connection..."
  sleep 1
done
echo "Database is up!"

# Создать БД если не существует
bundle exec rails db:create 2>/dev/null || true

# Запустить миграции
bundle exec rails db:migrate 2>/dev/null || true

# Загрузить seed данные (опционально)
# bundle exec rails db:seed 2>/dev/null || true

# Запустить команду
exec "$@"
