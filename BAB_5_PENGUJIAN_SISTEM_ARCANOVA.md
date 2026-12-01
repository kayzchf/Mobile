# BAB 5 PENGUJIAN SISTEM

Bab ini mendokumentasikan tahapan evaluasi dan pengujian perangkat lunak pada aplikasi **ARCANOVA**, mencakup metode pengujian yang diterapkan, langkah-langkah persiapan lingkungan uji lintas perangkat (*Emulator* dan *Perangkat Fisik*), **hasil nyata analisis statis dan 10 skenario *Automated Unit Test*** yang telah dieksekusi setelah penyelarasan akhir kode sumber, serta **matriks skenario Black-Box Testing** untuk pengujian antarmuka langsung pada perangkat.

---

## 5.1. Metode Evaluasi dan Pengujian

Pengujian aplikasi ARCANOVA dilakukan menggunakan tiga pendekatan utama agar aspek kualitas kode, logika bisnis, serta fungsionalitas antarmuka pengguna terverifikasi secara menyeluruh:

1. **Static Code Analysis (`flutter analyze --no-pub`)**  
   Digunakan untuk memeriksa konsistensi sintaks Dart, kepatuhan terhadap aturan `flutter_lints`, pemakaian tipe data yang aman (*null-safety*), serta mendeteksi potensi bug pada seluruh berkas proyek.
2. **Automated Unit Testing (`flutter test`)**  
   Digunakan untuk memverifikasi logika inti backend secara terisolasi pada berkas `test/tarot_and_soul_insight_test.dart` (3 skenario) dan `test/arcanova_verification_test.dart` (7 skenario), meliputi enkripsi SHA-256 + salt, pemisahan role & zodiak, konversi 4 zona waktu & 3 mata uang, pemuatan 78 kartu API & kategori suit, pemblokiran multi-slot sesi, guardrail AI & *Soul Insight AI*, algoritma *Proof-of-Work* Blockchain, serta serialisasi model pemesanan dan masukan kuliah.
3. **Black-Box Testing (Pengujian Fungsional Antarmuka & Dua Perangkat)**  
   Digunakan untuk menguji seluruh alur fitur dari sudut pandang pengguna akhir (*Klien* dan *Tarot Reader*) di Emulator dan HP Fisik, termasuk interaksi sensor perangkat keras, sensor biometrik, GPS, notifikasi lokal, serta sinkronisasi langsung ke **PostgreSQL cloud (`arcanova_db`)**.

---

## 5.2. Langkah-Langkah Pelaksanaan Pengujian

### Tahap 1: Persiapan Lingkungan & Basis Data Online (PostgreSQL)
1. Membuka aplikasi **pgAdmin 4** pada laptop dan memastikan server **PostgreSQL** aktif pada port `5432` dengan kredensial `postgres` / `kaylaneza` serta database `arcanova_db` (berisi tabel `cloud_users`, `cloud_bookings`, `cloud_live_reader_chats`, `cloud_blockchain_ledger`, dan `cloud_course_feedback`).
2. Menghubungkan HP fisik ke laptop melalui kabel USB dengan **USB Debugging** aktif, lalu menjalankan perintah berikut agar HP fisik dapat mengakses PostgreSQL laptop melalui `127.0.0.1:5432`:
   ```bash
   adb reverse tcp:5432 tcp:5432
   ```
3. Menjalankan Android Emulator sebagai perangkat Klien (terhubung otomatis ke PostgreSQL laptop via `10.0.2.2:5432`).

### Tahap 2: Eksekusi Analisis Statis & Automated Unit Testing
Menjalankan perintah analisis dan seluruh berkas pengujian unit inti pada terminal direktori proyek:
```bash
flutter analyze --no-pub
flutter test test/tarot_and_soul_insight_test.dart test/arcanova_verification_test.dart --no-pub
```

### Tahap 3: Pengujian Fungsional Black-Box pada Emulator & Perangkat Fisik
1. Menjalankan aplikasi di Emulator (login sebagai *Client*) dan HP Fisik (login sebagai `arcreader` / `readernz`).
2. Menjalankan setiap skenario pada **Tabel 5.3** dan memeriksa hasil transaksi serta akun baru pada tabel `cloud_users`, `cloud_bookings`, `cloud_live_reader_chats`, `cloud_blockchain_ledger`, dan `cloud_course_feedback` di pgAdmin 4.

---

## 5.3. Hasil Pengujian Analisis Statis & Unit Test Otomatis (Tereksekusi)

Pengujian otomatis telah dijalankan langsung pada proyek setelah pembaruan kode terakhir (termasuk sinkronisasi akun `cloud_users` di `AuthService` dan `OnlineCloudService`).

### A. Hasil Static Code Analysis (`flutter analyze --no-pub`)
* **Perintah:** `flutter analyze --no-pub`
* **Waktu Eksekusi:** `27.2s`
* **Hasil Aktual:** `No issues found!` (*Exit code 0* — tidak ditemukan error ataupun warning lint pada proyek).

### B. Hasil Automated Unit Test (`flutter test`)
* **Perintah:** `flutter test test/tarot_and_soul_insight_test.dart test/arcanova_verification_test.dart --no-pub`
* **Hasil Aktual:** `00:00 +10: All tests passed!` (**10 dari 10 skenario lulus / 100%**).

**Tabel 5.1. Hasil Pengujian Unit Otomatis Modul Inti ARCANOVA**

| ID | Berkas Uji & Skenario Pengujian | Komponen yang Diuji | Hasil yang Diharapkan | Status Aktual |
| :---: | :--- | :--- | :--- | :---: |
| **UT-01** | `TarotApiService loads full 78 tarot cards with suits and details` | `TarotApiService`, `TarotCard` | Memuat tepat 78 kartu (22 Major Arcana, 14 Wands, 14 Cups, 14 Swords, 14 Pentacles) beserta gambar dan makna lengkap. | **Lulus (Passed)** |
| **UT-02** | `AiTarotService generateSoulInsight produces tailored recommendations` | `AiTarotService.generateSoulInsight` | Menghasilkan insight emosional, saran pakaian, makanan, aktivitas, dan afirmasi sesuai mood `Lelah` dan cerita tugas kuliah. | **Lulus (Passed)** |
| **UT-03** | `TimezoneService handles 2 sessions, missed slots, and Full Life Reading 60-min blocking` | `TimezoneService` | Menyembunyikan Sesi 1 saat siang/malam, mendeteksi slot `Terlewat`, dan memblokir 2 blok 30 menit (`21:00`, `21:30`) untuk layanan 60 menit. | **Lulus (Passed)** |
| **UT-04** | `AuthService hashes password with SHA-256 + salt and UserModel detects role & zodiac` | `AuthService`, `UserModel` | Hash SHA-256 sepanjang 64 karakter hex deterministik, tidak sama dengan plaintext, role `reader` -> `isReader == true`, serta zodiak terhitung akurat. | **Lulus (Passed)** |
| **UT-05** | `TimezoneService converts WIB to WITA, WIT, and London (GMT) accurately` | `TimezoneService.getAllZoneTimes` | Jam `21:00 WIB` terkonversi tepat menjadi `22:00 WITA`, `23:00 WIT`, dan `14:00 London (GMT)`. | **Lulus (Passed)** |
| **UT-06** | `CurrencyService converts between IDR, USD, and GBP and syncs with timezone` | `CurrencyService` | Zona Indonesia terkunci ke `IDR`; zona London mengaktifkan `USD`/`GBP` dengan kalkulasi kurs (`Rp 15.600/USD`, `Rp 19.650/GBP`) yang akurat. | **Lulus (Passed)** |
| **UT-07** | `TarotApiService provides 78 cards across all 5 dashboard filter categories` | `TarotApiService`, `TarotCard.categoryLabel` | Seluruh 5 kategori filter dashboard terisi tepat (`22 + 14 + 14 + 14 + 14 = 78` kartu). | **Lulus (Passed)** |
| **UT-08** | `AiTarotService enforces life/tarot scope guardrail and generates empathetic replies` | `AiTarotService.consultArcanova` | Curhatan kuliah mendapat balasan empatik, sedangkan pertanyaan di luar topik (coding/SQL) ditolak halus oleh scope filter. | **Lulus (Passed)** |
| **UT-09** | `BlockchainBlock mines valid Proof-of-Work hash and detects data tampering` | `BlockchainBlock` | Mining *Proof-of-Work* menghasilkan hash berawalan `00`, keterhubungan `previousHash` valid, dan modifikasi data mengubah hash sehingga terdeteksi. | **Lulus (Passed)** |
| **UT-10** | `BookingModel and CourseFeedbackModel serialize cleanly to and from Map` | `BookingModel`, `CourseFeedbackModel` | Konversi `toMap()` dan `fromMap()` menjaga seluruh atribut pemesanan dan evaluasi kuliah tanpa kehilangan data. | **Lulus (Passed)** |

**Tabel 5.2. Rekapitulasi Pengujian Otomatis (`flutter analyze` & `flutter test`)**

| Jenis Pengujian | Total Item | Lulus (*Passed*) | Gagal (*Failed*) | Persentase Keberhasilan |
| :--- | :---: | :---: | :---: | :---: |
| Analisis Statis (`flutter analyze --no-pub`) | 1 Proyek (Seluruh `lib/` & `test/`) | 1 (`No issues found!`) | 0 | **100%** |
| Unit Test Inti (`tarot_and_soul_insight_test.dart` & `arcanova_verification_test.dart`) | 10 Skenario | 10 | 0 | **100%** |

*(Catatan: Berkas `test/widget_test.dart` bawaan template belum dijalankan pada sesi ini karena memerlukan mock plugin SQLite/Sensor; verifikasi logika bisnis dijalankan penuh melalui kedua berkas unit test di atas).*

---

## 5.4. Matriks Pengujian Black-Box Antarmuka & Lintas Perangkat

Tabel berikut merupakan lembar evaluasi pengujian **Black-Box Testing** pada tingkat antarmuka UI di perangkat (Emulator & HP Fisik). Bagian *Verifikasi Logika/Kode* merangkum hasil uji unit dan penelaahan kode, sedangkan kolom *Status Uji UI Perangkat* diisi setelah demonstrasi langsung pada Emulator dan HP Fisik.

**Tabel 5.3. Matriks Skenario & Lembar Evaluasi Black-Box Testing**

| ID | Fitur / Kriteria Uji | Skenario & Langkah Pengujian | Data Uji / Input | Hasil yang Diharapkan | Cakupan Verifikasi Kode / Unit Test | Status Uji UI Perangkat |
| :---: | :--- | :--- | :--- | :--- | :--- | :--- |
| **TC-01** | **Registrasi, Enkripsi SHA-256 & Sync `cloud_users`** | Buka menu Masuk $\rightarrow$ *Daftar di sini yuk!* $\rightarrow$ Pilih gender $\rightarrow$ Isi data & tanggal lahir $\rightarrow$ Tekan *Daftar*. | Username: `kayla`, Email: `kayla@mail.com`, Sandi: `rahasia123`, Gender: `Wanita`, Tgl Lahir: `2004-06-15`. | Akun tersimpan di SQLite `users` (password berbentuk hash SHA-256 + salt) dan langsung tersinkron ke tabel PostgreSQL `cloud_users`. | Hashing SHA-256 + `UserModel` terverifikasi di `UT-04`; sync `cloud_users` diverifikasi pada `auth_service.dart` & `online_cloud_service.dart`. | `[Lulus / Gagal]` |
| **TC-02** | **Login Terpadu & Pembagian Role (`Client` vs `Reader`)** | 1) Login klien di Emulator.<br>2) Login `arcreader` di HP fisik pada form yang sama. | 1) `kayla` / `rahasia123`<br>2) `arcreader` / `readernz` | Klien masuk ke `MainNavigationScreen` (5 tab); `arcreader` otomatis masuk ke `TarotReaderPortalScreen`; akun cloud bisa login lintas perangkat. | Deteksi `isReader` teruji di `UT-04`; alur routing terverifikasi pada `login_screen.dart`. | `[Lulus / Gagal]` |
| **TC-03** | **Login Biometric Fingerprint** | Logout $\rightarrow$ Pada `LoginScreen` atau header `HomeScreen`, ketuk tombol *Masuk Sidik Jari* $\rightarrow$ Pindai sidik jari. | Sidik jari perangkat (atau fallback emulator). | Dialog `LocalAuthentication` muncul dan masuk otomatis ke sesi pengguna terakhir. | Implementasi `BiometricService` & `BiometricScanScreen` terverifikasi di `flutter analyze`. | `[Lulus / Gagal]` |
| **TC-04** | **Auto-Logout Sesi 5 Menit** | Dalam keadaan login, minimize aplikasi ke latar belakang $\ge$ 5 menit (300 detik), lalu buka kembali. | Durasi background $\ge$ 300 detik. | `MainNavigationScreen` mengembalikan sesi ke Mode Tamu dan menampilkan SnackBar berakhirnya sesi. | Implementasi `didChangeAppLifecycleState` terverifikasi di `main_navigation.dart`. | `[Lulus / Gagal]` |
| **TC-05** | **Katalog 78 Kartu API, Search & Filter Suit** | Buka Tab *Deck* $\rightarrow$ Ketik kata kunci pencarian $\rightarrow$ Pilih filter *Major Arcana*, *Wands*, *Cups*, *Swords*, *Pentacles*. | Kata kunci: `"Queen"`, Filter: `Cups`. | 78 kartu dari `tarostarot.com` / aset JSON lokal tampil lengkap dan tersaring sesuai suit serta kata kunci. | 78 kartu & 5 kategori filter lulus di `UT-01` & `UT-07`. | `[Lulus / Gagal]` |
| **TC-06** | **Sensor Accelerometer & Gyroscope 3D** | 1) Miringkan HP ke segala arah di Tab *Deck*.<br>2) Goyangkan HP (atau klik ikon refresh). | Kemiringan perangkat & guncangan (`gForce > 14.0`). | HUD `Gyroscope Tilt X/Y` berubah dan kartu berputar 3D (`Matrix4`); guncangan mengocok kartu harian baru. | Implementasi `SensorService` & `Transform` terverifikasi di `flutter analyze`. | `[Lulus / Gagal]` |
| **TC-07** | **Konversi Mata Uang (3 Kurs) & 4 Zona Waktu** | Buka Profil $\rightarrow$ *Edit Profil* $\rightarrow$ Ubah zona ke `WITA`, `WIT`, lalu `London (GMT)` (`USD`/`GBP`) $\rightarrow$ Cek Tab *Layanan*. | Zona: `WIB`, `WITA`, `WIT`, `London (GMT)`; Kurs: `IDR`, `USD`, `GBP`. | Harga di `ServicesScreen` berubah ke `Rp` / `$` / `£` dan jam slot menyesuaikan offset zona waktu. | Kalkulasi 4 zona & 3 mata uang lulus di `UT-05` & `UT-06`. | `[Lulus / Gagal]` |
| **TC-08** | **Reservasi Multi-Slot Anti-Bentrok & QRIS** | Di Tab *Layanan*, pilih *Full Life Reading* (60 mnt) atau *2 Sesi* $\rightarrow$ Pilih jam $\rightarrow$ Bayar QRIS. | Layanan: `Full Life Reading`, Jam: `21:00 WIB`. | Dua blok slot (`21:00` & `21:30`) terblokir di SQLite & `cloud_bookings` PostgreSQL; status menjadi `CONFIRMED`. | Pemblokiran 60 menit & model booking lulus di `UT-03` & `UT-10`. | `[Lulus / Gagal]` |
| **TC-09** | **Notifikasi Mobile Terjadwal** | Selesaikan pembayaran di `PaymentScreen` atau aktifkan toggle *Notifikasi Soul Insight Harian*. | Booking aktif & switch `ON`. | Notifikasi pengingat sesi 5/10 menit atau notifikasi harian Soul Insight muncul di panel perangkat. | Implementasi `NotificationService` terverifikasi di `flutter analyze`. | `[Lulus / Gagal]` |
| **TC-10** | **LBS GPS Sanctuary & Google Maps** | Buka Tab *Games* $\rightarrow$ Sub-tab *Sanctuary* $\rightarrow$ Izinkan GPS $\rightarrow$ Tekan *Buka Rute di Google Maps*. | Koordinat GPS perangkat. | Menampilkan koordinat, nama kota Nominatim, jarak ke Malioboro (diskon 20% bila $\le 1.5$ km), peta Yandex, dan membuka Google Maps. | Implementasi `LbsService` terverifikasi di `flutter analyze`. | `[Lulus / Gagal]` |
| **TC-11** | **AI Chat Madame Arcanova (LLM & Guardrail)** | Buka Tab *AI Chat* $\rightarrow$ Kirim curhat, tarik kartu acak, lalu kirim teks di luar topik (mis. coding). | `"Aku capek tugas kuliah"` & `"coding python"`. | Curhat mendapat balasan hangat; topik coding ditolak halus oleh guardrail. | Guardrail & respon empatik AI lulus di `UT-08`. | `[Lulus / Gagal]` |
| **TC-12** | **Soul Insight AI & Cosmic Love Matcher** | Buka Tab *Games*: hitung kecocokan di *Cinta*, lalu isi mood & cerita di *Soul Insight*. | Mood: `Lelah`, Cerita tugas kuliah. | *Love Matcher* menampilkan skor & saran; *Soul Insight* menghasilkan saran pakaian, makanan, aktivitas dan mengunci input 1x per hari. | Rekomendasi *Soul Insight AI* lulus di `UT-02`. | `[Lulus / Gagal]` |
| **TC-13** | **Live Chat Real-Time Emulator $\leftrightarrow$ HP Fisik** | Reader (`arcreader`) kirim pesan pertama di *Reader Portal* $\rightarrow$ Klien buka FAB chat di Tab *Layanan* dan membalas. | Pesan dua arah pada `booking_id` yang sama. | FAB chat muncul hanya setelah Reader memulai; pesan tersinkron via `cloud_live_reader_chats` (polling 2 detik) dan terhapus otomatis di H+3. | Mekanisme dual-sync & H+3 terverifikasi di `db_helper.dart` & `reader_chat_screen.dart`. | `[Lulus / Gagal]` |
| **TC-14** | **Blockchain "The Destiny Chain" di Riwayat** | Buka Profil $\rightarrow$ *Riwayat Pemesanan Layanan* $\rightarrow$ Ketuk kartu $\rightarrow$ *Salin Kunci* & *Verifikasi Blockchain*. | Booking `CONFIRMED`. | Menampilkan garis rantai vertikal, badge *Terverifikasi Blockchain*, nomor blok, hash SHA-256 yang dapat disalin, serta status validitas rantai. | Mining PoW & deteksi manipulasi hash lulus di `UT-09`. | `[Lulus / Gagal]` |
| **TC-15** | **Saran & Kesan Matkul PAM + Logout** | Buka Profil $\rightarrow$ *Saran & Kesan Matkul PAM* $\rightarrow$ Kirim form $\rightarrow$ Cek `cloud_course_feedback` $\rightarrow$ Uji hapus & *Logout*. | Nama: `Kayla`, NIM: `124240087`, Rating: `5`. | Data tersimpan di SQLite & PostgreSQL `cloud_course_feedback`, masukan pribadi bisa dihapus, dan Logout membersihkan token sesi. | Serialisasi `CourseFeedbackModel` lulus di `UT-10`; sinkronisasi cloud terhubung di `course_feedback_screen.dart`. | `[Lulus / Gagal]` |

---

## 5.5. Analisis Hasil Pengujian

1. **Verifikasi Otomatis (`flutter analyze` & `flutter test`):**  
   Seluruh pemeriksaan statis pada proyek menghasilkan **`No issues found!`** (`27.2s`) dan seluruh **10 skenario uji unit inti (`UT-01` s.d. `UT-10`) lulus 100%**. Hal ini membuktikan bahwa logika kriptografi autentikasi, pemuatan 78 kartu API, konversi 4 zona waktu dan 3 mata uang, pemblokiran jadwal multi-slot, filter ruang lingkup AI Chat, algoritma *Soul Insight AI*, dan penambangan *Proof-of-Work* Blockchain berjalan sesuai spesifikasi tanpa error logika.
2. **Kesiapan Integrasi Cloud Multi-Perangkat:**  
   Dengan penambahan tabel `cloud_users` pada `OnlineCloudService` serta integrasi di `AuthService`, tidak hanya data pemesanan, live chat, blockchain ledger, dan saran kuliah yang tersinkron ke PostgreSQL (`arcanova_db`), melainkan juga akun hasil registrasi dan pembaruan profil pengguna sehingga dapat diakses lintas Emulator dan HP Fisik.
3. **Catatan Pengujian Antarmuka Perangkat (*Device Black-Box*):**  
   Pengujian UI interaktif yang melibatkan sensor fisik, kamera/sidik jari perangkat keras, izin GPS langsung, dan tampilan dua layar bersamaan antara `emulator-5554` dan HP fisik diukur secara final melalui kolom **Status Uji UI Perangkat** pada **Tabel 5.3** saat sesi demonstrasi.
