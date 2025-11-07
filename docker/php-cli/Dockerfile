ARG PHP_CLI_VERSION

FROM php:${PHP_CLI_VERSION}-cli AS base

ARG DEBIAN_FRONTEND=noninteractive

RUN echo "Acquire::http::Proxy \"$HTTP_PROXY\";" > /etc/apt/apt.conf.d/01proxy && \
    echo "Acquire::https::Proxy \"$HTTP_PROXY\";" >> /etc/apt/apt.conf.d/01proxy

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

# Install
RUN apt-get install -y --no-install-recommends imagemagick

# Clear cache
RUN apt-get clean && rm -rf /var/lib/apt/lists/* /tmp/* /var/tmp/* /usr/share/doc/*

# Install MySQLi
RUN docker-php-ext-install mysqli && docker-php-ext-enable mysqli

# Install PDO
RUN docker-php-ext-install pdo_mysql

COPY --from=composer:latest /usr/bin/composer /usr/bin/composer

# Create and change user
ARG UID=1000
ARG GID=1000
ARG user=php-cli

# Create system user to run Composer and Artisan Commands
RUN useradd -G www-data,root -u $UID -d /home/$user $user
RUN mkdir -p /home/$user/.composer && \
    chown -R $user:$user /home/$user && \
    chown $UID:$UID /usr/bin/composer

# working dir and ownership
RUN chown -R $user:$user /var/project

USER $user
# End create and change user

FROM base AS local

FROM base AS develop

FROM base AS production