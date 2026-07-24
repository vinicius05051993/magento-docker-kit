ARG PHP_VERSION
ARG COMPOSER_VERSION

FROM composer:${COMPOSER_VERSION} AS composer

FROM php:${PHP_VERSION}-fpm

ARG UID
ARG GID

RUN groupmod -g ${GID} www-data || true
RUN usermod -u ${UID} -g ${GID} www-data || true

ENV COMPOSER_HOME=/var/www/.config/composer

RUN mkdir -p /var/www/.config/composer \
    && chown -R www-data:www-data /var/www

WORKDIR /var/www/html

RUN apt-get update && apt-get install -y \
    git \
    unzip \
    zip \
    curl \
    cron \
    redis-tools \
    netcat-openbsd \
    imagemagick \
    default-mysql-client \
    libzip-dev \
    libicu-dev \
    libxml2-dev \
    libxslt1-dev \
    libpng-dev \
    libjpeg62-turbo-dev \
    libfreetype6-dev \
    libonig-dev \
    libcurl4-openssl-dev \
    libssl-dev \
    libmagickwand-dev \
    libgmp-dev \
    libsodium-dev \
    && rm -rf /var/lib/apt/lists/*

RUN docker-php-ext-configure gd \
    --with-freetype \
    --with-jpeg

RUN docker-php-ext-install -j$(nproc) \
    bcmath \
    exif \
    ftp \
    gd \
    gettext \
    intl \
    mbstring \
    mysqli \
    opcache \
    pcntl \
    pdo_mysql \
    soap \
    sockets \
    xsl \
    zip

RUN pecl install redis imagick \
    && docker-php-ext-enable redis imagick

COPY --from=composer /usr/bin/composer /usr/bin/composer

COPY php.ini /usr/local/etc/php/conf.d/php.ini

COPY init-magento.sh /usr/local/bin/init-magento.sh

RUN chmod +x /usr/local/bin/init-magento.sh

CMD ["/usr/local/bin/init-magento.sh"]