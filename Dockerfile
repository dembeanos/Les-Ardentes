# Base PHP + Apache
FROM php:8.2-apache

# Activer mod_rewrite
RUN a2enmod rewrite

# Installer dépendances système et extensions PHP
RUN apt-get update \
 && apt-get install -y \
      libpq-dev \
      libzip-dev \
      unzip \
      git \
 && docker-php-ext-install pdo_pgsql zip \
 && rm -rf /var/lib/apt/lists/*

# Composer global
COPY --from=composer:2 /usr/bin/composer /usr/bin/composer

# php.ini
COPY php.ini /usr/local/etc/php/

# Copier la config Apache
COPY /000-default.conf /etc/apache2/sites-available/000-default.conf

# Définir le dossier de travail
WORKDIR /var/www/html

# Copier tout le code + composer.json/lock avant composer install
COPY composer.json composer.lock ./
# Installer les dépendances composer
RUN composer install --no-dev --optimize-autoloader
COPY src/ ./src/
COPY public/ ./public/
COPY views/ ./views/
COPY public/.htaccess ./public/.htaccess


# Installer APCu
RUN apt-get update && apt-get install -y libpcre2-dev \
 && pecl install apcu \
 && docker-php-ext-enable apcu

# Permissions
RUN chown -R www-data:www-data /var/www/html \
 && chmod -R 755 /var/www/html

# Expose et lancer Apache
EXPOSE 80
CMD ["apache2-foreground"]
