# Rencana Perubahan Aplikasi dan Laporan — ARCANOVA (v6 — Master Plan Lengkap BAB I–VI)

> **Status Dokumen:** *Master Plan 100% Lengkap (`BAB I` s.d. `BAB VI` + Refaktor Flutter + Strategi Aset Visual Figma/Canva/Google Docs).*  
> **Kepatuhan Rubrik:** *100% mengikuti **PDF Format Final Project DPP (Hal. 1–5)** tanpa subbab ekstra, tanpa gimik, dan konsisten lintas semua lapisan.*  
> **Posisi Saat Ini:** Belum ada perubahan pada kode (`lib/`), Canva (`DAHb6TZqEAs`), Google Docs, maupun Figma — siap dieksekusi kapan pun Anda memberi aba-aba.

---

## 1. Ringkasan Seluruh Keputusan yang Sudah Dikunci (*Locked Decisions*)

| No | Keputusan | Status Terkunci | Ringkasan Implementasi (Aplikasi & Laporan) |
| :-: | :--- | :--- | :--- |
| **1** | **Rubrik Struktur Laporan** | **100% Sesuai PDF DPP** | Hanya memuat subbab yang diminta di *Format Laporan Final Project DPP (Hal. 2–5)*. Subbab ekstra di luar rubrik (`Hook Model Canvas`, `Trouble Finder`, `Feature Mapping 2.4`, `Model Konseptual 3.2`, `Crazy 8 4.2`) **dihapus**. |
| **2** | **Zona Waktu & Mata Uang** | **Opsi Z-A — Standar Tunggal `WIB` & `IDR`** | Hapus `London (GMT)`, `USD`, `GBP`, serta switcher `WIB/WITA/WIT`. Seluruh jadwal menggunakan **`21.00–03.00 WIB`**, mata uang tunggal **`IDR`**, pembayaran **`QRIS`**. Zona waktu dikeluarkan dari daftar Masalah Utama BAB I. |
| **3** | **Navigasi Bawah & `Mystic Hub`** | **Opsi T-A — 4 Tab Fokus** | Hapus `MysticHubScreen` (*Cosmic Love Matcher*, *Feng Shui statis*, *GPS Malioboro*) & `LbsService`. Navigasi bawah diringkas menjadi **4 Tab**: `Beranda`, `Layanan`, `AI Chat`, `Profil`. Fitur **Spread 3-Kartu (*Past · Present · Future*)** & **Bagikan Kartu Refleksi (*Share Insight Card*)** ditempatkan di `Beranda`. |
| **4** | **Blockchain / *The Destiny Chain*** | **DIHAPUS TOTAL** | Hapus `blockchain_service.dart`, `blockchain_block.dart`, `blockchain_ledger`, nomor blok palsu `840000 + hashCode`, dan klaim blockchain/ledger di seluruh bab. `OrderHistoryScreen` menjadi **Riwayat Pemesanan Sesi** standar. |
| **5** | **Biometric (`local_auth`)** | **DIHAPUS TOTAL** | Hapus `biometric_scan_screen.dart` (`S-12`), `biometric_service.dart`, dependensi `local_auth`, tombol/ikon sidik jari di `Auth`/`Beranda`/`Profil`, serta `F-04`. Autentikasi fokus pada *Guest Mode*, login standar ter-hash (*SHA-256 + salt*), persistensi sesi, dan hapus chat **H+3**. |
| **6** | **Perbaikan Bug Teknis Wajib** | **DISETUJUI (*Okey*)** | Jam operasional disamakan **`21:00–03:00 WIB`**, hapus hardcoded `_unreadReaderCount = 1`, tambahkan expiry state & tampilan jujur *Simulasi QRIS (Sandbox)*, dukungan opsional `--dart-define=GEMINI_API_KEY` + fallback transparan, persistensi sesi login di `main.dart`, dan hapus *dead code* matkul PAM (`CourseFeedbackScreen`, `OnlineCloudService`). |

---

## 2. Kepatuhan 100% terhadap Rubrik PDF Format Final Project DPP

Tabel berikut memetakan struktur laporan baru agar **100% sesuai PDF ketentuan** tanpa bab/subbab tambahan yang tidak diminta:

| Bab | Subbab Wajib Menurut PDF DPP | Subbab Lama yang **Dihapus** agar 100% Sesuai Rubrik |
| :--- | :--- | :--- |
| **COVER** | Judul Project/Nama Aplikasi, Tema & Permasalahan Utama, Logo Kampus, Nama Kelompok & Anggota (NIM), Mata Kuliah & Dosen Pengampu | — *(dipertahankan & diselaraskan tema)* |
| **BAB I** (*Strategy Plane*) | `1.1 Latar Belakang Masalah`<br>`1.2 Product Objectives (Tujuan Produk & Bisnis)`<br>`1.3 User Needs (Kebutuhan Pengguna)`<br>`1.4 Discover the Challenge (HMW & AARRR Framework)` | ❌ `1.3.4 Model Keterikatan Perilaku: Hook Model Canvas` (`Tabel 1.6`)<br>❌ `1.3.5 Trouble Finder dan Metode Penemuan Masalah`<br>❌ `1.5 Ringkasan Strategy Plane` *(opsional, bisa ditiadakan agar 100% 4 subbab inti PDF)* |
| **BAB II** (*Scope Plane*) | `2.1 Functional Specifications (Kebutuhan Fungsional)`<br>`2.2 Content Requirements (Kebutuhan Konten)`<br>`2.3 Non-Functional Requirements (Kebutuhan Non-Fungsional)` | ❌ `2.4 Klasifikasi Tipe Pengguna dan Pemetaan Fitur (Feature Mapping)` *(peran aktor sudah tercakup langsung pada kolom `Tipe Pengguna` di `Tabel 2.1`)*<br>❌ `2.5 Ringkasan Scope Plane` |
| **BAB III** (*Structure Plane*) | `3.1 Interaction Design (Desain Interaksi)`<br>`3.2 Information Architecture (Arsitektur Informasi)`<br>`3.3 User Flows (Alur Pengguna)` | ❌ `3.2 Model Konseptual (Conceptual Model)` (`Gambar 3.1`)<br>❌ `3.5 Ringkasan Structure Plane` |
| **BAB IV** (*Skeleton Plane*) | `4.1 Interface Design (Desain Antarmuka / Wireframe)`<br>`4.2 Information Design & Wayfinding`<br>`4.3 Navigation Design (Rancangan Navigasi)` | ❌ `4.2 Sketsa Delapan Momen Penting (Crazy 8)` (`Tabel 4.2` & `Gambar 4.4` duplikat)<br>❌ `4.5 Ringkasan Skeleton Plane` |
| **BAB V** (*Surface Plane & Style Guide*) | `5.1 Sensory Design (Visual Interface)`<br>`5.2 Color Palette & Typography (Palet Warna & Tipografi)` *(termasuk aturan 60-30-10, font, hirarki, keterbacaan)*<br>`5.3 Style Guide / UI Kit` *(tombol, ikon, komponen UI, konsistensi visual)* | ❌ Paragraf/heading kosong `[318]` & keterangan warna *"rantai blockchain"* pada `#00D2FF` |
| **BAB VI** (*Kesimpulan & Tautan Luaran*) | `6.1 Kesimpulan Project` *(ringkasan solusi & potensi pengembangan)*<br>`6.2 Tautan Luaran (Deliverables Link)` *(Interactive Prototype & Video Walkthrough/Presentasi)* | ❌ Klaim blockchain, GPS, biometrik, dan multi-zona waktu pada ringkasan solusi |

---

## 3. Draf Final BAB I (*Strategy Plane* — Siap Audit Penuh)

> Seluruh alur dari **Masalah (`1.1.1`) → Kebutuhan (`1.1.2`) → Tujuan (`1.2`) → Persona & Kebutuhan (`1.3`) → HMW & AARRR (`1.4`)** di bawah ini 100% saling terhubung dan bebas *gimmick*.

### 1.1 Latar Belakang Masalah

#### 1.1.1 Masalah yang terjadi saat ini
1. **Hambatan akses awal, stigma sosial, dan kesulitan memahami tarot:** Calon pengguna baru sering ragu mencoba layanan tarot karena cemas dihakimi lingkungan sekitar atau langsung diwajibkan mendaftar akun dengan data pribadi sebelum dapat mencoba aplikasi, sementara arti simbolik kartu tarot sulit dipahami pemula tanpa panduan yang interaktif dan terstruktur.
2. **Pemesanan konsultasi masih manual dan rawan bentrok jadwal (*double booking*):** Pada layanan konsultasi konvensional berbasis DM media sosial atau pesan singkat admin, calon klien harus menanyakan ketersediaan slot secara manual, menunggu balasan konfirmasi pembayaran yang lambat, serta rentan mengalami bentrok jadwal ketika ingin mengambil sesi panjang atau beberapa sesi berturut-turut.
3. **Keterbatasan jam praktik konsultan manusia dan kekhawatiran privasi curhat:** Konsultan tarot manusia memiliki jam praktik terjadwal yang terbatas (malam hari **`21.00–03.00 WIB`** dan berbayar), sehingga pengguna tidak selalu memiliki ruang refleksi instan saat gelisah di siang hari atau di luar jadwal sesi; di sisi lain, klien khawatir identitas dan riwayat curhat pribadinya tersimpan selamanya di server penyedia jasa atau terekspos ke nomor kontak pribadi.

#### 1.1.2 Kebutuhan pengguna yang belum terpenuhi
> Pengguna membutuhkan ruang refleksi digital yang aman dan bebas penghakiman (*safe space*), dapat dieksplorasi secara instan tanpa registrasi paksa, menyediakan teman bicara AI 24 jam di luar jadwal praktik reader, memiliki alur pemesanan slot malam otomatis yang mencegah bentrok antarsesi dengan riwayat transaksi yang rapi, serta menjamin kerahasiaan isi percakapan melalui kebijakan penghapusan riwayat obrolan secara berkala (**H+3**).

#### 1.1.3 Peluang yang tersedia
> Pemanfaatan pengembangan aplikasi mobile lintas platform (*Flutter*), sensor gerak perangkat (*Gyroscope* dan *Accelerometer*) untuk interaksi kartu 3D yang taktil, asisten reflektif berbasis kecerdasan buatan (*AI Confidante*), serta sistem manajemen reservasi slot otomatis berbasis pembayaran digital **`QRIS (IDR)`** membuka peluang menghadirkan aplikasi *Cyber-Mystic* ARCANOVA yang memadukan eksplorasi tarot mandiri, penjadwalan bebas bentrok, dan konsultasi privat dalam satu platform terpadu.

#### 1.1.4 Tujuan yang ingin dicapai
> Merancang dan membangun aplikasi mobile ARCANOVA sebagai platform eksplorasi tarot modern dan pendampingan refleksi diri yang menyediakan akses tamu instan tanpa login, ensiklopedia 22 kartu Major Arcana beserta fitur **Spread 3-Kartu** dan berbagi kartu refleksi, reservasi jadwal malam (`21.00–03.00 WIB`) bebas bentrok dengan pembayaran `QRIS (IDR)`, asisten curhat AI 24 jam yang empatik dan terjaga batas topiknya, serta ruang konsultasi langsung bersama Tarot Reader yang menjaga privasi melalui penghapusan otomatis percakapan setelah **H+3**.

---

### 1.2 Product Objectives (Tujuan Produk & Bisnis) — `Tabel 1.1`

| ID | Sasaran | Kebutuhan Pengguna yang Dipenuhi | Manfaat Bisnis / Organisasi | Nilai Unggulan Produk | Indikator Kinerja (Target) |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **PO-01** | Menyediakan akses eksplorasi kartu tarot instan tanpa registrasi awal. | Pengguna dapat mengenal makna kartu tarot, menarik kartu harian, dan mencoba *Spread 3-Kartu* sebelum membuat akun. | Menurunkan tingkat pembatalan di awal (*drop-off*) dan meningkatkan ketertarikan calon pengguna. | *Guest Mode* otomatis, dek kartu 3D responsif *Gyroscope*, ensiklopedia 22 Major Arcana, serta fitur *Spread 3-Kartu* & bagikan kartu refleksi. | Pengguna tamu dapat menarik kartu harian, membuka *spread*, dan mencari arti kartu tanpa login. |
| **PO-02** | Mengotomatiskan pemesanan jadwal dan mencegah bentrok multi-sesi. | Klien memperoleh kepastian slot malam (`21.00–03.00 WIB`), transparansi harga Rupiah (`IDR`), dan status transaksi jelas tanpa chat admin manual. | Menghilangkan kesalahan pencatatan antrean manual dan memudahkan Tarot Reader memantau sesi yang sudah dibayar lunas. | Katalog 4 paket konsultasi (`IDR`), penjadwalan malam dengan *Sequential Auto-Blocking* (1–6 slot), simulasi checkout `QRIS` bertimer, pengingat 5/10 menit, dan Riwayat Pemesanan Sesi. | Tidak terjadi bentrok slot pada pemesanan 1–6 sesi beruntun dan seluruh pesanan terbayar tercatat akurat pada halaman riwayat. |
| **PO-03** | Menyediakan ruang curhat reflektif berbasis AI 24 jam di luar jadwal reader. | Pengguna dapat bercerita dan memperoleh refleksi kartu virtual kapan saja tanpa menunggu jadwal konsultasi malam berbayar. | Meningkatkan intensitas penggunaan harian dan menjadi jembatan pengenalan sebelum konsultasi bersama reader manusia. | Asisten AI **Madame Arcanova** dengan penyaring batas topik aman dan penarikan kartu virtual kontekstual. | AI mampu memberi respons empatik pada topik relevan serta menolak topik di luar lingkup konsultasi secara santun. |
| **PO-04** | Menjaga privasi percakapan klien serta memisahkan operasional klien dan reader. | Klien merasa aman karena akun terenkripsi dan isi curhat tidak tersimpan permanen; reader tidak perlu membagikan nomor kontak pribadi. | Membangun reputasi dan kepercayaan jangka panjang sebagai ruang konsultasi digital yang menghargai privasi. | Penyimpanan kata sandi ter-hash (*SHA-256 + salt*), penghapusan otomatis obrolan live chat pada **H+3**, serta Portal Khusus Tarot Reader terpisah. | Kata sandi tidak tersimpan dalam teks biasa, pesan live chat >3 hari terhapus otomatis, dan akses klien/reader terpisah sesuai peran. |

---

### 1.3 User Needs (Kebutuhan Pengguna)

#### 1.3.1 Segmentasi Pengguna
- **Usia:** 18–35 tahun (Generasi Z dan milenial muda).
- **Pendidikan dan pekerjaan:** Mahasiswa perguruan tinggi dan pekerja profesional muda.
- **Domisili:** Pengguna perkotaan di Indonesia dengan transaksi domestik Rupiah (`IDR`) dan standar waktu praktik **`WIB`**.
- **Perangkat:** Smartphone Android (versi 8.0 ke atas) dan iOS yang mendukung sensor gerak (*Gyroscope* & *Accelerometer*).
- **Psikografis:** Terbuka terhadap media refleksi diri simbolik (tarot, afirmasi, dan arketipe kepribadian), kerap mengalami stres akademik/pekerjaan atau kebimbangan relasi, serta sangat peduli terhadap anonimitas dan privasi riwayat percakapan.

#### 1.3.2 Persona Pengguna (`Tabel 1.2` – `Tabel 1.4`)

**Tabel 1.2 Persona P-01: Rania Safira (*Casual Seeker* / Klien Pemula)**
| Aspek | Uraian |
| :--- | :--- |
| **Profil** | Perempuan, 21 tahun, mahasiswi tingkat akhir di Yogyakarta, aktif di media sosial, menyukai konten afirmasi harian dan *self-reflection*. |
| **Motivasi** | Mencari ketenangan pikiran dan sudut pandang positif saat jenuh menghadapi revisi skripsi maupun dinamika pertemanan tanpa merasa dihakimi. |
| **Goals** | Menarik kartu nasihat harian atau *Spread 3-Kartu* secara cepat; memahami arti kartu Major Arcana dengan bahasa sederhana; curhat ringan ke AI kapan saja; membagikan kutipan kartu refleksi yang estetik tanpa membocorkan masalah pribadinya. |
| **Pains** | Malas mengisi formulir pendaftaran panjang sebelum mencoba aplikasi; takut curhatannya diketahui teman sekitar; bingung menafsirkan simbol kartu tarot sendiri. |
| **Peran** | Pengguna Tamu (*Unregistered*) yang dapat beralih menjadi Klien Terdaftar (*Registered*). |

**Tabel 1.3 Persona P-02: Dimas Prasetyo (*Deep Spiritual Seeker* / Klien Reguler)**
| Aspek | Uraian |
| :--- | :--- |
| **Profil** | Laki-laki, 28 tahun, *product manager* di Jakarta, berpenghasilan mandiri, terbiasa bertransaksi digital via `QRIS`. |
| **Motivasi** | Memperoleh kejernihan sudut pandang dalam keputusan karier strategis dan komitmen relasi jangka panjang melalui sesi konsultasi mendalam. |
| **Goals** | Memesan paket mendalam (*Full Life Reading* 60 menit / beberapa slot berturut-turut) pada **jadwal malam (`21.00–03.00 WIB`)** sepulang kerja tanpa bentrok; membayar praktis lewat `QRIS (IDR)`; melihat status dan riwayat pemesanan sesi secara jelas di akunnya. |
| **Pains** | Pernah mengalami proses booking via DM/WA yang lambat dan jadwal bertabrakan; khawatir riwayat obrolan pribadinya disimpan selamanya di server penyedia jasa. |
| **Peran** | Klien Terdaftar (*Registered User*). |

**Tabel 1.4 Persona P-03: Master Alistair (*Professional Tarot Reader* / Konsultan Mitra)**
| Aspek | Uraian |
| :--- | :--- |
| **Profil** | Laki-laki, 31 tahun, praktisi pembaca tarot profesional di Yogyakarta yang membuka sesi daring setiap malam (`21.00–03.00 WIB`). |
| **Motivasi** | Memberikan pendampingan tarot yang terstruktur dan profesional tanpa kerepotan mencatat antrean maupun memeriksa bukti transfer secara manual. |
| **Goals** | Memantau seluruh jadwal klien yang sudah terbayar lunas dalam satu portal khusus; memulai ruang *live chat* hanya ketika jam sesi tiba; menjaga privasi nomor pribadi. |
| **Pains** | Kewalahan mencocokkan antrean manual saat klien mengambil multi-sesi; rawan tertipu bukti transfer manual; terganggu bila klien menghubungi nomor WhatsApp pribadi di luar jam operasional. |
| **Peran** | Praktisi Mitra (*Tarot Reader Role*). |

#### 1.3.3 Matriks Kebutuhan Pengguna Terprioritaskan (`Tabel 1.5`)

| ID | Deskripsi Kebutuhan Pengguna | Kategori Garrett | Persona | Prioritas |
| :--- | :--- | :--- | :--- | :--- |
| **N-01** | Mengakses aplikasi, melihat ensiklopedia kartu, menarik kartu harian 3D, serta mencoba *Spread 3-Kartu* tanpa registrasi akun di awal. | Fungsionalitas & Informasi | P-01 | Must-Have |
| **N-02** | Perlindungan akun (kata sandi ter-hash) serta jaminan kerahasiaan percakapan melalui penghapusan otomatis obrolan live chat setelah **H+3**. | Fungsionalitas | P-01, P-02 | Must-Have |
| **N-03** | Teman refleksi AI empatik yang tersedia 24 jam di luar jam praktik malam reader dengan batasan topik konsultasi yang aman. | Informasi & Fungsionalitas | P-01, P-02 | Should-Have |
| **N-04** | Ensiklopedia 22 kartu Major Arcana yang mudah dicari, disaring berdasarkan elemen, dan dapat dibagikan sebagai kartu refleksi visual umum. | Informasi | P-01 | Could-Have |
| **N-05** | Katalog 4 paket layanan transparan (`IDR`), pemilihan jadwal malam konsisten (`21.00–03.00 WIB`), pembayaran `QRIS` bertimer, dan pengingat sebelum sesi. | Fungsionalitas | P-02, P-03 | Must-Have |
| **N-06** | Sistem reservasi multi-sesi (1–6 slot berturut-turut) yang langsung memblokir jam berikutnya secara otomatis agar bebas bentrok. | Fungsionalitas | P-02, P-03 | Must-Have |
| **N-07** | Halaman Riwayat Pemesanan Sesi yang menampilkan kode pesanan, jadwal, biaya `IDR`, dan status konfirmasi/selesai tanpa menyimpan isi obrolan permanen. | Fungsionalitas & Informasi | P-02 | Should-Have |
| **N-08** | Portal operasional satu pintu bagi Tarot Reader untuk memantau jadwal masuk terbayar dan menginisiasi ruang obrolan langsung tanpa membuka kontak pribadi. | Fungsionalitas | P-03 | Must-Have |

---

### 1.4 Discover the Challenge (HMW & AARRR Framework)

#### 1.4.1 Pemetaan How Might We (`Tabel 1.6`)

| ID | Masalah Nyata yang Dihadapi Pengguna | Rumusan Tantangan *How Might We* |
| :--- | :--- | :--- |
| **H-01** | Calon pengguna baru enggan mencoba aplikasi karena langsung diwajibkan mendaftar dan menyerahkan data pribadi. | Bagaimana kita bisa memungkinkan pengguna langsung mengeksplorasi kartu tarot harian dan *Spread 3-Kartu* secara gratis tanpa hambatan registrasi paksa? |
| **H-02** | Pengguna khawatir akunnya tidak aman dan riwayat curhat pribadinya tersimpan selamanya setelah konsultasi berakhir. | Bagaimana kita bisa melindungi akun pengguna dengan hashing kredensial (*SHA-256 + salt*) dan menjamin isi percakapan live chat otomatis terhapus pada **H+3**? |
| **H-03** | Pengguna sering membutuhkan ruang curhat instan di siang hari atau di luar jam praktik malam konsultan (`21.00–03.00 WIB`) tanpa menunggu antrean reservasi. | Bagaimana kita bisa menghadirkan pendamping AI yang responsif, empatik, dan memiliki batasan domain topik yang aman selama 24 jam? |
| **H-04** | Pengguna awam sulit memahami makna simbolik kartu Major Arcana yang terasa abstrak dan ingin menyimpan/membagikan pesan positif secara aman. | Bagaimana kita bisa menyajikan ensiklopedia 22 Major Arcana interaktif yang mudah dicari, difilter elemen, dan bisa dibagikan sebagai kartu refleksi visual tanpa menyentuh privasi curhat? |
| **H-05** | Pemesanan manual lewat DM/WA lambat dalam mengecek harga paket, slot praktik malam reader, serta konfirmasi pembayaran. | Bagaimana kita bisa merancang alur pemesanan satu pintu berisi katalog `IDR`, slot malam konsisten (`21.00–03.00 WIB`), checkout `QRIS` bertimer, dan pengingat otomatis 5/10 menit sebelum sesi? |
| **H-06** | Klien dan reader rentan mengalami jadwal bentrok saat memesan lebih dari satu sesi berturut-turut. | Bagaimana kita bisa merancang pemilihan slot yang secara visual dan komputasional langsung mengunci jam berikutnya dari antrean (*Sequential Auto-Blocking*)? |
| **H-07** | Klien membutuhkan bukti administrasi atas pesanan dan status penyelesaian sesi tanpa menyimpan isi obrolan selamanya. | Bagaimana kita bisa menyajikan halaman Riwayat Pemesanan Sesi yang rapi (kode order, jadwal, total `IDR`, status sesi) sambil tetap menjaga penghapusan obrolan H+3? |
| **H-08** | Tarot Reader kewalahan mengelola antrean klien dan terganggu bila nomor kontak pribadinya tersebar ke publik. | Bagaimana kita bisa menyediakan Portal Reader terpisah yang hanya memunculkan akses live chat bagi klien terjadwal saat reader menginisiasi sesi? |

#### 1.4.2 Penerapan Pirate Funnel / AARRR (`Tabel 1.7`)

| Tahap Funnel | Definisi Tahap | Kaitan HMW | Ide Solusi Konkret |
| :--- | :--- | :--- | :--- |
| **Acquisition** | Menarik minat calon pengguna untuk membuka dan mencoba produk digital. | `H-01, H-04` | **Guest Mode First**: akses instan ke Beranda berisi kartu harian 3D responsif *Gyroscope* & gestur goyang (*shake*), serta ensiklopedia 22 Major Arcana tanpa login wajib. |
| **Activation** | Pengguna merasakan nilai inti produk pada interaksi pertama (*Aha! Moment*). | `H-03, H-04` | Curhat batin 24 jam bersama **AI Madame Arcanova** dengan saran kartu virtual kontekstual serta fitur **Spread 3-Kartu (*Past · Present · Future*)** yang langsung memberikan wawasan refleksi. |
| **Retention** | Pengguna merasa nyaman dan kembali membuka aplikasi secara rutin. | `H-02, H-05, H-07` | Pengingat lokal otomatis 5 atau 10 menit sebelum sesi, persistensi login akun yang rapi, jaminan privasi hapus obrolan **H+3**, dan pencatatan **Riwayat Pemesanan Sesi** yang teratur. |
| **Referral** | Pengguna merasa puas lalu membagikan pengalaman positif ke lingkaran sosialnya. | `H-01, H-04` | Fitur **Bagikan Kartu Refleksi (*Shareable Daily/Spread Insight Card*)** berisi afirmasi visual kartu Major Arcana (umum & estetik, bukan curhat pribadi) beserta ajakan mencoba secara gratis via *Guest Mode*. |
| **Revenue** | Pengguna bersedia membayar layanan konsultasi langsung bersama Tarot Reader profesional. | `H-05, H-06, H-08` | Katalog 4 paket layanan (`Love, Career, General, Full Life` dalam `IDR`), pemilihan slot malam `21.00–03.00 WIB` bebas bentrok (*auto-blocking* 1–6 slot), checkout `QRIS` bertimer, dan sesi Live Chat melalui Portal Reader. |

---

## 4. Rencana Perubahan Kode Aplikasi Flutter (`c:\MyProjects\Mobile\lib\`)

### 4.1 Pembersihan Fitur Gimik & Dead Code
1. **Hapus `MysticHubScreen` & `LbsService`:** Hapus `lib/views/games/mystic_hub_screen.dart`, `lib/services/lbs_service.dart`, `sendDailyFengShuiNotification()` (`notification_service.dart:177-183`), serta dependensi `geolocator` di `pubspec.yaml`.
2. **Hapus `BlockchainService` & Gimmick Blok:** Hapus `lib/services/blockchain_service.dart`, `lib/models/blockchain_block.dart`, tabel `blockchain_ledger`, panggilan `ensureGenesisBlock()` (`main.dart:15`), serta helper palsu `_generateBlockData` (`840000 + hashCode` & hardcoded `"Master Alistair (Official Reader)"`) di `order_history_screen.dart`. Ubah `OrderHistoryScreen` menjadi **Riwayat Pemesanan Sesi** normal berbasis tabel `bookings`.
3. **Hapus `Biometric` Sepenuhnya:** Hapus `lib/views/auth/biometric_scan_screen.dart`, `lib/services/biometric_service.dart`, dependensi `local_auth`, tombol sidik jari di `auth_screen.dart`, ikon sidik jari di `home_screen.dart`, serta switch Biometrik di `profile_screen.dart`.
4. **Hapus Multi-Zona Waktu & Multi-Kurs:** Hapus `currency_service.dart` (ganti utilitas format Rupiah `IDR` sederhana), hapus `priceUsd`/`priceGbp` di `TarotService`, sederhanakan `timezone_service.dart` menjadi konstanta jadwal malam standar **`21:00–03:00 WIB`**, dan hapus pemilih zona waktu di `ServicesScreen`/`ProfileScreen`.
5. **Hapus Sisa Matkul PAM:** Hapus `lib/views/feedback/course_feedback_screen.dart`, `lib/services/online_cloud_service.dart`, `feedback_model.dart`, dan helper database feedback yatim.

### 4.2 Penyempurnaan Struktur & Fitur Inti
1. **Navigasi Bawah 4 Tab (`lib/views/main_navigation.dart`):** `Beranda`, `Layanan`, `AI Chat`, `Profil`.
2. **Penambahan Fitur Inti Tarot di `Beranda` (`home_screen.dart`):**
   - **Spread 3-Kartu (*Past · Present · Future*):** Menarik 3 kartu unik dari dek 22 Major Arcana dengan interpretasi terstruktur.
   - **Bagikan Kartu Refleksi (*Share Insight Card*):** Menyalin/membagikan ringkasan afirmasi visual kartu harian atau hasil spread secara aman (mendukung tahap **Referral** pada `Tabel 1.7`).

### 4.3 Perbaikan Bug Logika Wajib
1. **Sinkronkan Jam Operasional (`21:00–03:00 WIB`):** Perbaiki `reader_chat_screen.dart:45-48` (`hour >= 9 && hour < 18`) dan `profile_screen.dart:495` menjadi `hour >= 21 || hour < 3` (`21:00 - 03:00 WIB`).
2. **Hapus `_unreadReaderCount = 1` Hardcoded (`services_screen.dart:24`):** Baca status chat aktif langsung dari database.
3. **Expiry & Kejujuran Simulasi QRIS (`payment_screen.dart`):** Nonaktifkan tombol konfirmasi bila hitung mundur 15 menit habis (`isExpired`), ganti checkerboard `8×8` + emoji `🔮` menjadi tampilan **Simulasi Pembayaran QRIS (Sandbox)** / QR payload valid yang jujur.
4. **AI Confidante Jujur (`ai_service.dart`):** Tambahkan dukungan opsional `--dart-define=GEMINI_API_KEY` dengan fallback kontekstual offline yang transparan.
5. **Persistensi Login (`main.dart:19` & `auth_service.dart`):** Periksa sesi akun aktif di `SharedPreferences` saat startup sebelum masuk ke *Guest Mode*.

---

## 5. Audit & Draf Final BAB II (*Scope Plane*, Canva Hal. 11–18 → 100% Rubrik PDF DPP)

### 5.1 Temuan Audit BAB II Saat Ini (*Before*)

| Lokasi (Canva `Hal. 11–18`) | Masalah / Inkonsistensi yang Ditemukan | Perbaikan pada Draf Baru (*After*) |
| :--- | :--- | :--- |
| **Hal. 11 (`2.1` paragraf 2)** | Salah hitung / typo: menulis **`"Seluruh 24 fitur (F-01 sampai F-23)"`** padahal tabel memuat `F-01` s.d. `F-24`. | Diperbaiki persis mengikuti daftar bersih hasil refaktor: **21 fitur (`F-01` sampai `F-21`)**. |
| **Hal. 11–14 (`Tabel 2.1`)** | Memuat 6 fitur gimik/terhapus (`F-04` Biometrik, `F-09` Kurs USD/GBP, `F-10` Multi-Timezone, `F-20`/`F-21` Blockchain, `F-22` Love Matcher, `F-23` GPS Malioboro). | Seluruh gimik dihapus; diganti fitur inti yang berakar di BAB I: **Spread 3-Kartu (`F-06`)**, **Bagikan Kartu Refleksi (`F-07`)**, **Penjadwalan Malam `WIB` (`F-10`)**, dan **Riwayat Pemesanan Sesi standar (`F-14`)**. |
| **Hal. 12–13 (`F-10` vs `F-14` vs `F-17`)** | **Kontradiksi fatal di dalam satu tabel:** `F-10` menyebut jadwal **`21.00–03.00 WIB`**, sedangkan `F-14` menyebut fallback AI di luar jam **`09.00–18.00 WIB`**, lalu `F-17` menyebut *"(3 zona waktu)"*. | Diselaraskan 100%: seluruh jadwal konsultasi, status online live chat, dan Portal Reader memakai standar tunggal **`21.00–03.00 WIB`**. |
| **Hal. 11 & 14 (`F-02`, `F-12`, `F-15`, `F-24`)** | • `F-02` & `F-24` masih menyebut dropdown zona waktu (`London GMT`), kurs `USD/GBP`, & saklar sidik jari.<br>• `F-12` belum mengatur status `EXPIRED` saat timer `00:00` & belum jujur sebagai *Simulasi QRIS*.<br>• `F-15` belum menegaskan badge unread dihitung dinamis dari DB. | Seluruh spesifikasi diperbarui agar 100% cocok dengan arsitektur aplikasi final & perbaikan bug wajib. |
| **Hal. 14–15 (`Tabel 2.2` Konten)** | Masih memuat baris **`Kriptografi Blockchain`** dan **`Data Spasial & Peta` (Malioboro)** serta tarif **`USD, GBP`**. | Kedua baris gimik dihapus; tarif menjadi **`IDR` tunggal**; ditambah konten untuk *Spread 3-Kartu*, *Share Insight*, dan *Riwayat Pesanan* (total **6 kategori konten**). |
| **Hal. 15–16 (`Tabel 2.3` Non-Fungsional)** | • *Availability* masih menyebut **`reverse geocoding LBS`**.<br>• *Capacity* masih menyebut **`100 blok The Destiny Chain`**.<br>• *Usability* masih menyebut **`NavigationBar dengan 5 tab`**. | Seluruh sisa gimik dihapus; *Usability* diperbarui menjadi **`Material 3 NavigationBar dengan 4 tab`** (`Beranda, Layanan, AI Chat, Profil`). |
| **Hal. 16–18 (`2.4 Feature Mapping` & `2.5 Ringkasan`)** | Subbab ekstra di luar **PDF Format Final Project DPP Hal. 3** (mengulang kolom `Tipe Pengguna` yang sudah ada di `Tabel 2.1`). | **Dihapus** agar struktur BAB II 100% tepat 3 subbab rubrik PDF (`2.1`, `2.2`, `2.3`). |

---

### 5.2 Peta Penomoran Ulang ID Layar (`S-01` s.d. `S-12`) untuk Sinkronisasi BAB II → III → IV

Karena layar `S-07` lama (*Hub Mistis*) dan `S-12` lama (*Pemindai Sidik Jari*) dihapus, ID layar dirapikan berurutan menjadi **12 layar aktif tanpa nomor kosong**:

| ID Baru | Nama Antarmuka | ID Lama | Perubahan Utama |
| :---: | :--- | :---: | :--- |
| **`S-01`** | Shell Navigasi Utama (4 Tab) | `S-01` | Diringkas dari 5 tab menjadi **4 tab** (`Beranda`, `Layanan`, `AI Chat`, `Profil`). |
| **`S-02`** | Beranda & Eksplorasi Tarot | `S-02` | Hapus ikon sidik jari; tambah **Spread 3-Kartu** & **Bagikan Kartu Refleksi**. |
| **`S-03`** | Katalog Layanan & Modal Pemesanan Multi-Slot | `S-03` | Hapus badge zona waktu/kurs asing; penuh `IDR` & jadwal malam `21.00–03.00 WIB`; FAB unread dinamis. |
| **`S-04`** | Simulasi Checkout Pembayaran `QRIS` | `S-04` | Label jujur *Simulasi QRIS (Sandbox)* & status `EXPIRED` saat timer 15 menit habis. |
| **`S-05`** | Konfirmasi Pembayaran & Pengingat Sesi | `S-05` | Hapus konversi lintas zona waktu; fokus status `CONFIRMED`, jadwal `WIB`, & jadwal pengingat lokal. |
| **`S-06`** | Riwayat Pemesanan Sesi | `S-06` | Hapus visual rantai blockchain & blok palsu `840000+`; tampilkan data riwayat `bookings` standar. |
| **`S-07`** | Asisten AI Madame Arcanova | `S-08` | Tetap ruang curhat AI 24 jam + guardrails topik + penarikan kartu virtual. |
| **`S-08`** | Profil & Pengaturan Akun | `S-09` | Hapus saklar biometrik, dropdown zona waktu, & kurs asing; perbaiki teks jam jadi `21.00–03.00 WIB`. |
| **`S-09`** | Halaman Masuk (Login) | `S-10` | Hapus tombol *"Masuk dengan Sidik Jari"*; fokus login standar aman (`SHA-256 + salt`). |
| **`S-10`** | Halaman Registrasi & Pemilih Avatar | `S-11` | Hapus dropdown zona waktu domisili. |
| **`S-11`** | Ruang Obrolan Live Chat | `S-13` | Perbaiki jam online/fallback dari `09.00–18.00` ke **`21.00–03.00 WIB`** + hapus otomatis H+3. |
| **`S-12`** | Portal Tarot Reader | `S-14` | Hapus tampilan 3 zona waktu pada kartu antrean; seragam **`21.00–03.00 WIB`**. |

*(Dihapus: `S-07` lama Hub Mistis & `S-12` lama Pemindai Sidik Jari.)*

---

### 5.3 Draf Final BAB II (*Scope Plane* — Siap Audit Penuh)

> Mengacu pada **PDF Format Laporan Final Project DPP (Hal. 3)**, BAB II terdiri tepat atas 3 subbab: **`2.1 Functional Specifications`**, **`2.2 Content Requirements`**, dan **`2.3 Non-Functional Requirements`**.

#### 2.1 Functional Specifications (Kebutuhan Fungsional)
Spesifikasi fungsional dirumuskan dalam format *to-be* yang spesifik dan terukur (*Tanda*, *Lokasi*, dan *Tujuan*). Seluruh **21 fitur (`F-01` sampai `F-21`)** diprioritaskan menggunakan metode **MoSCoW** (*Must-have*, *Should-have*, *Could-have*) serta dipetakan langsung ke tipe pengguna, kebutuhan pada BAB I (`N-01` s.d. `N-08`), dan kode antarmuka (`S-01` s.d. `S-12`) pada **Tabel 2.1**.

**Tabel 2.1 Matriks Spesifikasi Kebutuhan Fungsional (*To-Be UX Requirements*)**

| ID | Nama Fitur | Spesifikasi Fungsional *To-Be* (Tanda, Lokasi, Tujuan) | Tipe Pengguna | Prioritas | Kebutuhan | Screen |
| :--- | :--- | :--- | :--- | :---: | :---: | :---: |
| **F-01** | *Guest Mode* & Persistensi Sesi | Sesi tamu aktif otomatis bagi pengguna baru yang belum login dengan tanda sapaan `"Hai Querent"` dan label `"Mode Tamu"` di Beranda serta `"Tamu Arcanova"` di Profil; pengguna terdaftar tetap mempertahankan sesi aktifnya via `SharedPreferences` saat aplikasi dibuka ulang. **Lokasi:** Beranda, Profil, dan inisialisasi aplikasi. **Tujuan:** Memberikan eksplorasi instan tanpa registrasi paksa sekaligus kenyamanan sesi bagi akun terdaftar. | Tamu, Klien | Must | N-01 | S-01, S-02, S-08 |
| **F-02** | Registrasi Akun & Pemilih Avatar | Formulir pendaftaran memuat pemilih avatar (`"Wanita / Cewek"` dan `"Pria / Cowok"`), kolom username, email, validasi kata sandi minimal 6 karakter, serta pemilih tanggal lahir. **Lokasi:** Layar Registrasi. **Tujuan:** Membantu pengguna baru membuat akun personal secara ringkas tanpa isian yang tidak relevan. | Tamu | Must | N-01, N-02 | S-10 |
| **F-03** | Autentikasi Kredensial & *Auto-Role Routing* | Formulir login tunggal dengan tombol CTA ungu solid `"Masuk Akun"`; kata sandi di-hash menggunakan `SHA-256 + salt`. **Lokasi:** Layar Login. **Tujuan:** Melindungi kredensial akun dan mengarahkan peran `Klien` ke Beranda utama atau `Tarot Reader` resmi (`Master Alistair`) ke Portal Reader secara otomatis. | Tamu, Klien, Reader | Must | N-02, N-08 | S-09 |
| **F-04** | Dek Kartu Harian 3D (*Gyroscope Parallax*) | Kartu tarot harian di tengah Beranda bergerak miring mengikuti *pitch* dan *roll* ponsel (nilai *gyroscope* di-clamp `-1,0` s.d. `1,0`, skala rotasi `0,25 rad`), dilengkapi dukungan geser sentuh dan tombol aktif/nonaktif sensor. **Lokasi:** Beranda. **Tujuan:** Menghadirkan pengalaman eksplorasi kartu tarot yang imersif dan taktil. | Tamu, Klien | Should | N-01, N-04 | S-02 |
| **F-05** | Penarikan Kartu Harian & Interpretasi | Tombol `"Kocok Kartu Baru"` dan gestur goyang ponsel (*Shake* akselerometer) memicu animasi acak dan menampilkan satu kartu Major Arcana beserta afirmasi positif dan saran refleksi batin. **Lokasi:** Beranda. **Tujuan:** Memberikan panduan refleksi harian secara instan. | Tamu, Klien | Must | N-01, N-04 | S-02 |
| **F-06** | *Spread* 3-Kartu Refleksi (*Past · Present · Future*) | Tombol dan kartu interaktif `"Tarik Spread 3-Kartu"` memilih 3 kartu Major Arcana unik tanpa duplikasi untuk memetakan refleksi *Masa Lalu*, *Saat Ini*, dan *Arah Ke Depan*. **Lokasi:** Seksi eksplorasi di Beranda. **Tujuan:** Memberikan kedalaman refleksi mandiri yang tetap 100% berakar pada praktik tarot asli. | Tamu, Klien | Should | N-01, N-04 | S-02 |
| **F-07** | Bagikan Kartu Refleksi (*Shareable Insight Card*) | Tombol `"Bagikan Refleksi"` pada detail kartu harian dan hasil *Spread 3-Kartu* menyusun ringkasan afirmasi visual/teks kartu Major Arcana (bersifat umum, tanpa memuat data pribadi atau curhat) untuk dibagikan ke pesan/media sosial. **Lokasi:** Kartu Harian & *Spread 3-Kartu* di Beranda. **Tujuan:** Mendukung berbagi pengalaman positif secara organik (*Referral*) tanpa mengorbankan privasi. | Tamu, Klien | Could | N-04 | S-02 |
| **F-08** | Ensiklopedia 22 Major Arcana & Filter Elemen | Bilah pencarian teks *real-time*, 5 chip filter (`Semua`, `Fire`, `Water`, `Air`, `Earth`), dan modal detail kartu (Afirmasi, Makna Tegak/Terbalik, Tips Asmara, Tips Karier). **Lokasi:** Panel Ensiklopedia 22 Arkana di Beranda. **Tujuan:** Memudahkan pemula mempelajari makna simbolik seluruh kartu Major Arcana. | Tamu, Klien | Could | N-04 | S-02 |
| **F-09** | Katalog Paket Layanan Konsultasi (`IDR`) | Empat kartu layanan transparan (*Love Reading* Rp175.000/30m, *Career & Finance Reading* Rp150.000/30m, *General Reading* Rp150.000/30m, *Full Life Reading* Rp300.000/60m) lengkap dengan badge durasi dan deskripsi cakupan. **Lokasi:** Layar Layanan. **Tujuan:** Menyajikan pilihan paket dan tarif Rupiah (`IDR`) secara terbuka tanpa perlu chat admin manual. | Tamu (lihat), Klien (pesan) | Must | N-05 | S-03 |
| **F-10** | Penjadwalan Slot Malam Terstruktur (`21.00–03.00 WIB`) | Modal pemesanan memuat pemilih tanggal, jumlah sesi (1–6), dan 13 slot waktu malam standar (`21.00–03.00 WIB`, interval 30 menit) dengan kalkulasi total biaya `IDR` otomatis. **Lokasi:** Modal pemesanan pada layar Layanan. **Tujuan:** Memberikan alur reservasi mandiri yang cepat dan konsisten dengan jam praktik reader. | Klien | Must | N-05 | S-03 |
| **F-11** | *Sequential Auto-Blocking* Multi-Sesi | Saat klien memilih 1–6 sesi berturut-turut, urutan slot terpilih ditandai `"Sesi 1/N"`, slot yang telah dipesan klien lain ditandai merah `"Penuh"` bercoret, dan jam mulai yang akan menabrak slot terisi dinonaktifkan dengan label oranye `"Bentrok"`. **Lokasi:** Modal pemesanan pada layar Layanan. **Tujuan:** Mencegah jadwal ganda (*zero double-booking*) secara visual dan logis. | Klien | Must | N-06 | S-03 |
| **F-12** | Simulasi Checkout `QRIS` dengan Timer & Status Kedaluwarsa | Kontainer berlabel jelas **Simulasi QRIS (Sandbox)** lengkap dengan kode transaksi unik, total bayar `IDR`, hitung mundur 15 menit berwarna oranye, dan tombol `"Konfirmasi Simulasi Pembayaran"`; bila timer mencapai `00:00`, status berubah menjadi `EXPIRED` dan tombol konfirmasi dinonaktifkan dengan opsi buat ulang pesanan. **Lokasi:** Layar Checkout Pembayaran. **Tujuan:** Memandu simulasi pembayaran secara jelas, terukur, dan bebas status palsu. | Klien | Must | N-05 | S-04 |
| **F-13** | Pengingat Notifikasi Lokal Terjadwal | Pilihan pengingat `5 Menit Sebelum` atau `10 Menit Sebelum` sesi pada modal pemesanan (`S-03`) yang otomatis menjadwalkan notifikasi lokal sistem saat pesanan terkonfirmasi (`S-05`). **Lokasi:** Modal Pemesanan & Layar Konfirmasi Sesi. **Tujuan:** Membantu klien hadir tepat waktu sesuai jadwal malam yang dipesan. | Klien | Should | N-05 | S-03, S-05 |
| **F-14** | Riwayat & Status Pemesanan Sesi | Daftar kartu pesanan pada layar `"RIWAYAT SESI KAMU"` yang langsung membaca tabel `bookings`: menampilkan kode pesanan unik, nama paket, tanggal & jam `WIB`, total `IDR`, badge status (`Terkonfirmasi` / `Selesai`), serta tombol `"Buka Ruang Obrolan Konsultasi"`. **Lokasi:** Layar Riwayat Sesi (diakses dari Profil & Konfirmasi). **Tujuan:** Memberikan catatan administrasi transaksi yang rapi dan transparan tanpa menyimpan isi percakapan secara permanen. | Klien | Should | N-07 | S-06 |
| **F-15** | Ruang Obrolan *Live Chat* Dua Arah | Antarmuka percakapan klien–reader (bubble pengirim ungu `#5E2B97` di kanan, penerima abu gelap di kiri) dengan penyegaran pesan berkala via PostgreSQL, indikator online selaras jam praktik **`21.00–03.00 WIB`**, serta respon otomatis penenang di luar jam operasional. **Lokasi:** Ruang Live Chat. **Tujuan:** Menghadirkan saluran konsultasi privat yang aman tanpa pertukaran nomor pribadi. | Klien, Reader | Must | N-02, N-08 | S-11 |
| **F-16** | Pemicu Tombol Obrolan oleh Reader (*FAB Trigger*) | `FloatingActionButton.extended` kapsul bertuliskan `"Chat Tarot Reader"` dengan badge jumlah pesan belum dibaca yang dihitung dinamis dari basis data; hanya tampil bagi klien setelah Tarot Reader membuka sesi obrolan. **Lokasi:** Layar Layanan (Klien) & inisiasi dari Portal Reader. **Tujuan:** Menertibkan waktu mulai sesi agar klien hanya masuk obrolan saat reader siap. | Klien, Reader | Should | N-08 | S-03, S-12 |
| **F-17** | Penghapusan Otomatis Percakapan (*H+3 Purge*) | Rutinitas pembersihan basis data secara otomatis menghapus seluruh pesan teks *live chat* konsultasi yang berusia lebih dari 3 hari dari tanggal sesi. **Lokasi:** Layanan latar belakang basis data ruang obrolan. **Tujuan:** Menjamin kerahasiaan curhatan pribadi klien tidak tersimpan selamanya. | Klien, Reader | Must | N-02 | S-11 |
| **F-18** | Portal Khusus Tarot Reader | Dasbor operasional 3 tab (*Chat Aktif*, *Jadwal Konsultasi* `21.00–03.00 WIB`, *Profil Reader*) memuat kartu pesanan berstatus lunas, tombol `"Buka Roomchat Sesi Ini"`, dan saklar `"Status Siap Konsultasi"`. **Lokasi:** Layar Portal Reader. **Tujuan:** Memisahkan ruang kerja operasional reader dari katalog pemesanan klien. | Reader | Must | N-08 | S-12 |
| **F-19** | Asisten AI *Madame Arcanova* 24 Jam | Ruang chat AI dengan bubble ungu lembut, 4 chip pemicu cepat (*"Curhat soal cinta"*, *"Gimana arah karirku?"*, *"Aku lagi overthinking nih"*, *"Tarik satu kartu acak"*), tombol tarik kartu virtual, dan respons empatik (mendukung API Gemini opsional via `--dart-define` dengan fallback NLP kontekstual lokal). **Lokasi:** Layar AI Chat. **Tujuan:** Menyediakan ruang curhat instan 24 jam di luar jam praktik malam reader. | Tamu, Klien | Should | N-03 | S-07 |
| **F-20** | Penyaring Batasan Topik AI (*Topical Guardrails*) | Modul penyaring kata kunci yang mendeteksi pertanyaan di luar ruang lingkup konsultasi refleksi (mis. pemrograman, matematika, politik/pemilu, skor olahraga, resep masakan) dan mengarahkan kembali pengguna dengan kalimat sopan. **Lokasi:** Layanan pemrosesan pesan AI Chat. **Tujuan:** Menjaga fokus dan keamanan produk sebagai ruang pendampingan refleksi batin. | Tamu, Klien | Should | N-03 | S-07 |
| **F-21** | Pengaturan Profil & Pengelolaan Akun | Kartu profil (avatar, nama, zodiak dari tanggal lahir), menu `"Riwayat Pemesanan Layanan"` dan `"Chat Tarot Reader (21.00–03.00 WIB)"`, dialog `"Edit Profil Kamu"` (nama, email, tanggal lahir), tombol `"Keluar Sesi (Logout)"`, serta tombol konfirmasi `"Hapus Akun Permanen"`. **Lokasi:** Layar Profil. **Tujuan:** Memberikan kendali penuh kepada pengguna atas data akun dan privasinya. | Tamu (terbatas), Klien, Reader | Must | N-02 | S-08 |

---

#### 2.2 Content Requirements (Kebutuhan Konten)
Kebutuhan konten menetapkan seluruh aset informasi yang wajib tersedia agar ke-21 fitur pada **Tabel 2.1** berjalan konsisten. Matriks kebutuhan konten disajikan pada **Tabel 2.2**.

**Tabel 2.2 Matriks Spesifikasi Kebutuhan Konten (*Content Requirements*)**

| Kategori Konten | Elemen Spesifik | Format & Tipe Data | Sumber / Pemilik | Fitur & Screen | Peran dalam Antarmuka |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **Arketipe Major Arcana** | 22 aset ilustrasi kartu tarot (*The Fool* hingga *The World*). | Gambar JPEG (`.jpeg`/`.jpg`). | Tim desain internal. | F-04, F-05, F-06, F-08 (`S-02`) | Objek visual utama pada dek 3D, *Spread 3-Kartu*, dan ensiklopedia. |
| **Interpretasi & Templat Refleksi** | Makna tegak (*upright*), makna terbalik (*reversed*), afirmasi, saran asmara/karier, label posisi *Spread 3-Kartu* (*Past · Present · Future*), dan teks kartu berbagi. | Teks terstruktur (*string*). | Dataset statis tarot internal. | F-05, F-06, F-07, F-08 (`S-02`) | Menyampaikan wawasan refleksi emosional dan konten aman untuk dibagikan. |
| **Katalog Paket Konsultasi** | Judul paket (*Love*, *Career & Finance*, *General*, *Full Life*), durasi (30/60 menit), cakupan bacaan, dan tarif tunggal Rupiah (`IDR`). | Teks & numerik (`TarotService`). | Operasional ARCANOVA. | F-09 (`S-03`) | Menyajikan rincian produk dan harga secara transparan. |
| **Jadwal & Ketersediaan Sesi** | 13 slot waktu malam standar (`21.00–03.00 WIB`), tanggal sesi, dan enum status (`Tersedia`, `Sesi 1/N`, `Bentrok`, `Penuh`). | Teks, waktu, & status (SQLite/PostgreSQL). | Sistem penjadwalan otomatis. | F-10, F-11, F-18 (`S-03`, `S-12`) | Menampilkan ketersediaan antrean secara visual untuk klien dan reader. |
| **Data Pembayaran & Riwayat Pesanan** | Visual **Simulasi QRIS (Sandbox)**, kode pesanan unik (`ARC-...`), nominal `IDR`, hitung mundur 15 menit (`Aktif`/`EXPIRED`), serta status (`PENDING_PAYMENT`, `CONFIRMED`, `COMPLETED`). | Widget/payload QR, teks, & variabel waktu *real-time*. | Modul pemesanan & pembayaran. | F-12, F-13, F-14 (`S-04`, `S-05`, `S-06`) | Memandu checkout, memicu pengingat, dan menyajikan riwayat pesanan standar klien. |
| **Pesan Percakapan** | Teks obrolan, *timestamp* kirim, indikator pengirim (`klien` / `reader` / `ai_bot`), dan batas masa retensi **H+3**. | Objek pesan (tabel *live chat* & memori AI). | Pengguna, reader mitra, & mesin AI. | F-15, F-17, F-19, F-20 (`S-07`, `S-11`) | Menghidupkan konsultasi privat dua arah dan curhat reflektif AI 24 jam. |

---

#### 2.3 Non-Functional Requirements (Kebutuhan Non-Fungsional)
Kebutuhan non-fungsional merumuskan standar kualitas teknis yang harus dipenuhi aplikasi dalam menjalankan fungsinya, disajikan pada **Tabel 2.3**.

**Tabel 2.3 Matriks Kebutuhan Non-Fungsional Terukur**

| Aspek | Spesifikasi Kebutuhan Terukur | Strategi Pemenuhan |
| :--- | :--- | :--- |
| **Kecepatan (*Performance*)** | 1. Layar Beranda dan Dek 3D ter-render dalam `< 1,5` detik sejak aplikasi dibuka.<br>2. Konfirmasi simulasi pembayaran ke layar Konfirmasi Sesi (`S-05`) selesai dalam `< 2,0` detik.<br>3. Latensi respons kemiringan kartu terhadap sensor *Gyroscope* `< 50` ms. | Rendering akselerasi perangkat keras Flutter, kueri SQLite terindeks lokal, dan *stream listener* sensor tanpa pemrosesan jaringan berulang. |
| **Ketersediaan (*Availability*)** | Fitur kartu harian, *Spread 3-Kartu*, ensiklopedia 22 Major Arcana, riwayat pesanan lokal, dan AI Companion (mesin NLP lokal Dart) dapat diakses tanpa koneksi internet; integrasi opsional Gemini API dan sinkronisasi *live chat* PostgreSQL aktif saat perangkat terhubung internet. | Penyimpanan lokal SQLite dan dataset statis kartu tarot, mesin NLP lokal Dart sebagai *fallback*, serta koneksi jaringan kondisional untuk PostgreSQL/Gemini API. |
| **Kapasitas (*Capacity*)** | Basis data lokal SQLite mampu menampung minimal `1.000` riwayat transaksi pemesanan sesi tanpa penurunan kecepatan muat daftar riwayat. | Kueri terindeks berdasarkan `user_id` dan tanggal sesi, serta pembersihan otomatis pesan *live chat* usang pada H+3. |
| **Keandalan (*Reliability*)** | 1. Nol autentikasi palsu (*zero false positive*) pada proses masuk akun.<br>2. Toleransi nol terhadap pemesanan slot ganda (*zero double-booking*).<br>3. Pesanan yang melewati batas timer 15 menit tidak dapat dikonfirmasi secara keliru. | Validasi hash kredensial ketat (`SHA-256 + salt`), pemeriksaan ketersediaan slot atomik sebelum simpan booking, dan penguncian tombol konfirmasi pada state `EXPIRED`. |
| **Kegunaan (*Usability*)** | 1. Pengguna baru dapat menarik kartu harian dalam `< 30` detik tanpa instruksi.<br>2. Navigasi utama mudah dijangkau satu ibu jari (*thumb zone*). | Standar Material 3 `NavigationBar` dengan **4 tab berlabel jelas** (`Beranda`, `Layanan`, `AI Chat`, `Profil`) serta umpan balik visual instan. |
| **Keamanan (*Security*)** | 1. Kata sandi tidak pernah disimpan dalam teks biasa (*plaintext*).<br>2. Riwayat percakapan konsultasi intim dihapus otomatis pada **H+3**.<br>3. Hak akses Portal Reader terisolasi ketat dari pengguna umum. | Hashing `SHA-256 + salt`, rutinitas *auto-purge* H+3 pada basis data percakapan, serta verifikasi atribut peran (`isReader`) saat routing login. |

---

## 6. Audit & Draf Final BAB III (*Structure Plane*, Canva Hal. 19–35 → 100% Rubrik PDF DPP)

### 6.1 Temuan Audit BAB III Saat Ini (*Before*)

| Lokasi (Canva `Hal. 19–35`) | Masalah / Inkonsistensi yang Ditemukan | Perbaikan pada Draf Baru (*After*) |
| :--- | :--- | :--- |
| **Hal. 19 (`Pengantar BAB III`)** | Paragraf pengantar menyebut 3 aspek: *Interaction Design*, ***Model Konseptual***, dan *Information Architecture* (tidak menyebut *User Flows* dan tidak sesuai rubrik PDF). | Diperbarui persis sesuai **PDF DPP Hal. 3**: **Desain Interaksi (`3.1`)**, **Arsitektur Informasi (`3.2`)**, dan **Alur Pengguna (`3.3`)**. |
| **Hal. 19–21 (`3.1` & `Tabel 3.1`)** | • Prinsip #3 & `Tabel 3.1` baris 6–7 masih memuat **konversi zona waktu (`WIB, WITA, London GMT`)** dan **promo Diskon 20% Walk-in Malioboro Sanctuary (GPS <= 1,5 km)**.<br>• Baris 5 (`QRIS`) belum memuat penanganan timer habis (`EXPIRED`). | Hapus skenario GPS Malioboro & lintas zona waktu; ganti dengan skenario **Spread 3-Kartu & Bagikan Refleksi (`F-06`, `F-07`)** serta penanganan status **`EXPIRED`** pada *Simulasi QRIS (Sandbox)* (`F-12`). |
| **Hal. 21–23 (`3.2 Model Konseptual`)** | Subbab ekstra di luar PDF DPP (termasuk `Gambar 3.1`), dipenuhi entitas gimik (`BlockchainLedger`, `CurrencyUsed IDR/USD/GBP`, biometrik `F-04`, Hub Mistis `F-22/23`). | **Dihapus total** agar 100% patuh rubrik PDF dan tidak menduplikasi BAB I–II. |
| **Hal. 23–25 (`3.3` → `3.2 Arsitektur Informasi`)** | • Menyebut **`5 Tab Menu Utama`** & **`14 layar (S-01 sampai S-14)`**.<br>• Masih memuat Modul **Hub Mistis (`S-07`)**, **Layar Sidik Jari (`S-12`)**, **kurs/zona waktu**, dan **kontradiksi jam `09.00–18.00 WIB`** pada uraian Portal Reader (`block [187]`). | Dirampingkan menjadi **4 Tab Menu Utama** dan **12 layar aktif (`S-01` s.d. `S-12`)**, jam praktik seragam **`21.00–03.00 WIB`**, dan **Gambar 3.1 (*Sitemap IA*)** dijadwalkan untuk dirender ulang. |
| **Hal. 26–33 (`3.4` → `3.3 User Flows`)** | • **`UF-01`** masih menyebut autentikasi biometrik.<br>• **`UF-02`** belum mencakup *Spread 3-Kartu* & *Bagikan Refleksi*.<br>• **`UF-03`** masih menyebut konversi mata uang & belum ada cabang `EXPIRED`.<br>• **`UF-06 – Hub Mistis`** adalah fitur gimik yang dihapus.<br>• **`UF-07`** masih menyebut pengaturan biometrik. | Diringkas menjadi **7 alur bersih (`UF-01` s.d. `UF-07`)** dengan penomoran gambar berurutan (**`Gambar 3.2` s.d. `Gambar 3.8`**). Seluruh diagram *User Flow* yang terdampak dijadwalkan untuk digambar ulang pada Fase 3. |
| **Hal. 34–35 (`3.5 Ringkasan` & halaman kosong)** | `3.5 Ringkasan Structure Plane` tidak diminta di PDF DPP, dan `Hal. 35` pada Canva kosong tanpa konten. | Keduanya **dihapus** sehingga BAB III lebih padat dan bebas halaman kosong. |

---

### 6.2 Draf Final BAB III (*Structure Plane* — Siap Audit Penuh)

> Mengacu pada **PDF Format Laporan Final Project DPP (Hal. 3)**, BAB III terdiri tepat atas 3 subbab: **`3.1 Interaction Design`**, **`3.2 Information Architecture`**, dan **`3.3 User Flows`**.

#### 3.1 Interaction Design (Desain Interaksi)
Desain interaksi pada ARCANOVA mengatur komunikasi dua arah yang responsif, tenang, dan terukur antara pengguna dan sistem. Penerapannya mengacu pada empat fungsi fundamental desain interaksi (Garrett, 2011):
1. **Membantu pengguna mencapai tujuan (*Help Users Achieve Goals*):** Alur kerja utama—seperti menarik kartu harian (*shake*/sentuh), menarik *Spread 3-Kartu*, memesan paket konsultasi malam bebas bentrok, dan menyelesaikan simulasi pembayaran `QRIS`—disusun langsung tanpa hambatan registrasi awal.
2. **Mengomunikasikan interaktivitas (*Communicate Interactivity*):** Elemen interaktif ditandai isyarat visual dan sensorik yang jelas, seperti kemiringan paralaks 3D (*Gyroscope tilt*) pada dek kartu Beranda serta indikator muat (*loading*) dan penguncian tombol kirim sementara ketika AI Madame Arcanova merangkai balasan.
3. **Memberi tahu perubahan status sistem (*Inform System Status Changes*):** Setiap transisi status ditampilkan transparan, meliputi perubahan status pesanan menjadi `BERHASIL (Confirmed)` di `S-05`, perubahan status **`EXPIRED`** apabila timer 15 menit simulasi `QRIS` habis di `S-04`, indikator *Online/Offline* ruang *Live Chat* selaras jam praktik **`21.00–03.00 WIB`** di `S-11`, serta notifikasi konfirmasi saat afirmasi kartu berhasil disalin/dibagikan (`F-07`).
4. **Mencegah kesalahan pengguna (*Prevent User Errors*):** Validasi formulir proaktif (*inline validation* email & kata sandi minimal 6 karakter pada `S-10`), penonaktifan otomatis slot `Penuh`/`Bentrok` (`F-11`), penguncian tombol bayar ketika tagihan kedaluwarsa (`F-12`), serta dialog konfirmasi ganda sebelum keluar akun atau menghapus akun permanen (`S-08`).

Rincian penerapan keempat fungsi tersebut disajikan pada **Tabel 3.1**.

**Tabel 3.1 Matriks Desain Interaksi ARCANOVA**

| Fungsi Desain Interaksi | Skenario dan Aksi Pengguna | Respons Sistem | Umpan Balik Sistem | Penanganan dan Pencegahan Kesalahan |
| :--- | :--- | :--- | :--- | :--- |
| **Membantu pengguna mencapai tujuan** | Pengguna menarik kartu harian pada halaman Beranda (`S-02`) dengan tombol kocok atau goyang ponsel (*Shake*). | Sistem mengacak satu kartu dari dataset 22 Major Arcana beserta afirmasi dan saran batinnya. | Kartu berputar 3D dengan kilau violet-perak lalu menampilkan ilustrasi, makna, dan afirmasi. | Menggunakan dataset lokal statis sehingga tetap berjalan lancar tanpa koneksi internet. |
| **Membantu pengguna mencapai tujuan** | Pengguna menarik **Spread 3-Kartu** (*Past · Present · Future*) pada Beranda (`S-02`). | Sistem memilih 3 kartu Major Arcana berbeda tanpa duplikasi dan memetakan interpretasinya per posisi. | Tiga kartu terbuka berurutan dengan label posisi (*Masa Lalu*, *Saat Ini*, *Arah Ke Depan*) dan tombol `"Bagikan Refleksi"`. | Validasi *unique draw* mencegah kartu yang sama muncul ganda dalam satu kali *spread*. |
| **Membantu pengguna mencapai tujuan** | Pengguna memilih paket layanan (`IDR`), jumlah sesi (1–6), tanggal, jam malam (`21.00–03.00 WIB`), dan pengingat (5/10 menit) di `S-03`. | Mesin penjadwalan memeriksa ketersediaan antrean dan mengunci slot terpilih secara sekuensial (`F-10`, `F-11`). | Kartu slot terpilih berubah ungu berborder toska dengan label `"Sesi 1/N"` dan ringkasan rentang jam `WIB` + total `IDR`. | Slot terisi berlabel merah `"Penuh"` bercoret; jam mulai yang bertabrakan otomatis berlabel oranye `"Bentrok"` dan nonaktif. |
| **Mengomunikasikan interaktivitas** | Pengguna memiringkan ponsel atau menggeser kartu harian di Beranda (`S-02`). | Sensor *Gyroscope* membaca sudut *pitch* dan *roll* secara *real-time* (bila toggle sensor aktif). | Kartu bergerak miring dinamis (*3D parallax tilt*) mengikuti arah gerak perangkat atau sentuhan jari. | Sudut di-clamp `-1,0` s.d. `1,0` (skala `0,25 rad`) agar kartu tidak terbalik ekstrem atau keluar layar. |
| **Mengomunikasikan interaktivitas** | Pengguna mengirim pesan curhat pada **AI Madame Arcanova** (`S-07`). | Sistem memeriksa teks terhadap *guardrails* topik (`F-20`), lalu memanggil API Gemini (jika dikonfigurasi) atau mesin NLP lokal Dart (`F-19`). | Bubble pesan tampil di kanan disertai indikator mengetik hingga balasan AI (dan rekomendasi kartu opsional) muncul. | Pesan kosong/spasi diabaikan; topik di luar domain konsultasi diarahkan kembali secara santun. |
| **Memberi tahu perubahan status sistem** | Pengguna menyelesaikan simulasi pembayaran `QRIS` 15 menit pada `S-04`. | Sistem memvalidasi bahwa timer belum kedaluwarsa, lalu menyimpan pesanan berstatus `CONFIRMED` ke SQLite/PostgreSQL. | Muncul *SnackBar* hijau lalu layar berpindah ke Konfirmasi Sesi (`S-05`) dengan badge `"BERHASIL (Confirmed)"` dan penjadwalan pengingat lokal. | Bila timer mencapai `00:00`, status berubah menjadi **`EXPIRED`**, tombol konfirmasi dinonaktifkan, dan muncul tombol buat tagihan ulang. |
| **Memberi tahu perubahan status sistem** | Pengguna menekan `"Bagikan Refleksi"` pada kartu harian atau hasil *Spread 3-Kartu* (`S-02`). | Sistem menyusun teks/kartu afirmasi umum kartu Major Arcana (tanpa menyertakan data akun atau isi curhat). | Muncul lembar berbagi sistem (*share sheet*) atau *SnackBar* konfirmasi `"Refleksi kartu siap dibagikan"`. | Konten berbagi dibatasi pada teks afirmasi publik kartu sehingga privasi pengguna tetap terjaga. |
| **Mencegah kesalahan pengguna** | Pengguna mengisi form registrasi (`S-10`) dengan email tanpa `@` atau kata sandi `< 6` karakter. | Form memvalidasi seluruh kolom melalui `GlobalKey<FormState>` sebelum menyimpan akun baru. | Kolom tidak valid menampilkan garis tepi merah dan pesan perbaikan spesifik di bawah field. | Penyimpanan akun ditahan hingga seluruh validasi lolos; tombol daftar dinonaktifkan sementara saat memproses. |
| **Mencegah kesalahan pengguna** | Pengguna menekan `"Keluar Sesi (Logout)"` atau `"Hapus Akun Permanen"` di Profil (`S-08`). | Sistem menahan aksi destruktif dan memunculkan modal konfirmasi eksplisit. | Latar layar meredup dengan opsi `"Batal"` dan tombol aksi tegas sebelum eksekusi. | Mencegah penghapusan akun atau keluar sesi akibat sentuhan tidak disengaja. |

---

#### 3.2 Information Architecture (Arsitektur Informasi)
Arsitektur informasi ARCANOVA disusun menggunakan empat prinsip: **(1) Pengelompokan fungsional** (*eksplorasi tarot mandiri, reservasi layanan profesional, pendampingan AI reflektif, pengelolaan akun & riwayat*), **(2) Hierarki bertingkat 4 level**, **(3) Konsistensi navigasi** dengan *Bottom Navigation Bar* **4 tab** yang persisten (`S-01`), dan **(4) Pemisahan peran** (*Pengguna Tamu*, *Klien Terdaftar*, *Tarot Reader*).

##### Struktur Hierarki 4 Level & Pengelompokan 12 Layar (`S-01` s.d. `S-12`)
- **Level 1 – Poros Aplikasi:** ARCANOVA Mobile.
- **Level 2 – Konteks Peran:** *Mode Tamu*, *Klien Terdaftar*, dan *Tarot Reader Mitra*.
- **Level 3 & 4 – Modul Utama & Sub-Fungsi (12 Layar Aktif):**
  1. **Shell Navigasi Utama (`S-01`):** Cangkang navigasi bawah **4 tab** (`Beranda`, `Layanan`, `AI Chat`, `Profil`).
  2. **Tab 1 — Beranda & Eksplorasi Tarot (`S-02`):** Dek Kartu 3D *Gyroscope* (`F-04`), Penarikan Kartu Harian (`F-05`), **Spread 3-Kartu *Past · Present · Future*** (`F-06`), **Bagikan Kartu Refleksi** (`F-07`), serta Ensiklopedia 22 Major Arcana dengan pencarian & 5 chip filter elemen (`F-08`).
  3. **Tab 2 — Layanan & Reservasi (`S-03`):** Katalog 4 paket konsultasi `IDR` (`F-09`), Modal Pemesanan Slot Malam `21.00–03.00 WIB` (`F-10`) dengan *Sequential Auto-Blocking* 1–6 sesi (`F-11`), tombol melayang `"Chat Tarot Reader"` ber-badge dinamis saat reader menginisiasi sesi (`F-16`), menuju **Simulasi Checkout `QRIS` (`S-04` / `F-12`)** dan **Konfirmasi Pembayaran & Pengingat Lokal (`S-05` / `F-13`)**.
  4. **Tab 3 — Asisten AI Madame Arcanova (`S-07`):** Ruang curhat 24 jam dengan 4 chip pemicu cepat, penarikan kartu virtual (`F-19`), serta penyaring batasan topik aman (`F-20`).
  5. **Tab 4 — Profil & Pengaturan (`S-08`):** Kartu avatar & zodiak, akses **Riwayat Pemesanan Sesi (`S-06` / `F-14`)**, pintasan Chat Reader (`21.00–03.00 WIB`), modal Edit Profil (`F-21`), konfirmasi Logout, dan Hapus Akun Permanen.
  6. **Gerbang Autentikasi & Registrasi:** Layar **Login Kredensial (`S-09` / `F-03`)** dengan *Auto-Role Routing* serta layar **Registrasi & Pemilih Avatar (`S-10` / `F-02`)** tanpa input zona waktu.
  7. **Portal Tarot Reader (`S-12`) & Live Chat (`S-11`):** Dasbor 3 tab khusus praktisi (*Chat Aktif*, *Jadwal Konsultasi* `21.00–03.00 WIB`, *Profil Reader* dengan saklar siap konsultasi `F-18`), inisiasi pemicu obrolan klien (`F-16`), serta **Ruang Live Chat Dua Arah (`S-11` / `F-15`)** dengan kebijakan penghapusan otomatis **H+3** (`F-17`).

##### Spesifikasi Diagram Sitemap (`Gambar 3.1` — Dirender Ulang pada Fase 3)
```text
ARCANOVA Mobile (Root)
├── Gerbang Autentikasi
│   ├── S-09 Login Kredensial (F-03 · Auto-Role Routing)
│   └── S-10 Registrasi & Avatar Picker (F-02)
├── Konteks Tamu & Klien — S-01 Shell Navigasi Bawah (4 Tab)
│   ├── Tab 1: S-02 Beranda & Eksplorasi Tarot
│   │   ├── Dek 3D Gyroscope & Kartu Harian (F-04, F-05)
│   │   ├── Spread 3-Kartu Past·Present·Future (F-06)
│   │   ├── Bagikan Kartu Refleksi (F-07)
│   │   └── Ensiklopedia 22 Major Arcana + Filter (F-08)
│   ├── Tab 2: S-03 Katalog Layanan & Reservasi (IDR · 21.00–03.00 WIB)
│   │   ├── Katalog 4 Paket + Modal Multi-Slot Auto-Blocking (F-09, F-10, F-11)
│   │   ├── S-04 Simulasi Checkout QRIS + Timer 15m/EXPIRED (F-12)
│   │   ├── S-05 Konfirmasi Sesi & Pengingat 5/10 Menit (F-13)
│   │   └── FAB Dinamis "Chat Tarot Reader" (F-16) ──► S-11 Live Chat
│   ├── Tab 3: S-07 Asisten AI Madame Arcanova (F-19, F-20)
│   └── Tab 4: S-08 Profil & Pengaturan Akun (F-21)
│       ├── S-06 Riwayat Pemesanan Sesi (F-14) ──► S-11 Live Chat
│       ├── Dialog Edit Profil
│       └── Konfirmasi Logout / Hapus Akun Permanen
└── Konteks Praktisi — S-12 Portal Tarot Reader (F-18)
    ├── Tab Chat Aktif & Inisiasi Sesi (F-16) ──► S-11 Live Chat (H+3 Purge · F-15, F-17)
    ├── Tab Jadwal Konsultasi (21.00–03.00 WIB)
    └── Tab Profil Reader & Status Siap Konsultasi
```
**Caption Baru:** `Gambar 3.1 Sitemap Arsitektur Informasi Hierarkis ARCANOVA (4 Tab, 12 Layar)`

---

#### 3.3 User Flows (Alur Pengguna)
Seluruh alur proses bisnis utama dirampingkan menjadi **7 User Flow (`UF-01` s.d. `UF-07`)** yang 100% bebas fitur gimik (menghapus `UF-06 Hub Mistis` lama, biometrik, blockchain, dan multi-zona waktu):

| Kode | Judul User Flow | Caption Gambar Baru | Ringkasan Langkah Utama (Acuan Regenerasi Diagram Fase 3) | Status Diagram |
| :--- | :--- | :--- | :--- | :---: |
| **UF-01** | Onboarding, Registrasi, dan Autentikasi | `Gambar 3.2` | Buka app → cek sesi tersimpan (`SharedPreferences`) → jika ada langsung masuk sesuai peran; jika kosong masuk *Guest Mode* (`S-01/S-02`) → opsional ke Login (`S-09`) atau Registrasi tanpa zona waktu (`S-10`) → hash `SHA-256 + salt` → *Auto-Role Routing* (`Klien` → `S-01`, `Reader` → `S-12`). | **Gambar Ulang** |
| **UF-02** | Eksplorasi Beranda, *Spread* 3-Kartu, dan Ensiklopedia Tarot | `Gambar 3.3` | Masuk Beranda (`S-02`) → cabang: (a) Tarik Kartu Harian 3D (*Gyroscope/Shake*), (b) Tarik *Spread* 3-Kartu (*Past · Present · Future*), (c) Cari & filter elemen pada Ensiklopedia 22 Major Arcana → opsional tekan `"Bagikan Refleksi"` (`F-07`) untuk membagikan afirmasi umum secara aman. | **Gambar Ulang** |
| **UF-03** | Reservasi Multi-Slot dan Simulasi Pembayaran `QRIS` | `Gambar 3.4` | Buka Layanan (`S-03`) → pilih paket (`IDR`) → cek status login (jika Tamu arahkan ke `S-09/S-10`) → pilih tanggal, 1–6 sesi, jam malam `21.00–03.00 WIB` (*Auto-Blocking* `Penuh`/`Bentrok`), & pengingat 5/10 menit → lanjut ke Simulasi QRIS (`S-04`, timer 15 menit) → cabang: **Timer Habis (`EXPIRED` → buat tagihan ulang)** atau **Konfirmasi Berhasil** → Layar Konfirmasi (`S-05`) & tersimpan di Riwayat (`S-06`). | **Gambar Ulang** |
| **UF-04** | Konsultasi Langsung Bersama Tarot Reader | `Gambar 3.5` | Pesanan `CONFIRMED` (`S-05/S-06`) → terima notifikasi lokal 5/10 menit sebelum sesi → Reader membuka sesi sehingga FAB `"Chat Tarot Reader"` muncul dinamis (`S-03`) → masuk Ruang *Live Chat* (`S-11`, jam operasional `21.00–03.00 WIB`) → konsultasi dua arah (atau pesan penenang di luar jam praktik) → selesai sesi & pesan otomatis terhapus pada **H+3** (`F-17`). | **Gambar Ulang** |
| **UF-05** | Percakapan Reflektif Bersama AI Madame Arcanova | `Gambar 3.6` | Buka Tab AI Chat (`S-07`) → pilih chip topik cepat / ketik curhat / tekan ikon tarik kartu virtual → sistem menjalankan *Topical Guardrails* (`F-20`) → cabang: **di luar topik** (tolak sopan & arahkan kembali) vs **topik valid** (proses Gemini API opsional / NLP lokal Dart → tampilkan respons empatik + kartu rekomendasi). | **Selaraskan ID `S-07`** |
| **UF-06** | Profil Pengguna, Riwayat Pesanan, dan Pengaturan Akun *(dulu `UF-07`)* | `Gambar 3.7` | Buka Tab Profil (`S-08`) → lihat avatar & zodiak → cabang: (a) buka **Riwayat Pemesanan Sesi (`S-06`)** untuk cek status pesanan & buka chat sesi, (b) **Edit Profil** (nama, email, tanggal lahir), (c) **Keluar Sesi (Logout)** dengan modal konfirmasi, (d) **Hapus Akun Permanen** dengan konfirmasi ganda. *(Tanpa biometrik, zona waktu, & blockchain).* | **Gambar Ulang** |
| **UF-07** | Manajemen Antrean dan Sesi Tarot Reader *(dulu `UF-08`)* | `Gambar 3.8` | Login akun Reader (`S-09`) → *Auto-Role Routing* ke Portal Reader (`S-12`) → atur saklar `"Status Siap Konsultasi"` → pantau tab *Jadwal Konsultasi* (`21.00–03.00 WIB`) → pilih pesanan klien lunas & tekan `"Buka Roomchat Sesi Ini"` → memicu FAB klien & memulai percakapan dua arah di `S-11`. | **Gambar Ulang** |

---

## 7. Audit & Draf Final BAB IV (*Skeleton Plane*, Canva Hal. 36–48 → 100% Rubrik PDF DPP)

### 7.1 Temuan Audit BAB IV Saat Ini (*Before*)

| Lokasi (Canva `Hal. 36–48`) | Masalah / Inkonsistensi yang Ditemukan | Perbaikan pada Draf Baru (*After*) |
| :--- | :--- | :--- |
| **Hal. 36–43 (`4.1` & `Tabel 4.1`)** | • Memuat **14 layar (`S-01..S-14`)**, termasuk `S-07` (*Hub Mistis*) & `S-12` (*Pemindai Sidik Jari*).<br>• `S-03`, `S-05`, `S-09`, `S-11`, `S-14` penuh referensi zona waktu/kurs asing/biometrik; `S-06` penuh garis rantai blockchain `0x...`.<br>• Typo caption **`"Asistem AI"`** pada `Gambar 4.3` dan klaster wireframe memuat layar mati (`Hub Mistis`, `Fingerprint`). | Dirampingkan menjadi **12 layar aktif (`S-01` s.d. `S-12`)** dan **6 pasang wireframe bersih (`Gambar 4.1` s.d. `Gambar 4.6`)** yang dirender ulang (disarankan lewat Figma agar sekaligus siap jadi aset purwarupa). |
| **Hal. 44–45 (`4.2 Crazy 8`)** | Subbab ekstra di luar **PDF DPP Hal. 4**, mengandung duplikasi nomor caption **`Gambar 4.4`**, dan penuh gimik (`M-04` kurs asing, `M-05` London GMT, `M-08` Segel Abadi *The Destiny Chain*). | **Dihapus total**; nomor subbab setelahnya naik bersih menjadi `4.2` dan `4.3`. |
| **Hal. 46–47 (`4.3` → `4.2 Wayfinding`)** | `4.3.2` masih menyebut tombol `"Perbarui Status Pembayaran"` tanpa menyebut status `EXPIRED` & warna tab masih merujuk ke 5 tab. | Diperbarui ke **`4.2.1`** & **`4.2.2`**, menyelaraskan tombol `"Konfirmasi Simulasi Pembayaran"` + status `EXPIRED`, dan indikator aktif **4 tab**. |
| **Hal. 47–48 (`4.4` → `4.3 Navigation Design`)** | • **`Global Navigation`** masih menyebut **5 destinasi (`Beranda, Layanan, Eksplorasi, AI Chat, Profil`)**.<br>• **`Local Navigation`** masih mencontohkan **3 sub-tab `Mystic Hub (Cinta, Feng Shui, Sanctuary)`**.<br>• **`4.4.3`** masih menyebut **`rantai blok bertingkat`**.<br>• Ada subbab ekstra `4.5 Ringkasan Skeleton Plane`. | • `Global Navigation` diubah ke **4 destinasi (`Beranda, Layanan, AI Chat, Profil`)**.<br>• `Local Navigation` diganti ke **3 sub-tab Portal Reader (`S-12`)** & **5 chip filter elemen Ensiklopedia (`S-02`)**.<br>• Hapus *"rantai blok bertingkat"* → ganti ke **status pesanan pada daftar Riwayat Sesi (`S-06`)**.<br>• Hapus `4.5 Ringkasan`. |

### 7.2 Draf Final BAB IV (*Skeleton Plane* — 3 Subbab Rubrik PDF DPP)

#### 4.1 Interface Design (Desain Antarmuka / Wireframe)
Wireframe *low-fidelity* disusun untuk memetakan tata letak komponen, bobot informasi, dan alur kontrol dari **12 layar aktif ARCANOVA (`S-01` sampai `S-12`)** pada **Tabel 4.1**, serta divisualisasikan berpasangan dalam **6 gambar wireframe (`Gambar 4.1` sampai `Gambar 4.6`)**:

**Tabel 4.1 Katalog Antarmuka Pengguna ARCANOVA (`S-01` s.d. `S-12`)**

| ID | Nama Antarmuka | Peran Pengguna | Ringkasan Tata Letak dan Elemen Kunci |
| :---: | :--- | :--- | :--- |
| **`S-01`** | Shell Navigasi Utama | Tamu, Klien | Material 3 `NavigationBar` dengan **4 tab destinasi** (`Beranda`, `Layanan`, `AI Chat`, `Profil`) dan `IndexedStack`. |
| **`S-02`** | Beranda & Eksplorasi Tarot | Tamu, Klien | Kartu harian 3D (*Gyroscope tilt* & geser sentuh), tombol `"Kocok Kartu Baru"` / *Shake*, panel **Spread 3-Kartu (*Past · Present · Future*)**, tombol `"Bagikan Refleksi"`, serta akordeon Ensiklopedia 22 Major Arcana berfilter 5 elemen. |
| **`S-03`** | Katalog Layanan & Modal Multi-Slot | Tamu, Klien | Daftar 4 kartu paket konsultasi (`IDR`), modal pemesanan 1–6 sesi malam (`21.00–03.00 WIB`) dengan *auto-blocking* (`Sesi 1/N`, `Bentrok`, `Penuh`) & pengingat 5/10 menit, serta FAB dinamis `"Chat Tarot Reader"`. |
| **`S-04`** | Simulasi Checkout Pembayaran `QRIS` | Klien Terdaftar | Kontainer berlabel **Simulasi QRIS (Sandbox)**, kode pesanan, total `IDR`, hitung mundur 15 menit oranye, tombol `"Konfirmasi Simulasi Pembayaran"`, dan status `EXPIRED` + tombol buat ulang bila waktu habis. |
| **`S-05`** | Konfirmasi Pembayaran & Pengingat Sesi | Klien Terdaftar | Badge `"BERHASIL (Confirmed)"`, rincian paket & jadwal `WIB`, kartu `"Pengingat Otomatis (5/10 Menit)"`, dan tombol akses riwayat/obrolan. |
| **`S-06`** | Riwayat Pemesanan Sesi | Klien Terdaftar | Daftar kartu pesanan `"RIWAYAT SESI KAMU"` berbasis tabel `bookings`: kode pesanan, paket, jadwal `WIB`, total `IDR`, badge status (`Terkonfirmasi`/`Selesai`), dan tombol `"Buka Ruang Obrolan Konsultasi"`. |
| **`S-07`** | Asisten AI Madame Arcanova | Tamu, Klien | Riwayat chat AI dengan bubble ungu/gelap, 4 chip topik cepat, tombol tarik kartu virtual, *guardrails* topik, kolom input, dan tombol kirim. |
| **`S-08`** | Profil & Pengaturan Akun | Tamu, Klien | Kartu avatar & zodiak, menu `"Riwayat Pemesanan Layanan"` dan `"Chat Tarot Reader (21.00–03.00 WIB)"`, dialog `"Edit Profil Kamu"` (nama, email, tanggal lahir), tombol `"Keluar Sesi (Logout)"`, dan `"Hapus Akun Permanen"`. |
| **`S-09`** | Halaman Masuk (Login) | Publik / Tamu | Logo orb ungu, form kredensial tunggal (`SHA-256 + salt`), tombol `"Masuk Akun"`, tautan registrasi, opsi kembali ke mode tamu, dan *auto-role routing*. |
| **`S-10`** | Halaman Registrasi & Pemilih Avatar | Publik / Tamu | Pemilih avatar (`Wanita / Cewek`, `Pria / Cowok`), username, email, kata sandi (minimal 6 karakter), DatePicker tanggal lahir, dan validasi *inline*. |
| **`S-11`** | Ruang Obrolan Live Chat | Klien, Reader | Antarmuka obrolan dua arah, indikator online/offline selaras **`21.00–03.00 WIB`**, bubble kanan/kiri, input teks, penyegaran berkala, dan kebijakan hapus otomatis **H+3**. |
| **`S-12`** | Portal Tarot Reader | Khusus Reader | Dasbor 3 tab (*Chat Aktif*, *Jadwal Konsultasi* `21.00–03.00 WIB`, *Profil Reader*), kartu pesanan lunas, tombol `"Buka Roomchat Sesi Ini"`, dan saklar `"Status Siap Konsultasi"`. |

**Rencana 6 Gambar Wireframe Grayscale (Digambar Ulang via Figma / Generator Fase 2):**
- `Gambar 4.1` — Wireframe **Beranda (`S-02`)** dan **Katalog Layanan (`S-03`)**
- `Gambar 4.2` — Wireframe **Modal Pemesanan Multi-Slot (`S-03`)** dan **Simulasi Checkout `QRIS` (`S-04`)**
- `Gambar 4.3` — Wireframe **Konfirmasi Sesi (`S-05`)** dan **Riwayat Pemesanan Sesi (`S-06`)**
- `Gambar 4.4` — Wireframe **Asisten AI Madame Arcanova (`S-07`)** dan **Profil & Pengaturan Akun (`S-08`)**
- `Gambar 4.5` — Wireframe **Halaman Masuk (`S-09`)** dan **Registrasi & Pemilih Avatar (`S-10`)**
- `Gambar 4.6` — Wireframe **Ruang Obrolan Live Chat (`S-11`)** dan **Portal Tarot Reader (`S-12`)**

#### 4.2 Information Design & Wayfinding
- **4.2.1 Prinsip Desain Informasi:** Hierarki tipografi jelas (`32 pt` tajuk utama, `16 pt` subjudul/harga, `13 pt` isi dengan *line-height* `1,4`), pengelompokan kartu *glassmorphism* yang tegas, serta pesan kesalahan berbahasa manusia yang empatik (*bukan kode error teknis*).
- **4.2.2 Penunjuk Arah (*Wayfinding*):** Menjawab *"Di mana saya sekarang?"* (judul `AppBar` konsisten + pil indikator aktif pada **4 tab bawah**), *"Apa yang bisa saya lakukan di sini?"* (CTA ungu solid di bawah layar + chip filter horizontal), dan *"Ke mana berikutnya?"* (panah kembali standar + label langkah eksplisit seperti `"Lanjut ke Simulasi QRIS"` → `"Konfirmasi Simulasi Pembayaran"` / `"Buat Pesanan Ulang"` saat `EXPIRED`).

#### 4.3 Navigation Design (Rancangan Navigasi)
- **4.3.1 Klasifikasi Lima Jenis Navigasi:**
  1. *Global Navigation:* `NavigationBar` persisten **4 destinasi** (`Beranda`, `Layanan`, `AI Chat`, `Profil`).
  2. *Local Navigation:* Sub-tab pada **Portal Tarot Reader (`S-12`: *Chat Aktif*, *Jadwal Konsultasi*, *Profil Reader*)** serta **5 chip filter elemen pada Ensiklopedia 22 Major Arcana (`S-02`)**.
  3. *Supplementary Navigation:* Pintasan `"Riwayat Pemesanan Layanan"` dari Profil (`S-08`) menuju `S-06`.
  4. *Contextual Navigation:* Tombol `"Buka Ruang Obrolan Konsultasi"` pada kartu pesanan `S-06` dan FAB dinamis `"Chat Tarot Reader"` pada `S-03` ketika reader memulai sesi.
  5. *Courtesy Navigation:* Aksi administratif sekunder di bagian bawah Profil (`Edit Profil`, `Logout`, `Hapus Akun Permanen`).
- **4.3.2 Pola Desain Navigasi & Pemenuhan Tiga Tujuan Simultan:** Memadukan *Bottom Tab Navigation* (*thumb zone*), *CTA Buttons*, *Modal Bottom Sheet* (slot multi-sesi, detail kartu, *Spread 3-Kartu*), dan *Stack Navigation* (alur checkout linear `S-03 → S-04 → S-05`), sekaligus mengomunikasikan hubungan paket layanan serta relevansi status pesanan aktif pada daftar Riwayat Sesi (`S-06`).

---

## 8. Audit & Draf Final BAB V (*Surface Plane & Style Guide*, Canva Hal. 49–54 → 100% Rubrik PDF DPP)

### 8.1 Temuan Audit BAB V Saat Ini (*Before*)

| Lokasi (Canva `Hal. 49–54`) | Masalah / Inkonsistensi yang Ditemukan | Perbaikan pada Draf Baru (*After*) |
| :--- | :--- | :--- |
| **Hal. 49–50 (`5.1` Mockup Klaster)** | • Ada blok kosong `[318]` & `[TABLE 319]`.<br>• Klaster 4 berjudul **`"Buku Besar Takdir & Fitur Pendukung"`** berisi **`The Destiny Chain (S-06)`**, **`Hub Mistis/LBS (S-07)`**, & **`Profil & Biometrik (S-09)`**.<br>• Semua screenshot lama menampilkan 5 tab, biometrik, & zona waktu. | • Seluruh screenshot **diambil ulang** dari aplikasi Flutter pasca-refaktor (4 tab, 12 layar `S-01..S-12`).<br>• Klaster 4 diubah menjadi **`Riwayat Pemesanan & Pengelolaan Akun`** (`S-06` & `S-08`).<br>• Hapus blok kosong `[318]`/`[TABLE 319]`. |
| **Hal. 51–53 (Struktur `5.2` + `5.3` vs PDF DPP)** | Laporan lama memisah Warna (`5.2`) dan Tipografi (`5.3`), sehingga UI Kit jadi `5.4`; **PDF DPP Hal. 4** menggabungkan **`Color Palette & Typography`** menjadi satu subbab (`5.2`) dan **`Style Guide / UI Kit`** sebagai `5.3`. | Digabung rapi menjadi tepat **3 subbab PDF DPP**: `5.1 Sensory Design`, `5.2 Color Palette & Typography` (`5.2.1` Warna & 60-30-10 + WCAG, `5.2.2` Tipografi), dan `5.3 Style Guide / UI Kit`. |
| **Hal. 52 & 54 (`Tabel 5.1`, `60-30-10`, `WCAG`, `5.4.2`)** | Frasa **`"rantai blockchain"`** dan **`"simpul rantai takdir"`** masih muncul di **4 tempat** (`Tabel 5.1` baris `#00D2FF`, teks `60-30-10`, teks `WCAG 2.1`, dan `Aturan Konsistensi Visual`). | Keempatnya dibersihkan menjadi peran UI nyata (`garis fokus input, border slot terpilih, highlight ikon aktif, tombol FAB, dan badge status`). |
| **Hal. 54 (`Tabel 5.3` UI Kit)** | Spesifikasi `Navigasi Bawah` & `FAB` belum menyebut **4 tab** dan badge dinamis DB. | Diselaraskan: `Material 3 NavigationBar` **4 tab** & FAB dengan badge unread dinamis dari basis data. |

### 8.2 Draf Final BAB V (*Surface Plane & Style Guide* — 3 Subbab Rubrik PDF DPP)

#### 5.1 Sensory Design (Visual Interface)
Tampilan *high-fidelity* hasil akhir aplikasi Flutter yang telah direfaktor dikelompokkan dalam **4 klaster alur utama** (seluruh gambar dicapture ulang pada Fase 3):
- **`Gambar 5.1` Klaster Autentikasi & Eksplorasi Tamu:** Login (`S-09`), Registrasi & Avatar (`S-10`), Beranda Dek 3D + *Spread 3-Kartu* & *Share* (`S-02`).
- **`Gambar 5.2` Klaster Reservasi Layanan & Simulasi `QRIS`:** Katalog Layanan & Modal Multi-Slot `21.00–03.00 WIB` (`S-03`), Simulasi Checkout `QRIS` (`S-04`), dan Konfirmasi Sesi (`S-05`).
- **`Gambar 5.3` Klaster Konsultasi AI & Live Chat Reader:** Asisten AI Madame Arcanova (`S-07`), Ruang Live Chat (`S-11`), dan Portal Tarot Reader (`S-12`).
- **`Gambar 5.4` Klaster Riwayat Pemesanan & Pengelolaan Akun:** Riwayat Pemesanan Sesi (`S-06`) dan Profil & Pengaturan Akun (`S-08`).

#### 5.2 Color Palette & Typography (Palet Warna & Tipografi)
- **5.2.1 Palet Warna, Komposisi 60-30-10, & Rasio Kontras WCAG 2.1 (`Tabel 5.1`):**
  - Token HEX dipertahankan utuh (**Primer:** `Neon Purple #9D4EDD`; **Sekunder:** `Astral Indigo #14133A`, `Card Surface #1C1A4A`; **Aksen:** `Celestial Cyan #00D2FF` [*garis fokus input, border slot terpilih, highlight ikon aktif, & border FAB*], `Arcane Silver #F1F5F9`; **Netral:** `Void Black #090A15`, `Text Primary #F8FAFC`, `Muted #B4B7C9`; **Semantik:** `Emerald #00E676` sukses, `Crimson #FF3366` penuh/error, `Orange #FF9100` bentrok/timer/warning).
  - Proporsi **60-30-10** (60% `Void Black`/`Astral Indigo`, 30% `Card Surface`, 10% `Neon Purple` & `Celestial Cyan` pada CTA, slot aktif, dan indikator fokus) + bukti kontras **WCAG 2.1** (`18,8:1` *Text Primary*, `18,0:1` *Arcane Silver*, `10,9:1` / `9,0:1` *Celestial Cyan*, `4,6:1` teks putih di atas CTA `#9D4EDD` dan *Crimson* `#FF3366` — seluruhnya bebas frasa *blockchain/rantai takdir*).
- **5.2.2 Pilihan Font, Hierarki Tipografi (`Tabel 5.2`), & Keterbacaan:**
  - `Cinzel Decorative` & `Cinzel` untuk display/heading sakral-modern; `Poppins` untuk teks isi & kontrol UI (`32 / 24 / 20 / 16 / 15 / 13 / 11 pt`), batas panjang baris `60–75` karakter, *line-height* `1,4–1,5`, dan *letter-spacing* `0,5–1,0 pt` pada label tombol.

#### 5.3 Style Guide / UI Kit
- **`Tabel 5.3` Katalog Komponen Reusable:** 8 komponen standar (*CTA Button* solid `#9D4EDD` r=16, *Secondary Outlined Button*, *Glassmorphism Card* `#1C1A4A` 85% r=20, *Rounded Input Field* r=16, **Material 3 `NavigationBar` 4 Tab**, *Extended Pill Glowing FAB* ber-badge unread dinamis, *Centered Glass Confirmation Dialog*, dan *Outlined System Icons* 24 px / 16 px).
- **Aturan Konsistensi Visual:** Margin aman horizontal `20 px`, sistem spasi `8-pt grid` (`4/8/16/24 px`), dan 3 tingkat elevasi (*neutral shadow*, *violet glass shadow*, dan *neon glow* pada CTA, kartu terpilih, & tombol FAB).

---

## 9. Audit & Draf Final BAB VI (*Kesimpulan & Tautan Luaran*, Canva Hal. 55–57 → 100% Rubrik PDF DPP)

### 9.1 Temuan Audit BAB VI Saat Ini (*Before*)

| Lokasi (Canva `Hal. 55–57`) | Masalah / Inkonsistensi yang Ditemukan | Perbaikan pada Draf Baru (*After*) |
| :--- | :--- | :--- |
| **Hal. 55 (`6.1.1 Ringkasan Solusi`)** | Mengklaim **multi-zona waktu (`WIB, WITA, London GMT`)**, **3 mata uang (`IDR, USD, GBP`)**, **biometrik lokal**, dan **Blockchain PoW (`The Destiny Chain`)**. | Diganti 100% menjadi 4 pilar solusi nyata hasil refaktor (Guest-First + Spread/Share, Multi-Slot `21.00–03.00 WIB` + Simulasi QRIS `IDR`, AI Confidante 24 jam, dan Privasi H+3 + Portal Reader). |
| **Hal. 55–56 (`6.1.2 Keterpaduan` & `Gambar 6.1`)** | Masih merujuk pada **`F-04` biometrik**, **`F-09/F-10` kurs & lintas negara**, **Model Konseptual**, **`UF-01..UF-08`**, **`14 layar (S-01..S-14)`**, **`Crazy 8`**, dan **`5 tab`**. | Seluruh kalimat & **`Gambar 6.1`** diperbarui ke **`21 fitur (F-01..F-21)`**, **4 Tab / 12 Layar (`S-01..S-12`)**, dan **7 User Flow (`UF-01..UF-07`)**. |
| **Hal. 56 (`6.1.3 Keterbatasan`)** | Belum menyebutkan bahwa AI default berjalan menggunakan *fallback* NLP lokal bila `GEMINI_API_KEY` tidak dikonfigurasi. | Ditambahkan poin keterbatasan jujur soal *fallback* NLP lokal vs API Gemini opsional. |
| **Hal. 57 (`6.2 Tautan Luaran`, `Tabel 6.1`)** | Hanya mencantumkan GitHub + placeholder YouTube; PDF DPP (`Hal. 1 & 5`) menyebut tautan **Interactive Prototype (Figma)** & **Video Walkthrough YouTube (5–10 menit)**. | Menyediakan baris jelas untuk **Interactive Prototype (Figma)** *(jika dibuat lewat Figma)* + **Source Code Aplikasi Flutter (GitHub)** + **Video Presentasi & Walkthrough (YouTube)**. |

### 9.2 Draf Final BAB VI (*Kesimpulan & Tautan Luaran* — 2 Subbab Rubrik PDF DPP)

#### 6.1 Kesimpulan Project
- **Ringkasan Solusi Desain (4 Pilar Terpadu):**
  1. *Frictionless Guest-First Exploration:* Akses tanpa login ke kartu harian 3D *Gyroscope*, **Spread 3-Kartu (*Past · Present · Future*)**, **Bagikan Kartu Refleksi**, dan ensiklopedia 22 Major Arcana (`F-01`, `F-04`–`F-08`).
  2. *Automated Night-Slot & Multi-Session Auto-Blocking:* Katalog transparan `IDR`, jadwal malam konsisten **`21.00–03.00 WIB`**, pemblokiran sekuensial 1–6 sesi bebas bentrok, **Simulasi QRIS (Sandbox)** bertimer + status `EXPIRED`, pengingat lokal 5/10 menit, dan **Riwayat Pemesanan Sesi** standar (`F-09`–`F-14`).
  3. *24/7 Empathetic AI Companion:* Ruang refleksi instan bersama **Madame Arcanova** di luar jam praktik malam reader dengan batasan topik aman (`F-19`, `F-20`).
  4. *Ephemeral Privacy & Dedicated Reader Portal:* Kredensial ter-hash (`SHA-256 + salt`), penghapusan otomatis obrolan live chat pada **H+3**, serta Portal Khusus Tarot Reader yang memicu ruang obrolan tanpa mengekspos kontak pribadi (`F-03`, `F-15`–`F-18`, `F-21`).
- **Keterpaduan Lima Lapisan *Elements of UX* (`Gambar 6.1` — Dirender Ulang):**
  - *Strategy → Scope:* `N-01`–`N-08` melahirkan **21 fitur terukur (`F-01`–`F-21`)** dan 6 kategori konten.
  - *Scope → Structure:* Diterjemahkan menjadi matriks interaksi (`Tabel 3.1`), **Arsitektur Informasi 4 Tab / 12 Layar (`Gambar 3.1`)**, dan **7 User Flow (`UF-01`–`UF-07`)**.
  - *Structure → Skeleton:* Diwujudkan dalam **wireframe 12 layar (`S-01`–`S-12`, `Gambar 4.1`–`4.6`)**, wayfinding eksplisit, dan navigasi bawah **4 tab**.
  - *Skeleton → Surface:* Dilapisi identitas visual *Cyber-Mystic* (`#090A15`, `#9D4EDD`, `#00D2FF`, WCAG 2.1, `Cinzel` + `Poppins`) dan UI Kit konsisten.
- **Keterbatasan Sistem (Jujur) & Potensi Pengembangan (*Roadmap* 3 Fase):**
  - *Keterbatasan:* (1) Dataset baru mencakup 22 Major Arcana (belum 56 Minor Arcana), (2) Pembayaran masih **Simulasi QRIS (Sandbox)** belum terhubung API Midtrans/Xendit, (3) *Live Chat* memakai PostgreSQL lokal (belum cloud terkelola), (4) AI berjalan via *fallback* NLP lokal Dart bila `GEMINI_API_KEY` tidak diatur, (5) Komunikasi baru berbasis teks.
  - *Roadmap:* **Fase 1** (56 Minor Arcana + API Midtrans/Xendit + LLM cloud produksi), **Fase 2** (panggilan suara/video terenkripsi WebRTC + papan spread kolaboratif saat live), **Fase 3** (cloud PostgreSQL/Supabase + jaringan kemitraan reader terkurasi).

#### 6.2 Tautan Luaran (*Deliverables Link*) — `Tabel 6.1`
| Luaran | Tautan dan Keterangan |
| :--- | :--- |
| **Interactive High-Fidelity Prototype (Figma)** | `[URL Link Figma — opsional/diisi bila wireframe & prototype dibuat di Figma]` |
| **Aplikasi Mobile Flutter (GitHub)** | `https://github.com/kayzchf/Mobile.git` |
| **Video Presentasi & Walkthrough (YouTube, 5–10 menit)** | `[URL Link YouTube — diisi setelah rekaman demo pasca-refaktor]` |

---

## 10. Peta Eksekusi Menyeluruh (*End-to-End Execution Pipeline*) & Strategi Aset Visual

| Fase | Lingkup Pekerjaan | Alat / Jalur | Output Terverifikasi |
| :-: | :--- | :--- | :--- |
| **Fase 1** | **Refaktor & Perbaikan Aplikasi Flutter (`lib/`)** — Hapus semua gimik & dead code, ubah ke 4 tab, bangun *Spread 3-Kartu* & *Bagikan Refleksi*, perbaiki 5 bug wajib (jam `21:00–03:00 WIB`, unread DB, QRIS `EXPIRED`, AI env/fallback, persistensi login). | Flutter / Dart (`c:\MyProjects\Mobile\`) | `flutter analyze` bersih + unit/widget test lulus untuk booking, slot malam, expiry, & auth. |
| **Fase 2** | **Wireframe (`BAB IV`), Diagram (`BAB III` & `VI`), & Prototype Opsional** — **Opsi Figma (disarankan):** Sign-in plugin Figma → buat wireframe grayscale `S-01..S-12` (+ prototype interaktif bila perlu untuk rubrik PDF) → ekspor PNG tajam. **Diagram IA (`Gambar 3.1`), `UF-01..UF-07` (`Gambar 3.2–3.8`), & `Gambar 6.1`:** dirender HD dan siap diunggah. | **Figma MCP** *(setelah Anda sign-in)* dan/atau generator PNG HD lokal | 15 aset diagram & wireframe baru (`Gambar 3.1–3.8`, `4.1–4.6`, `6.1`) bebas gimik & 100% cocok kode. |
| **Fase 3** | **Capture Screenshot High-Fidelity (`BAB V`)** — Jalankan aplikasi hasil Fase 1 di emulator/perangkat, tangkap seluruh layar aktif `S-01..S-12`, susun menjadi `Gambar 5.1`–`Gambar 5.4`. | Flutter Emulator / Device | 4 klaster mockup asli aplikasi terbaru (4 tab, `IDR`, `21.00–03.00 WIB`, tanpa gimik). |
| **Fase 4** | **Penyelarasan Laporan Canva (`DAHb6TZqEAs`) & Google Docs** — Tulis ulang naskah **BAB I–VI** sesuai draf di atas, **unggah & tempel langsung seluruh gambar baru ke Canva `DAHb6TZqEAs`**, susun ulang nomor halaman & Daftar Isi (`Hal. 02`), dan sinkronkan ke **Google Docs** (`redbluezygote@gmail.com` sudah terhubung). | **Canva MCP** (upload + `edit-design` langsung) & **Google Docs CLI** | Canva PDF & Google Docs 100% rampung rubrik PDF DPP, rapi tanpa overflow & tanpa halaman kosong. |
| **Fase 5** | **Audit Integritas Akhir** — Cek otomatis `0` kata gimik tersisa (*blockchain, biometrik, London, Malioboro, Love Matcher, Feng Shui, Crazy 8, Hook Model, 09.00–18.00*), `100%` cocok ID `F-01..F-21`, `S-01..S-12`, `UF-01..UF-07`. | Script verifikasi otomatis | Laporan final & aplikasi siap demo dan rekam video YouTube 5–10 menit. |
