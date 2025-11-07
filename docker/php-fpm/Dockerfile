ARG PHP_FPM_VERSION=8.3

FROM php:${PHP_FPM_VERSION}-fpm AS base

ARG HTTP_PROXY
RUN if [ -n "$HTTP_PROXY" ]; then \
      echo "Acquire::http::Proxy \"$HTTP_PROXY\";" > /etc/apt/apt.conf.d/01proxy && \
      echo "Acquire::https::Proxy \"$HTTP_PROXY\";" >> /etc/apt/apt.conf.d/01proxy; \
    fi

WORKDIR /var/project

RUN apt-get update

RUN apt-get install -y --no-install-recommends \
    apt-transport-https \
    ca-certificates \
    gnupg \
    libfreetype6-dev \
    zip \
    unzip \
    git \
    curl \
    nano \
    libzip-dev \
    # Imagick
    libmagickwand-dev \
    # GD
    libpq-dev \
    libjpeg-dev \
    libpng-dev \
    # Extensions
    && docker-php-ext-install zip \
    && docker-php-ext-install pdo_mysql \
    && docker-php-ext-install gd \
    && docker-php-ext-install mysqli \
    # Enable extensions
    && docker-php-ext-enable zip \
    && docker-php-ext-enable pdo_mysql \
    && docker-php-ext-enable mysqli \
    # Configure extensions
    && docker-php-ext-configure gd --with-jpeg

# Imagick Link: https://dev.to/lukashron/problem-with-installing-imagemagick-for-php-84-in-docker-223f
RUN apt-get install -y \
    imagemagick \
    libmagickwand-dev \
    && git clone https://github.com/Imagick/imagick --depth 1 /tmp/imagick \
    && cd /tmp/imagick \
    && phpize && ./configure \
    && make \
    && make install \
    && apt-get clean

RUN docker-php-ext-enable imagick
# End Imagick

# Install the PHP bcmath extension
RUN docker-php-ext-install bcmath

# Install for image manipulation
RUN docker-php-ext-install exif

# Clear cache
RUN apt-get clean && rm -rf /var/lib/apt/lists/* /tmp/* /var/tmp/* /usr/share/doc/*

# MySQLi
RUN docker-php-ext-install mysqli && docker-php-ext-enable mysqli

# Создаём пользователя
ARG UID=1000
ARG GID=1000
ARG user=laravel
RUN useradd -G www-data,root -u $UID -d /home/$user $user && \
    mkdir -p /home/$user && chown -R $user:$user /var/project /home/$user

USER $user

FROM base AS local
COPY configs/local-php.ini $PHP_INI_DIR/php.ini

FROM base AS develop
COPY configs/development-php.ini $PHP_INI_DIR/php.ini

FROM base AS production
COPY configs/production-php.ini $PHP_INI_DIR/php.ini
