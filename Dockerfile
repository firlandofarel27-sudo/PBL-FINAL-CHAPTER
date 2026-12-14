
FROM php:8.5-apache

# Paket sistem yang dibutuhkan untuk ekstensi PostgreSQL dan mbstring
RUN apt-get update && apt-get install -y \
    libpq-dev \
    libonig-dev \
    && docker-php-ext-install -j"$(nproc)" \
    pdo_pgsql \
    mbstring \
    && rm -rf /var/lib/apt/lists/*

# Aktifkan modul Apache
RUN a2enmod rewrite headers

# Izinkan Apache membaca aturan .htaccess
RUN printf '<Directory /var/www/html>\n\
    AllowOverride All\n\
    Require all granted\n\
</Directory>\n' \
    > /etc/apache2/conf-available/titipin.conf \
    && a2enconf titipin

# Zona waktu aplikasi
ENV TZ=Asia/Jakarta

# Folder utama aplikasi
WORKDIR /var/www/html

# Folder upload harus tersedia dan bisa ditulis Apache
RUN mkdir -p /var/www/html/public/uploads \
    && chown -R www-data:www-data /var/www/html/public/uploads
