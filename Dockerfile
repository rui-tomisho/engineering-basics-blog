FROM php:8.5-fpm

# Debian では apt-get でソフトを入れ、PHP の拡張は docker-php-ext-install で入れる
# unzip は Composer が使い、libpq-dev は、PostgreSQL に繋ぐ拡張 pdo_pgsql を作るのに要る
RUN apt-get update \
    && apt-get install -y --no-install-recommends unzip libpq-dev \
    && docker-php-ext-install pdo_pgsql \
    && rm -rf /var/lib/apt/lists/*

# Composer の公式イメージから、composer のファイルだけをコピーする
COPY --from=composer:2 /usr/bin/composer /usr/bin/composer

WORKDIR /var/www

# ライブラリの一覧を先にコピーして、ライブラリをインストールする
COPY composer.json composer.lock ./
RUN composer install --no-dev --no-scripts --no-autoloader --no-interaction

# コードをコピーして、クラスを読み込むための一覧を作る
# storage と bootstrap/cache は、PHP-FPM が動く www-data ユーザーが書き込めるようにする
COPY . .
RUN composer dump-autoload --optimize \
    && chown -R www-data:www-data storage bootstrap/cache

EXPOSE 9000
CMD ["php-fpm"]
