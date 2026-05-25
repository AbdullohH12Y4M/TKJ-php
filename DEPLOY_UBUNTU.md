# Panduan Deploy di Ubuntu (Git clone)

Panduan ini menjelaskan langkah-langkah untuk melakukan deploy aplikasi PHP di Ubuntu menggunakan `git clone`. Asumsikan Anda memiliki akses root atau user dengan `sudo`.

## Prasyarat
- Ubuntu 18.04+ atau Debian-based
- Akses ke server (SSH)
- Git
- Nginx
- PHP-FPM (versi sesuai kebutuhan aplikasi)
- MySQL / MariaDB (jika aplikasi memakai database)

## 1. Clone repository
Ganti `REPO_URL` dengan URL repository Anda.

```bash
sudo apt update
sudo apt install -y git
cd /var/www
sudo git clone REPO_URL crud-app-php
cd crud-app-php

# Jika ingin menaruh di lokasi lain, sesuaikan path di langkah Nginx
```

## 2. Install dependensi sistem
Contoh paket umum yang dibutuhkan:

```bash
sudo apt install -y nginx php-fpm php-mysql unzip curl
# optional: composer
sudo apt install -y composer || true
```

## 3. Database (jika perlu)
Jika aplikasi memerlukan database:

```bash
# Install MySQL/MariaDB jika belum terpasang
sudo apt install -y mariadb-server

# Amankan instalasi (opsional)
sudo mysql_secure_installation

# Buat database dan user, lalu impor SQL jika ada
mysql -u root -p
CREATE DATABASE nama_db CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
CREATE USER 'nama_user'@'localhost' IDENTIFIED BY 'password';
GRANT ALL PRIVILEGES ON nama_db.* TO 'nama_user'@'localhost';
FLUSH PRIVILEGES;
EXIT;

# Jika ada file dump SQL, impor:
# mysql -u nama_user -p nama_db < path/to/dump.sql
```

## 4. Konfigurasi file dan permission
Pastikan direktori `uploads` memiliki permission dan dimiliki oleh `www-data`:

```bash
sudo chown -R www-data:www-data /var/www/crud-app-php/uploads
sudo chmod -R 750 /var/www/crud-app-php/uploads

# Jika aplikasi butuh menulis file lain, sesuaikan permission
```

## 5. Gunakan `nginx.conf` bawaan (opsional)
Di repository terdapat file `nginx.conf` yang bisa digunakan sebagai dasar. Salin atau adaptasikan ke `/etc/nginx/sites-available/`.

```bash
sudo cp /var/www/crud-app-php/nginx.conf /etc/nginx/sites-available/crud-app-php.conf
sudo ln -s /etc/nginx/sites-available/crud-app-php.conf /etc/nginx/sites-enabled/

# Periksa konfigurasi nginx
sudo nginx -t
sudo systemctl reload nginx
```

Contoh poin yang perlu dicek di konfigurasi Nginx:
- `root` harus menunjuk ke folder tempat `index.html` atau `index.php` berada (mis. `/var/www/crud-app-php`)
- Pastikan `php-fpm` socket atau port sesuai (mis. `unix:/run/php/php8.1-fpm.sock` atau `127.0.0.1:9000`)

## 6. Konfigurasi PHP-FPM
Pastikan PHP-FPM berjalan dan poolnya menggunakan user `www-data`:

```bash
sudo systemctl enable --now php*-fpm
sudo systemctl status php*-fpm
```

Catatan: ganti `php*` dengan versi yang terpasang (mis. `php8.1-fpm`).

## 7. Menjalankan script setup repository (jika ada)
Jika repo menyediakan `setup.sh`, jalankan dengan hati-hati:

```bash
cd /var/www/crud-app-php
sudo chmod +x setup.sh
sudo ./setup.sh
```

File `setup.sh` mungkin melakukan instalasi atau inisialisasi — baca isinya dulu untuk memastikan aman.

## 8. Cek akses aplikasi
Buka browser dan akses `http://SERVER_IP/` atau domain yang sudah dikonfigurasi.

## 9. (Opsional) Pasang SSL dengan Certbot
Jika menggunakan domain publik, pasang Certbot untuk Nginx:

```bash
sudo apt install -y certbot python3-certbot-nginx
sudo certbot --nginx -d example.com -d www.example.com
```

## 10. Troubleshooting cepat
- Periksa log Nginx: `sudo tail -f /var/log/nginx/error.log`
- Periksa log PHP-FPM: biasanya di `/var/log/php*-fpm.log` atau `journalctl -u php*-fpm`
- Periksa permission file dan owner

## Referensi file dalam repo
- Konfigurasi Nginx contoh: [nginx.conf](nginx.conf#L1)
- Script setup (jika ada): [setup.sh](setup.sh#L1)
- API entrypoint: [api.php](api.php#L1)

---
Jika Anda ingin, saya bisa:
- Mengadaptasi `nginx.conf` dengan root yang tepat dan contoh server block lengkap.
- Membuat file systemd service atau script deploy otomatis.

Beritahu saya opsi mana yang diinginkan.
