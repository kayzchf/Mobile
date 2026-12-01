import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/user_model.dart';
import '../models/booking_model.dart';
import '../models/tarot_card.dart';
import '../models/blockchain_block.dart';
import '../models/feedback_model.dart';
import '../constants/tarot_data.dart';
import 'timezone_service.dart';
import 'online_cloud_service.dart';
import 'tarot_api_service.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database?> get database async {
    try {
      if (_database != null) return _database!;
      _database = await _initDB('arcanova_master_v4.db');
      return _database!;
    } catch (_) {
      return null;
    }
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 2,
      onCreate: _createDB,
      onUpgrade: _onUpgradeDB,
      onOpen: (db) async {
        await _ensureReaderAccount(db);
      },
    );
  }

  Future<void> _onUpgradeDB(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute('DROP TABLE IF EXISTS tarot_cards');
      await _createTarotCardsTable(db);
    }
  }

  Future<void> _createTarotCardsTable(Database db) async {
    await db.execute('''
      CREATE TABLE tarot_cards (
        id INTEGER PRIMARY KEY,
        slug TEXT NOT NULL DEFAULT '',
        number INTEGER NOT NULL,
        name TEXT NOT NULL,
        arcana_type TEXT NOT NULL,
        suit TEXT,
        rank TEXT,
        element TEXT NOT NULL,
        upright_meaning TEXT NOT NULL,
        reversed_meaning TEXT NOT NULL,
        yes_no_upright TEXT NOT NULL DEFAULT '',
        yes_no_reversed TEXT NOT NULL DEFAULT '',
        yes_no_summary TEXT NOT NULL DEFAULT '',
        astrology_sign TEXT,
        astrology_planet TEXT,
        astrology_decan TEXT,
        astrology_dates TEXT,
        elemental_dignity TEXT,
        love_advice TEXT NOT NULL,
        career_advice TEXT NOT NULL,
        keywords TEXT NOT NULL,
        affirmation TEXT NOT NULL,
        symbol TEXT NOT NULL,
        image_path TEXT,
        image_url TEXT,
        card_url TEXT
      )
    ''');
  }

  Future<void> _createDB(Database db, int version) async {
    // 1. Users Table (with role and currency_pref)
    await db.execute('''
      CREATE TABLE users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        username TEXT UNIQUE NOT NULL,
        email TEXT UNIQUE NOT NULL,
        password_hash TEXT NOT NULL,
        birth_date TEXT NOT NULL,
        timezone_pref TEXT NOT NULL,
        avatar_url TEXT,
        avatar_gender TEXT NOT NULL DEFAULT 'male',
        role TEXT NOT NULL DEFAULT 'client',
        currency_pref TEXT NOT NULL DEFAULT 'IDR',
        biometric_enabled INTEGER NOT NULL DEFAULT 1,
        created_at TEXT NOT NULL
      )
    ''');

    // 2. Tarot Cards Table
    await _createTarotCardsTable(db);

    // 3. Bookings Table
    await db.execute('''
      CREATE TABLE bookings (
        id TEXT PRIMARY KEY,
        user_id INTEGER NOT NULL,
        service_id INTEGER NOT NULL,
        service_title TEXT NOT NULL,
        duration_minutes INTEGER NOT NULL,
        sessions_count INTEGER NOT NULL,
        session_date TEXT NOT NULL,
        session_time_wib TEXT NOT NULL,
        user_timezone TEXT NOT NULL,
        total_price REAL NOT NULL,
        currency_used TEXT NOT NULL,
        payment_status TEXT NOT NULL,
        qris_reference TEXT NOT NULL,
        reminder_minutes INTEGER NOT NULL DEFAULT 10,
        reminder_notified INTEGER NOT NULL DEFAULT 0,
        created_at TEXT NOT NULL
      )
    ''');

    // 4. Live Reader Chats (WhatsApp Style)
    await db.execute('''
      CREATE TABLE live_reader_chats (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        booking_id TEXT NOT NULL,
        sender TEXT NOT NULL,
        message TEXT NOT NULL,
        timestamp TEXT NOT NULL,
        session_date TEXT NOT NULL
      )
    ''');

    // 5. Blockchain Ledger Table
    await db.execute('''
      CREATE TABLE blockchain_ledger (
        block_index INTEGER PRIMARY KEY,
        timestamp INTEGER NOT NULL,
        session_data TEXT NOT NULL,
        previous_hash TEXT NOT NULL,
        nonce INTEGER NOT NULL,
        hash TEXT NOT NULL
      )
    ''');

    // 6. Course Feedback Table
    await db.execute('''
      CREATE TABLE course_feedback (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER,
        student_name TEXT NOT NULL,
        nim TEXT NOT NULL,
        kesan TEXT NOT NULL,
        saran TEXT NOT NULL,
        rating_stars INTEGER NOT NULL,
        submitted_at TEXT NOT NULL
      )
    ''');

    // Seed Tarot Cards
    final batch = db.batch();
    for (var card in TarotDeckData.majorArcanaCards) {
      batch.insert('tarot_cards', card.toMap());
    }

    // Seed Official Tarot Reader Account
    const salt = "ARCANOVA_COSMIC_SALT_9999_MYSTIC";
    final readerHash = sha256.convert(utf8.encode('readernz:$salt')).toString();

    batch.insert('users', {
      'username': 'arcreader',
      'email': 'arcreader@arcanova.id',
      'password_hash': readerHash,
      'birth_date': '1995-10-24',
      'timezone_pref': 'WIB',
      'avatar_url': '',
      'avatar_gender': 'male',
      'role': 'reader',
      'currency_pref': 'IDR',
      'biometric_enabled': 1,
      'created_at': DateTime.now().toIso8601String(),
    });

    await batch.commit(noResult: true);
  }

  Future<void> _ensureReaderAccount(Database db) async {
    try {
      const salt = "ARCANOVA_COSMIC_SALT_9999_MYSTIC";
      final arcreaderHash = sha256.convert(utf8.encode('readernz:$salt')).toString();

      final existing = await db.query('users', where: 'username = ?', whereArgs: ['arcreader']);
      if (existing.isEmpty) {
        await db.insert('users', {
          'username': 'arcreader',
          'email': 'arcreader@arcanova.id',
          'password_hash': arcreaderHash,
          'birth_date': '1995-10-24',
          'timezone_pref': 'WIB',
          'avatar_url': '',
          'avatar_gender': 'male',
          'role': 'reader',
          'currency_pref': 'IDR',
          'biometric_enabled': 1,
          'created_at': DateTime.now().toIso8601String(),
        });
      } else {
        await db.update(
          'users',
          {
            'password_hash': arcreaderHash,
            'role': 'reader',
          },
          where: 'username = ?',
          whereArgs: ['arcreader'],
        );
      }
    } catch (_) {}
  }

  // --- USER OPERATIONS ---
  Future<int> insertUser(UserModel user) async {
    final db = await database;
    if (db == null) return 1;
    return await db.insert('users', user.toMap());
  }

  Future<UserModel?> getUserByUsernameOrEmail(String identifier) async {
    final db = await database;
    if (db == null) return null;
    final clean = identifier.trim().toLowerCase();
    final maps = await db.query(
      'users',
      where: 'LOWER(username) = ? OR LOWER(email) = ?',
      whereArgs: [clean, clean],
    );
    if (maps.isNotEmpty) {
      return UserModel.fromMap(maps.first);
    }
    return null;
  }

  Future<UserModel?> getUserById(int id) async {
    final db = await database;
    if (db == null) return null;
    final maps = await db.query(
      'users',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (maps.isNotEmpty) {
      return UserModel.fromMap(maps.first);
    }
    return null;
  }

  Future<int> updateUser(UserModel user) async {
    final db = await database;
    if (db == null) return 1;
    return await db.update(
      'users',
      user.toMap(),
      where: 'id = ?',
      whereArgs: [user.id],
    );
  }

  Future<int> deleteUser(int userId) async {
    final db = await database;
    if (db == null) return 1;
    await db.delete('bookings', where: 'user_id = ?', whereArgs: [userId]);
    return await db.delete('users', where: 'id = ?', whereArgs: [userId]);
  }

  Future<int> updateUserBiometric(int userId, bool enabled) async {
    final db = await database;
    if (db == null) return 1;
    return await db.update(
      'users',
      {'biometric_enabled': enabled ? 1 : 0},
      where: 'id = ?',
      whereArgs: [userId],
    );
  }

  // --- BOOKING OPERATIONS ---
  Future<int> insertBooking(BookingModel booking) async {
    final db = await database;
    if (db == null) return 1;
    return await db.insert('bookings', booking.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<List<BookingModel>> getBookingsByUser(int userId) async {
    final db = await database;
    if (db == null) return [];
    final maps = await db.query(
      'bookings',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'created_at DESC',
    );
    return maps.map((e) => BookingModel.fromMap(e)).toList();
  }

  // Alias for backward-compatibility
  Future<List<BookingModel>> getUserBookings(int userId) => getBookingsByUser(userId);

  Future<List<BookingModel>> getAllBookedSessions() async {
    final db = await database;
    if (db == null) return [];
    final maps = await db.query(
      'bookings',
      where: 'payment_status = ?',
      whereArgs: ['CONFIRMED'],
      orderBy: 'session_date ASC, session_time_wib ASC',
    );
    return maps.map((e) => BookingModel.fromMap(e)).toList();
  }

  Future<List<String>> getBookedTimes(String date) async {
    final Set<String> occupied = {};
    try {
      final db = await database;
      if (db != null) {
        final maps = await db.query(
          'bookings',
          columns: ['session_time_wib', 'sessions_count', 'duration_minutes'],
          where: 'session_date = ? AND payment_status != ?',
          whereArgs: [date, 'CANCELLED'],
        );
        for (final row in maps) {
          final start = row['session_time_wib'] as String;
          final count = (row['sessions_count'] as int?) ?? 1;
          final duration = (row['duration_minutes'] as int?) ?? 30;
          final slots = TimezoneService.instance.getSlotsForSession(
            start,
            count,
            durationMinutesPerSession: duration,
          );
          occupied.addAll(slots);
        }
      }
    } catch (_) {}

    // Also include slots from PostgreSQL cloud
    try {
      final cloudBookings = await OnlineCloudService.instance.fetchBookedSlotDetailsForDate(date);
      for (final row in cloudBookings) {
        final start = row['session_time'] as String? ?? '';
        final count = (row['sessions_count'] as int?) ?? 1;
        final duration = (row['duration_minutes'] as int?) ?? 30;
        if (start.isNotEmpty) {
          occupied.addAll(
            TimezoneService.instance.getSlotsForSession(
              start,
              count,
              durationMinutesPerSession: duration,
            ),
          );
        }
      }
    } catch (_) {}

    return occupied.toList();
  }

  Future<int> updateBookingPaymentStatus(String bookingId, String status) async {
    final db = await database;
    if (db == null) return 1;
    return await db.update(
      'bookings',
      {'payment_status': status},
      where: 'id = ?',
      whereArgs: [bookingId],
    );
  }

  // --- LIVE READER CHATS (POV READER & WHATSAPP STYLE) ---
  Future<int> insertReaderChat({
    required String bookingId,
    required String sender,
    required String message,
    required String sessionDate,
  }) async {
    final db = await database;
    int res = 1;
    if (db != null) {
      res = await db.insert('live_reader_chats', {
        'booking_id': bookingId,
        'sender': sender,
        'message': message,
        'timestamp': DateTime.now().toIso8601String(),
        'session_date': sessionDate,
      });
    }

    // Sync to PostgreSQL cloud for real-time emulator <-> physical phone chatting
    OnlineCloudService.instance.sendLiveChatMessage(
      bookingId: bookingId,
      sender: sender,
      message: message,
      sessionDate: sessionDate,
    );

    return res;
  }

  String get _h3CutoffDateStr {
    final cutoffDate = DateTime.now().subtract(const Duration(days: 3));
    return "${cutoffDate.year}-${cutoffDate.month.toString().padLeft(2, '0')}-${cutoffDate.day.toString().padLeft(2, '0')}";
  }

  bool isExpiredH3(String sessionDate) {
    if (sessionDate.trim().isEmpty) return false;
    return sessionDate.compareTo(_h3CutoffDateStr) < 0;
  }

  Future<void> syncCloudChats(String bookingId) async {
    try {
      final cloudChats = await OnlineCloudService.instance.fetchLiveChatMessages(bookingId);
      if (cloudChats.isEmpty) return;
      final db = await database;
      if (db == null) return;

      for (final c in cloudChats) {
        final msgDate = (c['session_date'] as String? ?? '').trim();
        if (msgDate.isNotEmpty && isExpiredH3(msgDate)) continue;

        final exists = await db.query(
          'live_reader_chats',
          where: 'booking_id = ? AND sender = ? AND message = ?',
          whereArgs: [bookingId, c['sender'], c['message']],
          limit: 1,
        );
        if (exists.isEmpty) {
          await db.insert('live_reader_chats', {
            'booking_id': bookingId,
            'sender': c['sender'],
            'message': c['message'],
            'timestamp': c['timestamp'] ?? DateTime.now().toIso8601String(),
            'session_date': msgDate,
          });
        }
      }
    } catch (_) {}
  }

  Future<bool> isChatInitiatedByReader(String bookingId) async {
    try {
      await cleanupExpiredChatsH3();
      await syncCloudChats(bookingId);
      final db = await database;
      if (db != null) {
        final maps = await db.query(
          'live_reader_chats',
          where: 'booking_id = ? AND sender = ?',
          whereArgs: [bookingId, 'reader'],
          limit: 1,
        );
        if (maps.isNotEmpty) return true;
      }
    } catch (_) {}
    return false;
  }

  Future<List<Map<String, dynamic>>> getReaderChats(String bookingId) async {
    final db = await database;
    if (db == null) return [];
    // Auto cleanup chats older than H+3 (3 days)
    await cleanupExpiredChatsH3();
    // Sync any new messages from cloud first
    await syncCloudChats(bookingId);

    return await db.query(
      'live_reader_chats',
      where: 'booking_id = ?',
      whereArgs: [bookingId],
      orderBy: 'timestamp ASC',
    );
  }

  // Get active distinct roomchats for Tarot Reader
  Future<List<Map<String, dynamic>>> getActiveReaderSessions() async {
    final db = await database;
    if (db == null) return [];
    await cleanupExpiredChatsH3();

    return await db.rawQuery('''
      SELECT b.id AS booking_id, b.service_title, b.session_date, b.session_time_wib,
             u.username AS client_name, u.avatar_gender AS client_gender
      FROM bookings b
      LEFT JOIN users u ON b.user_id = u.id
      WHERE b.payment_status = 'CONFIRMED'
      ORDER BY b.session_date DESC, b.session_time_wib DESC
    ''');
  }

  // Retention Policy: H+3 automatic chat deletion
  Future<int> cleanupExpiredChatsH3() async {
    final db = await database;
    if (db == null) return 0;

    return await db.delete(
      'live_reader_chats',
      where: 'session_date < ?',
      whereArgs: [_h3CutoffDateStr],
    );
  }

  // --- TAROT CARD OPERATIONS ---
  Future<List<TarotCard>> syncTarotCardsFromApi({bool forceRefresh = false}) async {
    final cards = await TarotApiService.instance.fetchAllTarotCards(forceRefresh: forceRefresh);
    try {
      final db = await database;
      if (db != null && cards.isNotEmpty) {
        final batch = db.batch();
        batch.delete('tarot_cards');
        for (final card in cards) {
          batch.insert('tarot_cards', card.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
        }
        await batch.commit(noResult: true);
      }
    } catch (_) {}
    return cards;
  }

  Future<void> refreshTarotImages() async {
    try {
      final db = await database;
      if (db == null) return;
      final countResult = await db.rawQuery(
        'SELECT COUNT(*) AS cnt FROM tarot_cards WHERE image_url IS NOT NULL AND image_url != ""',
      );
      final count = Sqflite.firstIntValue(countResult) ?? 0;
      if (count < 78) {
        await syncTarotCardsFromApi();
      }
    } catch (_) {
      await syncTarotCardsFromApi();
    }
  }

  Future<List<TarotCard>> getAllTarotCards({bool forceRefresh = false}) async {
    if (forceRefresh) {
      return await syncTarotCardsFromApi(forceRefresh: true);
    }
    try {
      final db = await database;
      if (db == null) {
        return await TarotApiService.instance.fetchAllTarotCards();
      }
      final maps = await db.query('tarot_cards', orderBy: 'id ASC');
      if (maps.length < 78) {
        return await syncTarotCardsFromApi();
      }
      return maps.map((e) => TarotCard.fromMap(e)).toList();
    } catch (_) {
      return await TarotApiService.instance.fetchAllTarotCards();
    }
  }

  // --- BLOCKCHAIN OPERATIONS ---
  Future<int> insertBlock(BlockchainBlock block) async {
    final db = await database;
    if (db == null) return 1;
    return await db.insert('blockchain_ledger', block.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<List<BlockchainBlock>> getAllBlocks() async {
    final db = await database;
    if (db == null) return [];
    final maps = await db.query('blockchain_ledger', orderBy: 'block_index ASC');
    return maps.map((e) => BlockchainBlock.fromMap(e)).toList();
  }

  // --- FEEDBACK OPERATIONS ---
  Future<int> insertFeedback(CourseFeedbackModel feedback) async {
    final db = await database;
    if (db == null) return 1;
    return await db.insert('course_feedback', feedback.toMap());
  }

  Future<List<CourseFeedbackModel>> getAllFeedback() async {
    final db = await database;
    if (db == null) return [];
    final maps = await db.query('course_feedback', orderBy: 'submitted_at DESC');
    return maps.map((e) => CourseFeedbackModel.fromMap(e)).toList();
  }

  Future<List<CourseFeedbackModel>> getFeedbackByUser(int userId) async {
    final db = await database;
    if (db == null) return [];
    final maps = await db.query(
      'course_feedback',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'submitted_at DESC',
    );
    return maps.map((e) => CourseFeedbackModel.fromMap(e)).toList();
  }

  Future<int> deleteFeedback(int id) async {
    final db = await database;
    if (db == null) return 1;
    return await db.delete(
      'course_feedback',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
