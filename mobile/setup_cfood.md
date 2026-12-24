# Menjalankan Aplikasi Cfood

Dokumen ini menjelaskan langkah‑langkah minimal untuk menyiapkan dan menjalankan **backend** (Laravel) serta **aplikasi mobile** (Flutter) pada mesin Windows.

---

## Prasyarat

- **PHP 8.2+** dan **Composer**
- **Node.js 18+** serta **npm** (untuk aset Vite)
- **MySQL** (atau MariaDB yang kompatibel)
- **Flutter SDK** (versi stabil terbaru) dengan Android SDK / Xcode terpasang untuk platform target
- **Git** (untuk meng‑clone repositori)
- **OpenSSL** (dibutuhkan Laravel untuk menghasilkan kunci aplikasi)

Pastikan semua alat di atas sudah berada di `PATH` sistem.

---

## 1. Backend (Laravel)

1. Buka terminal dan masuk ke folder `backend`:
   ```cmd
   cd backend
   ```
2. Salin file contoh environment dan sesuaikan kredensial basis data:
   ```cmd
   copy .env.example .env
   ```
   Buka `.env` 
   ```
   DB_CONNECTION=mysql
   DB_HOST=127.0.0.1
   DB_PORT=3306
   DB_DATABASE=cfood
   DB_USERNAME=nama_user_anda
   DB_PASSWORD=password_anda
   ```
3. Instal dependensi PHP:
   ```cmd
   composer install
   ```
4. Buat kunci aplikasi Laravel:
   ```cmd
   php artisan key:generate
   ```
5. Jalankan migrasi basis data (membuat tabel):
   ```cmd
   php artisan migrate
   ```
6. (Opsional) Isi basis data dengan data contoh:
   ```cmd
   php artisan db:seed
   ```
7. Instal aset front‑end (Vite) dan mulai server pengembangan:
   ```cmd
   npm install
   npm run dev
   ```
8. Mulai server HTTP Laravel:
   ```cmd
   php artisan serve
   ```
   API akan tersedia di `http://127.0.0.1:8000`.

---

## 2. Aplikasi Mobile (Flutter)

1. Buka terminal baru dan masuk ke folder `mobile`:
   ```cmd
   cd mobile
   ```
2. Unduh dependensi Dart/Flutter:
   ```cmd
   flutter pub get
   ```
3. Hubungkan perangkat atau jalankan emulator (Android Studio, VS Code, atau iOS Simulator).
4. Jalankan aplikasi:
   ```cmd
   flutter run
   ```
   Aplikasi akan dikompilasi dan diluncurkan pada perangkat yang dipilih.

### Catatan khusus Android
- Pastikan variabel `ANDROID_HOME` mengarah ke direktori Android SDK.
- Buat atau jalankan Android Virtual Device (AVD) lewat Android Studio atau perintah:
  ```cmd
  flutter emulators --launch <id_emulator>
  ```

### Catatan khusus iOS (hanya macOS)
- Buka `ios/Runner.xcworkspace` di Xcode dan pilih simulator.
- Jalankan `flutter run` dari terminal; Xcode akan menangani proses build.

---

## 3. Menjalankan pada HP Fisik (WiFi yang Sama)

Secara bawaan `lib/core/constants/app_constants.dart` memakai `http://10.0.2.2:8000/api`, yaitu alias khusus **Android Emulator**. Alamat ini tidak dikenal oleh HP fisik yang tersambung lewat USB/WiFi, sehingga login gagal dengan pesan *"Terjadi kesalahan. Periksa koneksi dan coba kembali."*

### 3.1 Ganti IP pada `app_constants.dart`

1. Cari alamat IPv4 PC pada adapter WiFi/LAN yang sama dengan HP:
   ```cmd
   ipconfig | findstr /i "IPv4"
   ```
   Misalkan hasilnya `192.168.1.5`. Pastikan IP ini benar-benar milik adapter yang aktif (bukan adapter virtual Docker/WSL/VMware/Hotspot).

2. Buka `mobile/lib/core/constants/app_constants.dart` dan ganti baris Android:
   ```dart
   static String get baseUrl {
     if (defaultTargetPlatform == TargetPlatform.android) {
       return 'http://192.168.1.5:8000/api';   // IP PC, bukan 10.0.2.2
     }
     return 'http://127.0.0.1:8000/api';
   }
   ```
   `imageBaseUrl` disusun otomatis dari `baseUrl` → `http://192.168.1.5:8000/storage`, jadi tidak perlu diubah terpisah.

3. Pastikan HP dan PC berada di **WiFi yang sama** (matikan data seluler bila perlu) dan tidak ada AP isolation.

### 3.2 Perintah menjalankan

**Terminal 1 — backend** (wajib `--host=0.0.0.0` agar Laravel mendengarkan semua antarmuka, bukan cuma `127.0.0.1`):
```cmd
cd backend
php artisan serve --host=0.0.0.0 --port=8000
```

**Terminal 2 — firewall** (jalankan **PowerShell / CMD sebagai Administrator**):
```cmd
netsh advfirewall firewall add rule name="Laravel 8000" dir=in action=allow protocol=TCP localport=8000
```

**Terminal 3 — aplikasi**:
```cmd
cd mobile
flutter pub get
flutter run
```

Urutan yang disarankan: `php artisan serve` → aturan firewall → `flutter run`. Setelah mengganti `baseUrl`, lakukan **Hot Restart** bila aplikasi sudah berjalan.

### 3.3 Verifikasi sebelum login

```cmd
curl.exe -i http://192.168.1.5:8000/
```
Di PowerShell gunakan `curl.exe` (bukan `curl`, yang merupakan alias `Invoke-WebRequest`). Respons apa pun dari Laravel — halaman selamat datang, JSON 404, atau `405 Method Not Allowed` untuk `/api/login` (route POST-only) — berarti koneksi sudah tembus.

Uji tertinggi: buka `http://192.168.1.5:8000/` dari **browser HP**. Saat tombol Masuk ditekan, terminal `php artisan serve` harus mencetak baris `POST /api/login`. Kalau tidak ada baris itu, request belum sampai ke Laravel.

### 3.4 Menghapus aturan firewall

Aturan `netsh` bersifat **persisten** (tetap ada setelah restart PC). Hapus bila sudah selesai testing, pindah ke jaringan publik, atau kembali ke emulator/USB:
```cmd
netsh advfirewall firewall delete rule name="Laravel 8000"
```

Untuk membatasi hanya pada jaringan privat, hapus lalu buat ulang dengan `profile=private`:
```cmd
netsh advfirewall firewall add rule name="Laravel 8000" dir=in action=allow protocol=TCP localport=8000 profile=private
```

Cek aturan yang aktif:
```cmd
netsh advfirewall firewall show rule name="Laravel 8000"
```

### 3.5 Alternatif: lewat kabel USB (tanpa WiFi & tanpa firewall)

Kembalikan `baseUrl` Android ke `http://127.0.0.1:8000/api`, lalu:
```cmd
php artisan serve --host=127.0.0.1 --port=8000
adb reverse tcp:8000 tcp:8000
adb reverse --list
flutter run
```
`adb reverse` meneruskan `127.0.0.1:8000` di HP lewat kabel ke PC. Aturan firewall **tidak diperlukan** pada jalur ini, tetapi perintah `adb reverse` harus diulang setiap kali kabel dicabut atau `adb` restart, lalu lakukan Hot Restart. Bila berpindah dari skenario WiFi, bersihkan juga: `adb reverse --remove-all`.

### 3.6 Ringkasan skenario

| Skenario | `baseUrl` Android | Perintah server | Firewall |
|---|---|---|---|
| Emulator | `http://10.0.2.2:8000/api` | `php artisan serve` | tidak perlu |
| HP fisik + WiFi | `http://<IP-PC>:8000/api` | `php artisan serve --host=0.0.0.0 --port=8000` | `add rule ...` |
| HP fisik + USB | `http://127.0.0.1:8000/api` | `php artisan serve --host=127.0.0.1 --port=8000` + `adb reverse` | tidak perlu |

> `MAIL_MAILER=log` pada `.env` membuat kode OTP registrasi ditulis ke `backend/storage/logs/laravel.log`, bukan dikirim ke email sungguhan. Ini bukan gangguan koneksi.

---

## 4. Pemecahan Masalah Umum

- **Ekstensi PHP yang hilang** – instal `ext-pdo_mysql`, `ext-openssl`, `ext-json` melalui manajer paket PHP Anda.
- **Port bentrok** – bila port `8000` sudah dipakai, jalankan Laravel pada port lain: `php artisan serve --port=8080`. Sesuaikan juga port pada `baseUrl` dan aturan firewall.
- **Gagal build Flutter** – jalankan `flutter doctor` dan perbaiki masalah yang dilaporkan.
- **Kesalahan koneksi basis data** – pastikan MySQL berjalan dan kredensial di `.env` sudah benar.
- **Login: "Terjadi kesalahan. Periksa koneksi dan coba kembali."** – pada HP fisik hampir selalu karena `10.0.2.2` masih dipakai, `php artisan serve` tidak diberi `--host=0.0.0.0`, atau aturan firewall inbound port 8000 belum ada. Ikuti bagian 3. Pesan yang sama juga muncul bila Laravel membalas halaman error HTML 500; cek `backend/storage/logs/laravel.log`.
- **IP PC berubah (DHCP)** – jalankan lagi `ipconfig | findstr /i "IPv4"` dan perbarui `baseUrl` di `app_constants.dart`, lalu Hot Restart.
- **OTP tidak masuk email** – baca `backend/storage/logs/laravel.log` karena `MAIL_MAILER=log`.

---

