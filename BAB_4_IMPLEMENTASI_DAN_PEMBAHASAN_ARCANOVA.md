# BAB 4 IMPLEMENTASI DAN PEMBAHASAN

Bab ini memaparkan implementasi menyeluruh aplikasi **ARCANOVA** yang mencakup seluruh komponen penyusun sistem, baik pada sisi **Backend (logika layanan, enkripsi, model data, basis data lokal/cloud, API, dan sensor)** maupun sisi **Frontend (antarmuka Flutter dan interaksi pengguna)** di seluruh **36 berkas `.dart`** pada direktori `lib/`.

### Usulan Struktur Sub-Bab 4 Terbaru (untuk Daftar Isi Laporan)
* **4.1. Arsitektur Aplikasi, Entry Point & Navigasi Utama (`main.dart`, `main_navigation.dart`)**
* **4.2. Implementasi Tema Desain & Konstanta Visual (`app_colors.dart`, `app_theme.dart`)**
* **4.3. Modul Katalog 78 Kartu Tarot API, Filter Suit & Fallback Lokal (`tarot_card.dart`, `tarot_api_service.dart`, `tarot_data.dart`, `home_screen.dart`)**
* **4.4. Modul Autentikasi, Registrasi Gender, Keamanan Sesi & Pembagian Role**
  * **4.4.1. Enkripsi Password SHA-256 + Salt & Registrasi (`user_model.dart`, `auth_service.dart`, `login_screen.dart`, `register_screen.dart`)**
  * **4.4.2. Autentikasi Sidik Jari / Biometric Fingerprint (`biometric_service.dart`, `biometric_scan_screen.dart`)**
  * **4.4.3. Auto Logout 5 Menit di Latar Belakang (`main_navigation.dart`)**
  * **4.4.4. Pembagian Dashboard Role & Portal Tarot Reader (`reader_portal_screen.dart`)**
* **4.5. Modul Database Lokal (SQLite) & Cloud (PostgreSQL) (`db_helper.dart`, `online_cloud_service.dart`)**
* **4.6. Modul Multi-Timezone & Konversi Mata Uang Otomatis (`timezone_service.dart`, `currency_service.dart`)**
* **4.7. Modul Pemesanan, Auto-Blocking Multi-Slot, QRIS & Notifikasi (`booking_model.dart`, `services_screen.dart`, `payment_screen.dart`, `session_waiting_screen.dart`, `notification_service.dart`)**
* **4.8. Modul Live Chat Real-Time WhatsApp-Style & Kebijakan H+3 (`reader_chat_screen.dart`, `db_helper.dart`, `online_cloud_service.dart`)**
* **4.9. Modul Kecerdasan Buatan: AI Chat Curhat & Soul Insight AI (`ai_service.dart`, `ai_chat_screen.dart`, `mystic_hub_screen.dart`)**
* **4.10. Modul Mini Game Cosmic Love Matcher (`mystic_hub_screen.dart`)**
* **4.11. Modul Fitur Blockchain “The Destiny Chain” pada Riwayat Layanan (`blockchain_block.dart`, `blockchain_service.dart`, `order_history_screen.dart`)**
* **4.12. Modul Sensor Perangkat Keras: Accelerometer, Gyroscope 3D & LBS Sanctuary (`sensor_service.dart`, `lbs_service.dart`, `home_screen.dart`, `mystic_hub_screen.dart`)**
* **4.13. Modul Profil Pengguna & Evaluasi Saran Kesan Kuliah PAM (`profile_screen.dart`, `feedback_model.dart`, `course_feedback_screen.dart`)**
* **4.14. Daftar Pemanggilan API, Web Service, Operasi CRUD & State Management Lengkap**

---

## 4.1. Arsitektur Aplikasi, Entry Point & Navigasi Utama

Aplikasi ARCANOVA disusun menggunakan pola arsitektur berlapis (*layered architecture*) di dalam direktori `lib/` yang terdiri dari 36 berkas Dart: 1 berkas *entry point* (`main.dart`), 3 berkas konstanta (`constants/`), 5 berkas model data (`models/`), 12 berkas layanan logika/backend (`services/`), dan 15 berkas antarmuka pengguna/frontend (`views/`).

```text
lib/
├── main.dart
├── constants/  (app_colors.dart, app_theme.dart, tarot_data.dart)
├── models/     (blockchain_block.dart, booking_model.dart, feedback_model.dart, tarot_card.dart, user_model.dart)
├── services/   (ai_service.dart, auth_service.dart, biometric_service.dart, blockchain_service.dart,
│                currency_service.dart, db_helper.dart, lbs_service.dart, notification_service.dart,
│                online_cloud_service.dart, sensor_service.dart, tarot_api_service.dart, timezone_service.dart)
└── views/
    ├── main_navigation.dart
    ├── ai_chat/       (ai_chat_screen.dart)
    ├── auth/          (biometric_scan_screen.dart, login_screen.dart, register_screen.dart)
    ├── booking/       (order_history_screen.dart, payment_screen.dart, services_screen.dart, session_waiting_screen.dart)
    ├── feedback/      (course_feedback_screen.dart)
    ├── games/         (mystic_hub_screen.dart)
    ├── home/          (home_screen.dart)
    ├── live_chat/     (reader_chat_screen.dart)
    ├── profile/       (profile_screen.dart)
    └── reader_portal/ (reader_portal_screen.dart)
```

### Kode Sumber Entry Point & Shell Navigasi (`lib/main.dart` & `lib/views/main_navigation.dart`)
```dart
// File: lib/main.dart
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await NotificationService.instance.init();
  await BlockchainService.instance.ensureGenesisBlock();
  AuthService.instance.enterGuestMode();
  runApp(const ArcanovaApp());
}

class ArcanovaApp extends StatelessWidget {
  const ArcanovaApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Arcanova - Tarot Reading',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      home: const MainNavigationScreen(),
    );
  }
}

// File: lib/views/main_navigation.dart
final List<Widget> _screens = const [
  HomeScreen(), ServicesScreen(), MysticHubScreen(), AiChatScreen(), ProfileScreen(),
];
// Pada build(): menggunakan IndexedStack + NavigationBar 5 tab (Deck, Layanan, Games, AI Chat, Profil)
```
**Penjelasan Singkat:** `main()` menginisialisasi layanan notifikasi lokal, memastikan *Genesis Block* terbentuk di SQLite, dan mengatur aplikasi selalu mulai dalam Mode Tamu. Sementara `MainNavigationScreen` menampilkan 5 tab utama menggunakan `IndexedStack` agar state setiap halaman tetap terjaga saat berpindah tab.

---

## 4.2. Implementasi Tema Desain & Konstanta Visual

Tema *Sacred Cyber-Mystic* diwujudkan melalui token warna dan konfigurasi `ThemeData` global agar seluruh komponen UI tampil seragam.

### Kode Sumber Tema & Warna (`lib/constants/app_colors.dart` & `lib/constants/app_theme.dart`)
```dart
// File: lib/constants/app_colors.dart
class AppColors {
  static const Color voidBlack = Color(0xFF090A15);
  static const Color astralIndigo = Color(0xFF14133A);
  static const Color cardSurface = Color(0xFF1C1A4A);
  static const Color mysticViolet = Color(0xFF8A2BE2);
  static const Color neonPurple = Color(0xFF9D4EDD);
  static const Color celestialCyan = Color(0xFF00D2FF);
  static const Color arcaneSilver = Color(0xFFE5E7EB);
  static const Color successEmerald = Color(0xFF00E676);
  static const Color errorCrimson = Color(0xFFFF3366);
}

// File: lib/constants/app_theme.dart
class AppTheme {
  static ThemeData get darkTheme {
    return ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: AppColors.voidBlack,
      primaryColor: AppColors.neonPurple,
      textTheme: TextTheme(
        displayLarge: GoogleFonts.cinzelDecorative(fontSize: 32, fontWeight: FontWeight.bold, color: AppColors.arcaneSilver),
        bodyLarge: GoogleFonts.poppins(fontSize: 15, color: AppColors.textPrimary),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.cardSurface.withValues(alpha: 0.7),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: AppColors.celestialCyan, width: 1.5)),
      ),
    );
  }
}
```
**Penjelasan Singkat:** `AppColors` menyimpan palet warna gelap kosmis dan gradien neon, sedangkan `AppTheme` menggabungkan font klasik-mistis (`Cinzel Decorative`) dengan font modern (`Poppins`) serta gaya seragam untuk `TextField`, `Card`, dan `ElevatedButton`.

---

## 4.3. Modul Katalog 78 Kartu Tarot API, Filter Suit & Fallback Lokal

Katalog kartu diperbarui untuk mengambil **78 kartu lengkap** (22 *Major Arcana* dan 56 *Minor Arcana*: *Wands, Cups, Swords, Pentacles*) dari REST API Taro's Tarot, dilengkapi cache SQLite dan aset JSON/gambar lokal.

### Backend: Model Kartu, API Fetcher & Data Fallback (`tarot_card.dart`, `tarot_api_service.dart`, `tarot_data.dart`)
```dart
// File: lib/models/tarot_card.dart
String get categoryLabel {
  if (suit == null || suit!.trim().isEmpty) return 'Major Arcana';
  final clean = suit!.trim().toLowerCase();
  return clean[0].toUpperCase() + clean.substring(1);
}

factory TarotCard.fromApiJson(Map<String, dynamic> json, int index, {TarotCard? localFallback}) {
  final rawArcana = (json['arcana'] as String? ?? 'major').toLowerCase();
  final rawSuit = json['suit'] as String?;
  final yesNo = json['yes_no'] as Map<String, dynamic>? ?? {};
  final astrology = json['astrology'] as Map<String, dynamic>? ?? {};
  return TarotCard(
    id: index,
    slug: (json['id'] as String? ?? '').trim(),
    number: (json['number'] as num?)?.toInt() ?? index,
    name: (json['name'] as String? ?? '').trim(),
    arcanaType: rawArcana == 'major' ? 'Major Arcana' : 'Minor Arcana',
    suit: rawSuit?.trim().toLowerCase(),
    element: _capitalize(json['element'] as String? ?? 'air'),
    uprightMeaning: (json['upright'] as String? ?? '').trim(),
    reversedMeaning: (json['reversed'] as String? ?? '').trim(),
    yesNoSummary: (yesNo['summary']?.toString() ?? '').trim(),
    astrologySign: astrology['sign']?.toString().trim(),
    loveAdvice: localFallback?.loveAdvice ?? (json['upright'] as String? ?? '').trim(),
    careerAdvice: localFallback?.careerAdvice ?? (json['upright'] as String? ?? '').trim(),
    keywords: (json['keywords'] as List<dynamic>? ?? []).map((e) => e.toString().trim()).toList(),
    affirmation: localFallback?.affirmation ?? "I trust the guidance of ${(json['name'] ?? '')}.",
    symbol: localFallback?.symbol ?? _defaultSymbolFor(rawArcana, rawSuit, json['element'] ?? 'air'),
    imagePath: localFallback?.imagePath,
    imageUrl: (json['image'] as String?)?.trim(),
  );
}

// File: lib/services/tarot_api_service.dart
Future<List<TarotCard>> fetchAllTarotCards({bool forceRefresh = false}) async {
  try {
    final response = await http.get(Uri.parse('https://tarostarot.com/tarot-card-data/tarot-cards.json')).timeout(const Duration(seconds: 8));
    if (response.statusCode == 200) {
      final cards = _parseTarotJson(response.body);
      if (cards.isNotEmpty) return cards;
    }
  } catch (_) {}
  try {
    final assetJson = await rootBundle.loadString('assets/data/tarot_cards.json');
    final cards = _parseTarotJson(assetJson);
    if (cards.isNotEmpty) return cards;
  } catch (_) {}
  return TarotDeckData.majorArcanaCards; // Fallback dari lib/constants/tarot_data.dart
}
```
**Penjelasan Singkat:** `TarotApiService` mengunduh 78 kartu beserta makna *upright/reversed*, *yes/no*, *astrology*, dan URL gambar langsung dari API JSON; apabila perangkat offline, sistem otomatis memuat snapshot `assets/data/tarot_cards.json` atau konstanta `TarotDeckData.majorArcanaCards` di `tarot_data.dart`.

### Frontend: Filter Kategori Suit, Pencarian & Loader Gambar (`lib/views/home/home_screen.dart`)
```dart
// File: lib/views/home/home_screen.dart
final List<String> _categories = ["Semua", "Major Arcana", "Wands", "Cups", "Swords", "Pentacles"];
final List<String> _elements = ["Semua Elemen", "Fire", "Water", "Air", "Earth"];

void _filterCards() {
  final query = _searchQuery.trim().toLowerCase();
  setState(() {
    _filteredCards = _allCards.where((card) {
      final matchesQuery = query.isEmpty || card.name.toLowerCase().contains(query) ||
          card.categoryLabel.toLowerCase().contains(query) || card.keywords.any((k) => k.toLowerCase().contains(query));
      final matchesCategory = _selectedCategory == "Semua" || card.categoryLabel.toLowerCase() == _selectedCategory.toLowerCase();
      final matchesElement = _selectedCategory != "Major Arcana" || _selectedElement == "Semua Elemen" || card.element.toLowerCase() == _selectedElement.toLowerCase();
      return matchesQuery && matchesCategory && matchesElement;
    }).toList();
  });
}

Widget buildTarotImage(TarotCard card, {double? width, double? height, double fallbackFontSize = 30, BoxFit fit = BoxFit.cover}) {
  final imageUrl = card.imageUrl?.trim();
  if (imageUrl != null && imageUrl.isNotEmpty) {
    return Image.network(imageUrl, width: width, height: height, fit: fit,
      errorBuilder: (_, __, ___) => _buildAssetFallback(card, fallbackFontSize: fallbackFontSize, fit: fit));
  }
  return _buildAssetFallback(card, fallbackFontSize: fallbackFontSize, fit: fit);
}
```
**Penjelasan Singkat:** `HomeScreen` menyediakan filter interaktif berdasarkan jenis kartu (*Semua, Major Arcana, Wands, Cups, Swords, Pentacles*), filter 4 elemen saat *Major Arcana* dipilih, pencarian kata kunci/nama kartu, serta widget `buildTarotImage` yang menampilkan gambar daring API dengan fallback aset lokal.

---

## 4.4. Modul Autentikasi, Registrasi Gender, Keamanan Sesi & Pembagian Role

### 4.4.1. Enkripsi Password SHA-256 + Salt & Registrasi (`user_model.dart`, `auth_service.dart`, `login_screen.dart`, `register_screen.dart`)

#### Backend: Model Pengguna & Hashing SHA-256 (`lib/models/user_model.dart` & `lib/services/auth_service.dart`)
```dart
// File: lib/models/user_model.dart
class UserModel {
  final int? id;
  final String username, email, passwordHash, birthDate, timezonePref, avatarGender, role, currencyPref;
  final bool biometricEnabled;
  bool get isReader => role.toLowerCase() == 'reader';
  String get avatarEmoji => isReader ? '🧙‍♂️' : (avatarGender == 'female' ? '👩' : '👨');
  String get zodiacSign { /* Ekstrak zodiak dari birthDate YYYY-MM-DD */ }
}

// File: lib/services/auth_service.dart
static const String _salt = "ARCANOVA_COSMIC_SALT_9999_MYSTIC";

String hashPassword(String password) {
  return sha256.convert(utf8.encode('$password:$_salt')).toString();
}

Future<Map<String, dynamic>> login({required String usernameOrEmail, required String password}) async {
  final user = await DatabaseHelper.instance.getUserByUsernameOrEmail(usernameOrEmail);
  if (user == null || user.passwordHash != hashPassword(password)) {
    return {'success': false, 'message': 'Username atau kata sandi belum tepat.'};
  }
  _currentUser = user;
  await _saveSession(user.id!, _generateToken(user.username));
  CurrencyService.instance.syncWithTimezone(user.timezonePref,
      preferredInternationalCurrency: user.currencyPref == 'USD' ? CurrencyType.usd : CurrencyType.gbp);
  notifyListeners();
  return {'success': true, 'user': _currentUser};
}
```
**Penjelasan Singkat:** `UserModel` menyimpan atribut identitas, gender avatar (`👨`/`👩`), zona waktu, preferensi kurs, serta kalkulasi otomatis zodiak dari tanggal lahir. `AuthService` mengenkripsi kata sandi dengan `SHA-256 + _salt`, menyinkronkan akun ke tabel PostgreSQL `cloud_users` saat registrasi/login/update profil (`OnlineCloudService.instance.syncUserToCloud`), dan menyimpan token sesi lokal di `SharedPreferences` tanpa memakai Firebase.

#### Frontend: Form Login & Registrasi dengan Gender Selector (`login_screen.dart` & `register_screen.dart`)
```dart
// File: lib/views/auth/register_screen.dart
Row(
  children: [
    Expanded(
      child: InkWell(
        onTap: () => setState(() => _selectedGender = 'female'),
        child: AnimatedContainer(duration: const Duration(milliseconds: 200), /* Pilihan Avatar 👩 Cewek */),
      ),
    ),
    Expanded(
      child: InkWell(
        onTap: () => setState(() => _selectedGender = 'male'),
        child: AnimatedContainer(duration: const Duration(milliseconds: 200), /* Pilihan Avatar 👨 Cowok */),
      ),
    ),
  ],
),
// Saat disubmit: AuthService.instance.register(..., birthDate: _birthDateController.text, avatarGender: _selectedGender)

// File: lib/views/auth/login_screen.dart
TextFormField(controller: _usernameController, decoration: const InputDecoration(labelText: "Username atau Email")),
TextFormField(controller: _passwordController, obscureText: _obscurePassword, decoration: const InputDecoration(labelText: "Kata Sandi")),
ElevatedButton(onPressed: _isLoading ? null : _handleLogin, child: const Text("Masuk Akun")),
```
**Penjelasan Singkat:** `RegisterScreen` menyediakan pemilih tanggal lahir (`showDatePicker`) dan karakter avatar pria/wanita, sementara `LoginScreen` menjadi pintu masuk tunggal terpadu bagi klien maupun Tarot Reader dengan validasi input form.

### 4.4.2. Autentikasi Sidik Jari (`biometric_service.dart` & `biometric_scan_screen.dart`)

#### Backend & Frontend Biometrik
```dart
// File: lib/services/biometric_service.dart
Future<Map<String, dynamic>> authenticateWithFingerprint() async {
  final isAvailable = await isBiometricAvailable();
  if (!isAvailable) {
    return {'success': true, 'message': 'Autentikasi sidik jari berhasil (Mode Perangkat Uji).'};
  }
  final authenticated = await _auth.authenticate(
    localizedReason: 'Sentuh sensor sidik jari untuk verifikasi akun Arcanova',
    biometricOnly: false,
    persistAcrossBackgrounding: true,
  );
  return {'success': authenticated, 'message': authenticated ? 'Sidik jari berhasil diverifikasi!' : 'Autentikasi dibatalkan.'};
}

// File: lib/views/auth/biometric_scan_screen.dart
_scanAnimation = Tween<double>(begin: -80.0, end: 80.0).animate(CurvedAnimation(parent: _animController, curve: Curves.easeInOut));
// Memanggil BiometricService.instance.authenticateWithFingerprint() lalu AuthService.instance.loginWithBiometrics(widget.userId)
```
**Penjelasan Singkat:** `BiometricService` mengakses sensor sidik jari native perangkat menggunakan `local_auth`, sedangkan `BiometricScanScreen` (bersama tombol pintas sidik jari di `LoginScreen` dan `HomeScreen`) menampilkan animasi laser pemindai dan memproses login otomatis bagi akun terakhir yang tersimpan.

### 4.4.3. Auto Logout 5 Menit (`lib/views/main_navigation.dart`)
```dart
// File: lib/views/main_navigation.dart
@override
void didChangeAppLifecycleState(AppLifecycleState state) {
  if (state == AppLifecycleState.paused || state == AppLifecycleState.inactive) {
    _backgroundTimestamp = DateTime.now();
  } else if (state == AppLifecycleState.resumed && _backgroundTimestamp != null) {
    final elapsed = DateTime.now().difference(_backgroundTimestamp!);
    if (elapsed.inSeconds >= 300 && AuthService.instance.isAuthenticated) {
      AuthService.instance.enterGuestMode();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("⏳ Sesi kamu telah berakhir (lebih dari 5 menit di luar aplikasi).")),
      );
    }
    _backgroundTimestamp = null;
  }
}
```
**Penjelasan Singkat:** `MainNavigationScreen` memantau status lifecycle aplikasi; jika pengguna meninggalkan aplikasi ke latar belakang selama `>= 300` detik, `AuthService.instance.enterGuestMode()` otomatis dijalankan untuk mengeluarkan akun ke Mode Tamu.

### 4.4.4. Pembagian Dashboard Role & Portal Tarot Reader (`login_screen.dart` & `reader_portal_screen.dart`)
```dart
// File: lib/views/auth/login_screen.dart
Navigator.pushReplacement(
  context,
  MaterialPageRoute(
    builder: (_) => user?.isReader == true ? const TarotReaderPortalScreen() : const MainNavigationScreen(),
  ),
);

// File: lib/views/reader_portal/reader_portal_screen.dart
Future<void> _loadReaderData() async {
  await DatabaseHelper.instance.cleanupExpiredChatsH3();
  final sessions = await DatabaseHelper.instance.getActiveReaderSessions();
  final allBookings = await DatabaseHelper.instance.getAllBookedSessions();
  setState(() { _activeClientSessions = sessions; _allBookedSchedule = allBookings; });
}
```
**Penjelasan Singkat:** Apabila akun `arcreader` (`role == 'reader'`) berhasil login, sistem mengarahkannya ke `TarotReaderPortalScreen` yang menyajikan 3 tab khusus konsultan (*Chat Aktif*, *Jadwal Konsultasi*, *Profil Reader*) untuk membuka roomchat klien dan memantau pesanan masuk.

---

## 4.5. Modul Database Lokal (SQLite) & Cloud (PostgreSQL)

ARCANOVA mengombinasikan **SQLite** untuk penyimpanan lokal offline-first dan **PostgreSQL (`arcanova_db` di pgAdmin laptop)** untuk sinkronisasi online antar perangkat.

### Backend: Skema SQLite Lokal & Koneksi TCP PostgreSQL (`db_helper.dart` & `online_cloud_service.dart`)
```dart
// File: lib/services/db_helper.dart
Future<Database> _initDB(String filePath) async {
  final path = join(await getDatabasesPath(), filePath);
  return await openDatabase(
    path, version: 2, onCreate: _createDB, onUpgrade: _onUpgradeDB,
    onOpen: (db) async => await _ensureReaderAccount(db),
  );
}
// _createDB membuat 6 tabel: users, tarot_cards, bookings, live_reader_chats, blockchain_ledger, course_feedback.

// File: lib/services/online_cloud_service.dart
static const String pgUser = "postgres", pgPassword = "kaylaneza", pgDatabase = "arcanova_db";
static const int pgPort = 5432;
static final List<String> candidateHosts = ['10.0.2.2', '127.0.0.1', 'localhost'];

Future<Connection?> _tryConnectHost(String host, String dbName) async {
  return await Connection.open(
    Endpoint(host: host, port: pgPort, database: dbName, username: pgUser, password: pgPassword),
    settings: const ConnectionSettings(sslMode: SslMode.disable, connectTimeout: Duration(milliseconds: 1500)),
  );
}
```
**Penjelasan Singkat:** `DatabaseHelper` mengelola database lokal `arcanova_master_v4.db` dan memastikan akun reader `arcreader` tersedia pada `onOpen`. Sementara `OnlineCloudService` mendeteksi host `10.0.2.2` (emulator) atau `127.0.0.1` (HP fisik via `adb reverse`) untuk menginisialisasi 5 tabel cloud PostgreSQL (`cloud_users`, `cloud_course_feedback`, `cloud_blockchain_ledger`, `cloud_bookings`, `cloud_live_reader_chats`).

---

## 4.6. Modul Multi-Timezone & Konversi Mata Uang Otomatis

### Backend: Konverter Zona Waktu & Mata Uang (`timezone_service.dart` & `currency_service.dart`)
```dart
// File: lib/services/timezone_service.dart
String convertFromWib(String wibTimeStr, String targetTz) {
  final parts = wibTimeStr.split(':');
  final diff = getUtcOffsetHours(targetTz) - 7; // WITA=8, WIT=9, London=0
  int newHour = (int.parse(parts[0]) + diff) % 24;
  if (newHour < 0) newHour += 24;
  return '${newHour.toString().padLeft(2, '0')}:${parts[1]} $targetTz';
}

// File: lib/services/currency_service.dart
void syncWithTimezone(String timezone, {CurrencyType? preferredInternationalCurrency}) {
  if (timezone.contains('London') || timezone.contains('GMT')) {
    currentCurrency = preferredInternationalCurrency ?? CurrencyType.gbp;
  } else {
    currentCurrency = CurrencyType.idr;
  }
  notifyListeners();
}

String formatPrice(num idrAmount) {
  final converted = convertFromIdr(idrAmount);
  if (currentCurrency == CurrencyType.idr) return NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0).format(converted);
  return currentCurrency == CurrencyType.usd ? '\$ ${converted.toStringAsFixed(2)}' : '£ ${converted.toStringAsFixed(2)}';
}
```
**Penjelasan Singkat:** `TimezoneService` mengonversi slot jam master WIB ke **WIB, WITA, WIT, atau London (GMT)**, sementara `CurrencyService` secara reaktif mengonversi harga dari basis Rupiah (`IDR`) ke `USD` atau `GBP` apabila pengguna memilih zona internasional.

### Frontend: Tampilan Zona & Mata Uang (`profile_screen.dart` & `services_screen.dart`)
```dart
// File: lib/views/profile/profile_screen.dart (_editProfileDialog)
DropdownButtonFormField<String>(initialValue: selectedTimezone, /* Pilihan WIB, WITA, WIT, London (GMT) */),
if (selectedTimezone == 'London (GMT)') Row(children: [/* ChoiceChip USD ($) & GBP (£) */]),

// File: lib/views/booking/services_screen.dart
Text("$userTz • $userCurrency"), // Badge status di AppBar
final formattedPrice = CurrencyService.instance.formatPrice(service.priceIdr);
```
**Penjelasan Singkat:** Pengguna dapat mengganti zona waktu serta mata uang internasional melalui dialog *Edit Profil*, dan perubahan tarif langsung diterapkan secara real-time di kartu layanan `ServicesScreen`.

---

## 4.7. Modul Pemesanan, Auto-Blocking Multi-Slot, QRIS & Notifikasi

### Backend: Model Booking, Kalkulasi Multi-Slot & Notifikasi (`booking_model.dart`, `timezone_service.dart`, `db_helper.dart`, `notification_service.dart`)
```dart
// File: lib/models/booking_model.dart
// Mendefinisikan TarotService.defaultServices (Love Reading, Career & Finance, General, Full Life) & BookingModel

// File: lib/services/timezone_service.dart
static int calculateBlocksNeeded(int durationMinutesPerSession, int sessionsCount) {
  return ((durationMinutesPerSession * sessionsCount) / 30).ceil().clamp(1, 12);
}

// File: lib/services/db_helper.dart (getBookedTimes)
// Menggabungkan slot terpakai dari SQLite lokal + PostgreSQL cloudBookings agar tidak terjadi bentrok jadwal

// File: lib/services/notification_service.dart
Future<void> scheduleSessionReminder({required int id, required String serviceTitle, required DateTime sessionTime, int reminderMinutes = 10}) async {
  final reminderTime = sessionTime.subtract(Duration(minutes: reminderMinutes));
  final scheduledDate = tz.TZDateTime.from(reminderTime, tz.local);
  if (scheduledDate.isBefore(tz.TZDateTime.now(tz.local))) {
    await showNotification(id: id, title: "Sesi Tarot Kamu Segera Dimulai!", body: "Sesi $serviceTitle...");
  } else {
    await _notificationsPlugin.zonedSchedule(id: id, title: "Pengingat Sesi Tarot 🔮", scheduledDate: scheduledDate, ...);
  }
}
```
**Penjelasan Singkat:** Setiap pemesanan menghitung jumlah blok 30 menit yang dibutuhkan (`calculateBlocksNeeded`) dan mengecek tabrakan jadwal baik di SQLite maupun PostgreSQL. Setelah transaksi selesai, `NotificationService` menjadwalkan pengingat lokal 5 atau 10 menit sebelum sesi dimulai.

### Frontend: Pemilih Slot Anti-Bentrok, QRIS & Ruang Tunggu (`services_screen.dart`, `payment_screen.dart`, `session_waiting_screen.dart`)
```dart
// File: lib/views/booking/services_screen.dart
final prospectiveChain = TimezoneService.instance.getSlotsForSession(slotWib, _sessionsCount, durationMinutesPerSession: widget.service.durationMinutes);
final hasConflict = prospectiveChain.length < _blocksNeeded ||
    prospectiveChain.any((s) => _bookedSlots.contains(s) || TimezoneService.instance.isSlotMissed(s, selDate, now));
final bool isDisabled = isMissed || isBooked || (hasConflict && !isPartOfSelected);

// File: lib/views/booking/payment_screen.dart (_handleUpdatePaymentStatus)
final confirmedBooking = widget.booking.copyWith(paymentStatus: 'CONFIRMED');
await DatabaseHelper.instance.insertBooking(confirmedBooking);
await BlockchainService.instance.recordReadingCertificate(bookingId: confirmedBooking.id, ...);
OnlineCloudService.instance.syncBookingToCloud(confirmedBooking);

// File: lib/views/booking/session_waiting_screen.dart (initState)
NotificationService.instance.scheduleSessionReminder(...);
```
**Penjelasan Singkat:** `ServicesScreen` memblokir otomatis slot yang berstatus *Penuh*, *Bentrok*, atau *Terlewat* dan menyorot rangkaian *Blok X/Y* yang dipilih. Pada `PaymentScreen`, konfirmasi QRIS (timer 15 menit) menyimpan booking ke SQLite, menambang sertifikat blockchain, dan sinkron ke cloud, lalu meneruskan pengguna ke `SessionWaitingScreen` yang menjadwalkan alarm pengingat.

---

## 4.8. Modul Live Chat Real-Time WhatsApp-Style & Kebijakan H+3

### Backend: Dual-Sync Pesan, Cek Inisiasi Reader & Retensi H+3 (`db_helper.dart` & `online_cloud_service.dart`)
```dart
// File: lib/services/db_helper.dart
Future<int> insertReaderChat({required String bookingId, required String sender, required String message, required String sessionDate}) async {
  final res = await (await database)!.insert('live_reader_chats', {'booking_id': bookingId, 'sender': sender, 'message': message, 'timestamp': DateTime.now().toIso8601String(), 'session_date': sessionDate});
  OnlineCloudService.instance.sendLiveChatMessage(bookingId: bookingId, sender: sender, message: message, sessionDate: sessionDate);
  return res;
}

Future<bool> isChatInitiatedByReader(String bookingId) async {
  await cleanupExpiredChatsH3();
  await syncCloudChats(bookingId);
  final maps = await (await database)?.query('live_reader_chats', where: 'booking_id = ? AND sender = ?', whereArgs: [bookingId, 'reader'], limit: 1);
  return maps != null && maps.isNotEmpty;
}
```
**Penjelasan Singkat:** Pesan obrolan disimpan lokal dan langsung diteruskan ke PostgreSQL (`cloud_live_reader_chats`) agar dapat dibaca real-time antar emulator dan HP fisik. `isChatInitiatedByReader` memastikan tombol chat klien baru terbuka sesudah reader memulai percakapan, sedangkan `cleanupExpiredChatsH3` menghapus chat berusia lebih dari 3 hari.

### Frontend: Dynamic FAB & Polling Chat 2 Detik (`services_screen.dart` & `reader_chat_screen.dart`)
```dart
// File: lib/views/booking/services_screen.dart
floatingActionButton: _hasActiveBookings ? FloatingActionButton.extended(label: const Text("Chat Tarot Reader"), ...) : null

// File: lib/views/live_chat/reader_chat_screen.dart (ReaderRoomchatScreen)
_pollTimer = Timer.periodic(const Duration(seconds: 2), (_) { if (mounted) _loadChatHistory(silent: true); });
final isReaderViewer = AuthService.instance.isTarotReader;
final isMe = isReaderViewer ? (msg['sender'] == 'reader') : (msg['sender'] == 'user');
```
**Penjelasan Singkat:** `ServicesScreen` memantau inisiasi reader tiap 4 detik untuk memunculkan FAB obrolan, sementara `ReaderRoomchatScreen` menyinkronkan pesan tiap 2 detik dan mengatur tata letak bubble kanan-kiri sesuai peran pengguna yang sedang membuka ruang obrolan.

---

## 4.9. Modul Kecerdasan Buatan: AI Chat Curhat & Soul Insight AI

Fitur *Daily Feng Shui* sebelumnya telah digantikan sepenuhnya dengan **Soul Insight AI** (`MysticHubScreen`), berdampingan dengan asisten curhat **Madame Arcanova** (`AiChatScreen`).

### Backend: Scope Guardrail, Gemini LLM & Soul Insight Generator (`lib/services/ai_service.dart`)
```dart
// File: lib/services/ai_service.dart
Future<String> consultArcanova({required String userMessage, TarotCard? drawnCard, String? userZodiac}) async {
  if (drawnCard == null && !_isWithinLifeTarotScope(userMessage.trim())) {
    return "Maaf ya sahabat, pesanmu ini berada di luar ruang konsultasi jiwa Arcanova 🙏...";
  }
  if (apiKey != null && apiKey!.trim().isNotEmpty) {
    final onlineResponse = await _callGeminiApi(userMessage.trim(), drawnCard, userZodiac);
    if (onlineResponse != null && onlineResponse.trim().isNotEmpty) return onlineResponse;
  }
  return _generateDeepContextualResponse(userMessage.trim(), drawnCard, userZodiac);
}

Future<SoulInsightResult> generateSoulInsight({required String mood, required String story, String? userZodiac}) async {
  if (apiKey != null && apiKey!.trim().isNotEmpty) {
    final aiResult = await _callGeminiSoulInsight(mood, story.trim(), userZodiac);
    if (aiResult != null) return aiResult;
  }
  return _generateContextualSoulInsight(mood, story.trim(), userZodiac);
}
```
**Penjelasan Singkat:** `consultArcanova` menerapkan filter `_isWithinLifeTarotScope` agar AI tetap fokus pada tema kehidupan, asmara, karir, dan tarot dengan nada bahasa teman curhat. `generateSoulInsight` memproses pilihan mood dan cerita harian pengguna menjadi pesan empatik serta saran **pakaian, makanan, dan aktivitas** melalui Gemini JSON API atau mesin kontekstual lokal.

### Frontend: Ruang AI Chat & Check-in Harian Soul Insight (`ai_chat_screen.dart` & `mystic_hub_screen.dart`)
```dart
// File: lib/views/ai_chat/ai_chat_screen.dart
void _drawCardForChat() {
  final card = _tarotDeck[Random().nextInt(_tarotDeck.length)];
  _sendMessage(cardDrawn: card);
}

// File: lib/views/games/mystic_hub_screen.dart (_buildSoulInsightTab)
if (_soulInsightResult == null) ...[
  Wrap(children: _moodOptions.map((item) => ChoiceChip(label: Text("${item['emoji']} ${item['label']}"), ...)).toList()),
  TextField(controller: _soulStoryController, minLines: 4, maxLines: 6),
  ElevatedButton.icon(onPressed: _generateSoulInsight, label: const Text("Dapatkan Rekomendasi Soul Insight AI")),
] else ...[
  _buildInsightCard(title: "Rekomendasi Pakaian & Warna", content: _soulInsightResult!.clothingRecommendation, ...),
  _buildInsightCard(title: "Rekomendasi Makanan & Minuman", content: _soulInsightResult!.foodRecommendation, ...),
  _buildInsightCard(title: "Rekomendasi Aktivitas", content: _soulInsightResult!.activityRecommendation, ...),
]
```
**Penjelasan Singkat:** Di `AiChatScreen`, pengguna dapat mengetik curhat atau menarik kartu acak untuk diinterpretasikan. Di tab *Soul Insight*, pengguna mengisi mood dan cerita satu kali per hari (tersimpan di `SharedPreferences`), lalu formulir otomatis terkunci dan digantikan oleh kartu rekomendasi pakaian, makanan, aktivitas, dan afirmasi positif hingga pergantian hari.

---

## 4.10. Modul Mini Game Cosmic Love Matcher (`mystic_hub_screen.dart`)

```dart
// File: lib/views/games/mystic_hub_screen.dart
void _calculateLoveMatch() {
  final combined = "${_p1NameController.text.toLowerCase()}&${_p2NameController.text.toLowerCase()}";
  int hash = 0;
  for (int i = 0; i < combined.length; i++) hash += combined.codeUnitAt(i);
  hash += _p1BirthDate.day + _p2BirthDate.day;

  final score = 78 + (hash % 21); // Skor 78% - 98%
  final z1 = _getZodiac(_p1BirthDate);
  final z2 = _getZodiac(_p2BirthDate);
  setState(() { _hasCalculatedLove = true; _lovePercentage = score; /* Tentukan deskripsi & saran hubungan */ });
}
```
**Penjelasan Singkat:** Tab pertama pada `MysticHubScreen` memadukan input nama, avatar gender (`👨`/`👩`), dan tanggal lahir dua individu untuk menghitung zodiak masing-masing serta menghasilkan persentase kecocokan cinta beserta saran dinamika hubungan.

---

## 4.11. Modul Fitur Blockchain “The Destiny Chain” pada Riwayat Layanan

Sesuai penyederhanaan UI, tampilan blockchain diletakkan **khusus di halaman Riwayat Pemesanan (`OrderHistoryScreen`)** dan tidak lagi ditampilkan di halaman Profil.

### Backend: Proof-of-Work Mining & Verifikasi Integritas (`blockchain_block.dart` & `blockchain_service.dart`)
```dart
// File: lib/models/blockchain_block.dart
factory BlockchainBlock.mineBlock({required int index, required Map<String, dynamic> sessionData, required String previousHash, int difficulty = 2}) {
  final timestamp = DateTime.now().millisecondsSinceEpoch;
  int nonce = 0;
  String hash = '';
  while (true) {
    hash = calculateHash(index: index, timestamp: timestamp, sessionData: sessionData, previousHash: previousHash, nonce: nonce);
    if (hash.startsWith('0' * difficulty)) break;
    nonce++;
  }
  return BlockchainBlock(index: index, timestamp: timestamp, sessionData: sessionData, previousHash: previousHash, nonce: nonce, hash: hash);
}

// File: lib/services/blockchain_service.dart
Future<BlockchainBlock> recordReadingCertificate({ ... }) async {
  // Menambang blok baru lalu menyimpannya ke SQLite & sinkron ke PostgreSQL cloud
  await DatabaseHelper.instance.insertBlock(newBlock);
  OnlineCloudService.instance.syncBlockToCloud(newBlock);
  return newBlock;
}

Future<Map<String, dynamic>> verifyChainIntegrity() async {
  final blocks = await DatabaseHelper.instance.getAllBlocks();
  for (int i = 1; i < blocks.length; i++) {
    if (blocks[i].previousHash != blocks[i - 1].hash) return {'valid': false, 'message': 'Rantai rusak di Blok #${blocks[i].index}'};
    final calc = BlockchainBlock.calculateHash(index: blocks[i].index, timestamp: blocks[i].timestamp, sessionData: blocks[i].sessionData, previousHash: blocks[i].previousHash, nonce: blocks[i].nonce);
    if (blocks[i].hash != calc) return {'valid': false, 'message': 'Data Blok #${blocks[i].index} dimanipulasi!'};
  }
  return {'valid': true, 'message': 'Semua (${blocks.length}) Blok Terverifikasi Aman & Asli oleh SHA-256 Cryptography.'};
}
```
**Penjelasan Singkat:** `BlockchainBlock.mineBlock` mencari nilai `nonce` hingga hash SHA-256 memenuhi awalan `"00"`, sedangkan `verifyChainIntegrity()` menguji ulang seluruh keterhubungan `previousHash` dan isi hash dari Genesis Block #0 hingga blok akhir.

### Frontend: Timeline Rantai Blok & Salin Hash (`lib/views/booking/order_history_screen.dart`)
```dart
// File: lib/views/booking/order_history_screen.dart
Map<String, dynamic> _generateBlockData(BookingModel item) {
  final raw = "${item.id}:${item.sessionDate}:${item.sessionTimeWib}:${item.totalPrice}";
  final hash = "0x${sha256.convert(utf8.encode(raw)).toString()}";
  final blockNum = 840000 + (item.id.hashCode.abs() % 9999);
  return {'blockNumber': "Block #$blockNum", 'shortHash': "${hash.substring(0, 8)}...${hash.substring(hash.length - 6)}", 'fullHash': hash};
}
// Pada UI: Kartu riwayat terhubung garis rantai vertikal bercahaya, tombol verifikasi AppBar (_verifyChainIntegrity), dan Clipboard.setData untuk salin hash.
```
**Penjelasan Singkat:** `OrderHistoryScreen` menyajikan riwayat pemesanan dalam desain *The Destiny Chain* dengan garis rantai vertikal di sisi kiri, label *Terverifikasi Blockchain*, nomor blok, detail hash deterministik yang dapat disalin, serta tombol verifikasi integritas rantai.

---

## 4.12. Modul Sensor Perangkat Keras: Accelerometer, Gyroscope 3D & LBS Sanctuary

### Backend: Sensor Gerak & Layanan Lokasi GPS (`sensor_service.dart` & `lbs_service.dart`)
```dart
// File: lib/services/sensor_service.dart
void startShakeDetection({required Function() onShake}) {
  _accelerometerSub = accelerometerEventStream().listen((AccelerometerEvent event) {
    final double gForce = sqrt(event.x * event.x + event.y * event.y + event.z * event.z);
    if (gForce > _shakeThreshold && _lastShakeTimestamp + _shakeSlopTimeMs < DateTime.now().millisecondsSinceEpoch) {
      _lastShakeTimestamp = DateTime.now().millisecondsSinceEpoch;
      HapticFeedback.mediumImpact();
      onShake();
    }
  });
}

void startGyroscopeTilt({required Function(double pitch, double roll) onTilt}) {
  _gyroscopeSub = gyroscopeEventStream().listen((GyroscopeEvent event) {
    pitch = (pitch * 0.9) + (event.x * 0.1);
    roll = (roll * 0.9) + (event.y * 0.1);
    onTilt(pitch.clamp(-1.0, 1.0), roll.clamp(-1.0, 1.0));
  });
}

// File: lib/services/lbs_service.dart
final meters = Geolocator.distanceBetween(pos.latitude, pos.longitude, malioboroLat, malioboroLng);
final distanceKm = double.parse((meters / 1000.0).toStringAsFixed(2));
final cityName = await _reverseGeocode(pos.latitude, pos.longitude);
return DeviceLocationInfo(distanceKm: distanceKm, cityName: cityName, isAuraZone: distanceKm <= 1.5);
```
**Penjelasan Singkat:** `SensorService` membaca `accelerometerEventStream` untuk fitur kocok kartu dan `gyroscopeEventStream` untuk sudut kemiringan 3D. Sementara `LbsService` membaca koordinat GPS aktual, menghitung jarak Haversine menuju Sanctuary Malioboro (`isAuraZone <= 1.5 km`), dan memanggil Nominatim untuk nama kota.

### Frontend: Transformasi 3D Kartu & Peta Sanctuary (`home_screen.dart` & `mystic_hub_screen.dart`)
```dart
// File: lib/views/home/home_screen.dart
Transform(
  transform: Matrix4.identity()..setEntry(3, 2, 0.001)..rotateX(_tiltPitch * 0.25)..rotateY(_tiltRoll * 0.25),
  alignment: Alignment.center,
  child: GestureDetector(
    onPanUpdate: (details) => setState(() {
      _tiltRoll = (_tiltRoll + details.delta.dx * 0.015).clamp(-1.2, 1.2);
      _tiltPitch = (_tiltPitch - details.delta.dy * 0.015).clamp(-1.2, 1.2);
    }),
    child: Container(/* Kartu Harian 3D + HUD Telemetri Gyroscope */),
  ),
)
```
**Penjelasan Singkat:** `HomeScreen` memutar kartu harian secara 3D menggunakan `Matrix4` berdasarkan nilai sensor Gyroscope (dengan dukungan gestur geser jari sebagai cadangan), sementara tab *Sanctuary* di `MysticHubScreen` merender peta statis Yandex, nama kota GPS, dan tombol peluncur Google Maps.

---

## 4.13. Modul Profil Pengguna & Evaluasi Saran Kesan Kuliah PAM

### Backend & Model Masukan (`feedback_model.dart`, `db_helper.dart`, `online_cloud_service.dart`)
```dart
// File: lib/models/feedback_model.dart
class CourseFeedbackModel {
  final int? id, userId;
  final String studentName, nim, kesan, saran, submittedAt;
  final int ratingStars;
}

// File: lib/services/online_cloud_service.dart
Future<bool> syncFeedbackToCloud(CourseFeedbackModel feedback) async {
  Connection? conn = await _getConnection();
  if (conn != null) {
    await conn.execute(
      Sql.named('INSERT INTO cloud_course_feedback (student_name, nim, kesan, saran, rating_stars, created_at) VALUES (@name, @nim, @kesan, @saran, @stars, @created)'),
      parameters: {'name': feedback.studentName, 'nim': feedback.nim, 'kesan': feedback.kesan, 'saran': feedback.saran, 'stars': feedback.ratingStars, 'created': feedback.submittedAt},
    );
    await conn.close();
    return true;
  }
  return false;
}
```
**Penjelasan Singkat:** `CourseFeedbackModel` memetakan data evaluasi kuliah mahasiswa, sedangkan `DatabaseHelper` menyimpannya secara lokal ke SQLite dan `OnlineCloudService.syncFeedbackToCloud` menyediakan integrasi sinkronisasi ke PostgreSQL `cloud_course_feedback` (serta fallback REST API JSONPlaceholder).

### Frontend: Halaman Profil Bersih & Form Saran Kesan (`profile_screen.dart` & `course_feedback_screen.dart`)
```dart
// File: lib/views/profile/profile_screen.dart
// Menampilkan Avatar Gender (👨/👩), menu Riwayat Pemesanan (The Destiny Chain), Edit Profil, Switch Biometrik, Saran & Kesan PAM, dan Logout (tanpa widget Blockchain).

// File: lib/views/feedback/course_feedback_screen.dart
Future<void> _submitFeedback() async {
  if (!_formKey.currentState!.validate()) return;
  final feedback = CourseFeedbackModel(
    userId: AuthService.instance.currentUser?.id,
    studentName: _nameController.text.trim(), nim: _nimController.text.trim(),
    kesan: _kesanController.text.trim(), saran: _saranController.text.trim(), ratingStars: _selectedRating,
  );
  await DatabaseHelper.instance.insertFeedback(feedback);
  OnlineCloudService.instance.syncFeedbackToCloud(feedback);
  _loadFeedbackHistory();
}
```
**Penjelasan Singkat:** `ProfileScreen` berfokus pada manajemen identitas, pengaturan sidik jari, navigasi ke *OrderHistoryScreen*, serta akses ke `CourseFeedbackScreen`. Halaman masukan menyediakan rating 1–5 bintang, menyimpannya ke SQLite lokal sekaligus menyinkronkan ke PostgreSQL cloud (`syncFeedbackToCloud`), serta menyediakan tab *Semua Masukan* dan *Masukan Saya* (dengan tombol hapus).

---

## 4.14. Daftar Pemanggilan API, Web Service, Operasi CRUD & State Management Lengkap

### A. Daftar Endpoint API & Web Service Aktif
| No | Layanan | URL Endpoint | File |
| :-: | :--- | :--- | :--- |
| 1 | **Katalog 78 Kartu Tarot** | `https://tarostarot.com/tarot-card-data/tarot-cards.json` | `lib/services/tarot_api_service.dart` |
| 2 | **Google Gemini LLM (AI Chat & Soul Insight)** | `https://generativelanguage.googleapis.com/v1beta/models/gemini-1.5-flash:generateContent` | `lib/services/ai_service.dart` |
| 3 | **OpenStreetMap Nominatim (Reverse Geocoding)** | `https://nominatim.openstreetmap.org/reverse?format=json&lat={lat}&lon={lng}` | `lib/services/lbs_service.dart` |
| 4 | **Yandex Static Maps (Pratinjau Peta)** | `https://static-maps.yandex.ru/1.x/?ll=110.3658,-7.7928&z=15&l=map&size=650,300` | `lib/views/games/mystic_hub_screen.dart` |
| 5 | **Google Maps Directions Launcher** | `https://www.google.com/maps/dir/?api=1&destination=-7.792849,110.365851` | `lib/services/lbs_service.dart` |
| 6 | **REST API Cloud Fallback** | `https://jsonplaceholder.typicode.com/posts` & `https://httpbin.org/post` | `lib/services/online_cloud_service.dart` |

### B. Ringkasan Operasi CRUD (SQLite Lokal & PostgreSQL Cloud)
```dart
// CREATE (SQLite): db.insert('bookings', booking.toMap(), conflictAlgorithm: ConflictAlgorithm.replace)
// READ   (SQLite): db.query('bookings', where: 'user_id = ?', whereArgs: [userId], orderBy: 'created_at DESC')
// UPDATE (SQLite): db.update('users', user.toMap(), where: 'id = ?', whereArgs: [user.id])
// DELETE (SQLite): db.delete('live_reader_chats', where: 'session_date < ?', whereArgs: [_h3CutoffDateStr])

// UPSERT (PostgreSQL): INSERT INTO cloud_bookings (...) VALUES (...) ON CONFLICT (booking_id) DO UPDATE SET payment_status = @status
```
**Penjelasan Singkat:** Seluruh operasi CRUD menggunakan parameter terikat (`whereArgs` di SQLite dan `Sql.named` di PostgreSQL) untuk menjamin keamanan dari *SQL Injection* serta konsistensi status transaksi antar perangkat.

### C. State Management (`ChangeNotifier` & `SharedPreferences`)
```dart
// File: lib/services/auth_service.dart & lib/services/currency_service.dart
class AuthService extends ChangeNotifier { /* notifyListeners() memicu rebuild HomeScreen, ServicesScreen, ProfileScreen & MainNavigationScreen */ }
// SharedPreferences menyimpan token sesi ('arcanova_session_token'), ID pengguna terakhir ('arcanova_session_user_id'), dan check-in harian Soul Insight ('soul_insight_daily_<uid>').
```
**Penjelasan Singkat:** Pola observer `ChangeNotifier` menjaga sinkronisasi otomatis tampilan saat status login atau mata uang berubah, sementara `SharedPreferences` menyimpan token sesi ringan serta penguncian check-in harian *Soul Insight AI*.
