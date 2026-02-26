# Dockerfile для Rails 8 приложения
FROM ruby:3.3.0-alpine

# Установка зависимостей
RUN apk add --no-cache \
    build-base \
    postgresql-dev \
    sqlite-dev \
    nodejs \
    npm \
    yarn \
    git \
    tzdata \
    gcompat

# Рабочая директория
WORKDIR /app

# Копирование Gemfile
COPY Gemfile Gemfile.lock ./

# Установка gems
RUN bundle install --jobs 4 --retry 3

# Копирование package.json для Node зависимостей
COPY package.json yarn.lock ./

# Установка Node зависимостей
RUN yarn install --frozen-lockfile

# Копирование всего приложения
COPY . .

# Precompile assets (для production)
RUN RAILS_ENV=production SECRET_KEY_BASE=dummy bundle exec rails assets:precompile || true

# Создание директорий для SQLite
RUN mkdir -p /app/storage /app/tmp/pids

# Права доступа
RUN chmod +x /app/bin/*

# Expose порт
EXPOSE 3000

# Entrypoint скрипт
COPY docker-entrypoint.sh /usr/bin/
RUN chmod +x /usr/bin/docker-entrypoint.sh

ENTRYPOINT ["docker-entrypoint.sh"]

# Запуск сервера
CMD ["rails", "server", "-b", "0.0.0.0"]
