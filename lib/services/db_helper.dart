import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/user_model.dart';
import '../models/booking_model.dart';
import '../models/tarot_card.dart';
import '../constants/tarot_data.dart';
import 'timezone_service.dart';
import 'online_cloud_service.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database?> get database async {
    try {
      if (_database != null) return _database!;
      _database = await _initDB('arcanova_master_v5.db');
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
      version: 1,
      onCreate: _createDB,
      onOpen: (db) async {
        await _ensureReaderAccount(db);
      },
    );
  }

  Future<void> _createDB(Database db, int version) async {
    // 1. Users Table
    await db.execute('''
      CREATE TABLE users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        username TEXT UNIQUE NOT NULL,
        email TEXT UNIQUE NOT NULL,
        password_hash TEXT NOT NULL,
        birth_date TEXT NOT NULL,
        timezone_pref TEXT NOT NULL DEFAULT 'WIB',
        avatar_url TEXT,
        avatar_gender TEXT NOT NULL DEFAULT 'male',
        role TEXT NOT NULL DEFAULT 'client',
        currency_pref TEXT NOT NULL DEFAULT 'IDR',
        created_at TEXT NOT NULL
      )
    ''');

    // 2. Tarot Cards Table
    await db.execute('''
      CREATE TABLE tarot_cards (
        id INTEGER PRIMARY KEY,
        number INTEGER NOT NULL,
        name TEXT NOT NULL,
        arcana_type TEXT NOT NULL,
        element TEXT NOT NULL,
        upright_meaning TEXT NOT NULL,
        reversed_meaning TEXT NOT NULL,
        love_advice TEXT NOT NULL,
        career_advice TEXT NOT NULL,
        keywords TEXT NOT NULL,
        affirmation TEXT NOT NULL,
        symbol TEXT NOT NULL,
        image_path TEXT
      )
    ''');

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
        user_timezone TEXT NOT NULL DEFAULT 'WIB',
        total_price REAL NOT NULL,
        currency_used TEXT NOT NULL DEFAULT 'IDR',
        payment_status TEXT NOT NULL,
        qris_reference TEXT NOT NULL,
        reminder_minutes INTEGER NOT NULL DEFAULT 10,
        reminder_notified INTEGER NOT NULL DEFAULT 0,
        created_at TEXT NOT NULL
      )
    ''');

    // 4. Live Reader Chats (Ephemeral H+3 Purge)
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
          columns: ['session_time_wib', 'sessions_count'],
          where: "session_date = ? AND payment_status NOT IN ('CANCELLED', 'EXPIRED')",
          whereArgs: [date],
        );
        for (final row in maps) {
          final start = row['session_time_wib'] as String;
          final count = (row['sessions_count'] as int?) ?? 1;
          final slots = TimezoneService.instance.getSlotsForSession(start, count);
          occupied.addAll(slots);
        }
      }
    } catch (_) {}

    try {
      final cloudSlots = await OnlineCloudService.instance.fetchBookedSlotsForDate(date);
      for (final slot in cloudSlots) {
        occupied.addAll(TimezoneService.instance.getSlotsForSession(slot, 1));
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

  // --- LIVE READER CHATS ---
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

    OnlineCloudService.instance.sendLiveChatMessage(
      bookingId: bookingId,
      sender: sender,
      message: message,
      sessionDate: sessionDate,
    );

    return res;
  }

  Future<void> syncCloudChats(String bookingId) async {
    try {
      final cloudChats = await OnlineCloudService.instance.fetchLiveChatMessages(bookingId);
      if (cloudChats.isEmpty) return;
      final db = await database;
      if (db == null) return;

      for (final c in cloudChats) {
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
            'session_date': c['session_date'] ?? '',
          });
        }
      }
    } catch (_) {}
  }

  Future<bool> isChatInitiatedByReader(String bookingId) async {
    final count = await getReaderMessageCount(bookingId);
    return count > 0;
  }

  /// Dynamic count of messages sent by the Tarot Reader for a booking.
  Future<int> getReaderMessageCount(String bookingId) async {
    try {
      await syncCloudChats(bookingId);
      final db = await database;
      if (db != null) {
        final result = await db.rawQuery(
          'SELECT COUNT(*) AS cnt FROM live_reader_chats WHERE booking_id = ? AND sender = ?',
          [bookingId, 'reader'],
        );
        if (result.isNotEmpty) {
          return (result.first['cnt'] as int?) ?? 0;
        }
      }
    } catch (_) {}
    return 0;
  }

  Future<List<Map<String, dynamic>>> getReaderChats(String bookingId) async {
    final db = await database;
    if (db == null) return [];
    await cleanupExpiredChatsH3();
    await syncCloudChats(bookingId);

    return await db.query(
      'live_reader_chats',
      where: 'booking_id = ?',
      whereArgs: [bookingId],
      orderBy: 'timestamp ASC',
    );
  }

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

    final cutoffDate = DateTime.now().subtract(const Duration(days: 3));
    final cutoffStr =
        "${cutoffDate.year}-${cutoffDate.month.toString().padLeft(2, '0')}-${cutoffDate.day.toString().padLeft(2, '0')}";

    return await db.delete(
      'live_reader_chats',
      where: 'session_date < ?',
      whereArgs: [cutoffStr],
    );
  }

  // --- TAROT CARD OPERATIONS ---
  Future<void> refreshTarotImages() async {
    try {
      final db = await database;
      if (db == null) return;
      for (var card in TarotDeckData.majorArcanaCards) {
        if (card.imagePath != null && card.imagePath!.isNotEmpty) {
          await db.update(
            'tarot_cards',
            {'image_path': card.imagePath},
            where: 'number = ?',
            whereArgs: [card.number],
          );
        }
      }
    } catch (_) {}
  }

  Future<List<TarotCard>> getAllTarotCards() async {
    try {
      final db = await database;
      if (db == null) return TarotDeckData.majorArcanaCards;
      final maps = await db.query('tarot_cards', orderBy: 'number ASC');
      if (maps.isEmpty) {
        return TarotDeckData.majorArcanaCards;
      }
      return maps.map((e) => TarotCard.fromMap(e)).toList();
    } catch (_) {
      return TarotDeckData.majorArcanaCards;
    }
  }
}
