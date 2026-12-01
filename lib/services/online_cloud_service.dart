import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:postgres/postgres.dart';
import '../models/feedback_model.dart';
import '../models/blockchain_block.dart';
import '../models/booking_model.dart';
import '../models/user_model.dart';

class OnlineCloudService {
  static final OnlineCloudService instance = OnlineCloudService._init();
  OnlineCloudService._init();

  // PostgreSQL Database Configuration
  static const String pgUser = "postgres";
  static const String pgPassword = "kaylaneza";
  static const String pgDatabase = "arcanova_db";
  static const int pgPort = 5432;

  // Candidate hosts for automatic emulator & physical device detection:
  // - 10.0.2.2: Android Emulator pointing to Laptop localhost
  // - 127.0.0.1 / localhost: Physical phone with 'adb reverse tcp:5432 tcp:5432'
  static final List<String> candidateHosts = [
    '10.0.2.2',
    '127.0.0.1',
    'localhost',
  ];

  // REST API Fallback Endpoints
  static const String feedbackCloudEndpoint = "https://jsonplaceholder.typicode.com/posts";
  static const String blockchainCloudEndpoint = "https://httpbin.org/post";

  String? _activeHost;
  bool isPostgresConnected = false;

  // Try connecting to candidate hosts
  Future<Connection?> _getConnection() async {
    if (_activeHost != null) {
      try {
        final conn = await _tryConnectHost(_activeHost!, pgDatabase);
        if (conn != null) return conn;
      } catch (_) {}
    }

    for (final host in candidateHosts) {
      try {
        Connection? conn = await _tryConnectHost(host, pgDatabase);

        // If arcanova_db doesn't exist yet, connect to default 'postgres' database and create it
        if (conn == null) {
          final defaultConn = await _tryConnectHost(host, 'postgres');
          if (defaultConn != null) {
            try {
              await defaultConn.execute('CREATE DATABASE arcanova_db;');
            } catch (_) {}
            await defaultConn.close();
            conn = await _tryConnectHost(host, pgDatabase);
          }
        }

        if (conn != null) {
          _activeHost = host;
          isPostgresConnected = true;
          await _initDatabaseTables(conn);
          return conn;
        }
      } catch (_) {}
    }

    isPostgresConnected = false;
    return null;
  }

  Future<Connection?> _tryConnectHost(String host, String dbName) async {
    try {
      final endpoint = Endpoint(
        host: host,
        port: pgPort,
        database: dbName,
        username: pgUser,
        password: pgPassword,
      );

      final connection = await Connection.open(
        endpoint,
        settings: const ConnectionSettings(
          sslMode: SslMode.disable,
          connectTimeout: Duration(milliseconds: 1500),
        ),
      );
      return connection;
    } catch (_) {
      return null;
    }
  }

  Future<void> _initDatabaseTables(Connection connection) async {
    try {
      await connection.execute('''
        CREATE TABLE IF NOT EXISTS cloud_course_feedback (
          id SERIAL PRIMARY KEY,
          student_name VARCHAR(100) NOT NULL,
          nim VARCHAR(30) NOT NULL,
          kesan TEXT NOT NULL,
          saran TEXT NOT NULL,
          rating_stars INT NOT NULL,
          created_at VARCHAR(50) NOT NULL
        );
      ''');

      await connection.execute('''
        CREATE TABLE IF NOT EXISTS cloud_blockchain_ledger (
          block_index INT PRIMARY KEY,
          hash VARCHAR(64) NOT NULL,
          previous_hash VARCHAR(64) NOT NULL,
          nonce INT NOT NULL,
          session_data TEXT NOT NULL,
          created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
        );
      ''');

      await connection.execute('''
        CREATE TABLE IF NOT EXISTS cloud_bookings (
          booking_id VARCHAR(50) PRIMARY KEY,
          user_id INT NOT NULL,
          service_title VARCHAR(100) NOT NULL,
          session_date VARCHAR(20) NOT NULL,
          session_time VARCHAR(20) NOT NULL,
          sessions_count INT DEFAULT 1,
          duration_minutes INT DEFAULT 30,
          total_price NUMERIC(15, 2) NOT NULL,
          currency VARCHAR(10) NOT NULL,
          payment_status VARCHAR(20) DEFAULT 'CONFIRMED',
          created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
        );
      ''');
      await connection.execute(
        'ALTER TABLE cloud_bookings ADD COLUMN IF NOT EXISTS duration_minutes INT DEFAULT 30;',
      );

      await connection.execute('''
        CREATE TABLE IF NOT EXISTS cloud_users (
          id SERIAL PRIMARY KEY,
          username VARCHAR(100) UNIQUE NOT NULL,
          email VARCHAR(150) UNIQUE NOT NULL,
          password_hash VARCHAR(128) NOT NULL,
          birth_date VARCHAR(20) NOT NULL,
          timezone_pref VARCHAR(30) NOT NULL,
          avatar_url TEXT DEFAULT '',
          avatar_gender VARCHAR(20) DEFAULT 'male',
          role VARCHAR(20) DEFAULT 'client',
          currency_pref VARCHAR(10) DEFAULT 'IDR',
          biometric_enabled INT DEFAULT 1,
          created_at VARCHAR(50) NOT NULL
        );
      ''');

      await connection.execute('''
        CREATE TABLE IF NOT EXISTS cloud_live_reader_chats (
          id SERIAL PRIMARY KEY,
          booking_id VARCHAR(50) NOT NULL,
          sender VARCHAR(20) NOT NULL,
          message TEXT NOT NULL,
          session_date VARCHAR(20) NOT NULL,
          created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
        );
      ''');
    } catch (_) {}
  }

  // 0. Sync Registered / Updated User Account to Online PostgreSQL Database (pgAdmin)
  Future<bool> syncUserToCloud(UserModel user) async {
    Connection? conn;
    try {
      conn = await _getConnection();
      if (conn != null) {
        await conn.execute(
          Sql.named(
            'INSERT INTO cloud_users (username, email, password_hash, birth_date, timezone_pref, avatar_url, avatar_gender, role, currency_pref, biometric_enabled, created_at) '
            'VALUES (@username, @email, @hash, @birth, @tz, @avatar, @gender, @role, @currency, @bio, @created) '
            'ON CONFLICT (username) DO UPDATE SET '
            'email = EXCLUDED.email, password_hash = EXCLUDED.password_hash, birth_date = EXCLUDED.birth_date, '
            'timezone_pref = EXCLUDED.timezone_pref, avatar_gender = EXCLUDED.avatar_gender, '
            'currency_pref = EXCLUDED.currency_pref, biometric_enabled = EXCLUDED.biometric_enabled',
          ),
          parameters: {
            'username': user.username.trim(),
            'email': user.email.trim().toLowerCase(),
            'hash': user.passwordHash,
            'birth': user.birthDate,
            'tz': user.timezonePref,
            'avatar': user.avatarUrl,
            'gender': user.avatarGender,
            'role': user.role,
            'currency': user.currencyPref,
            'bio': user.biometricEnabled ? 1 : 0,
            'created': user.createdAt,
          },
        );
        return true;
      }
    } catch (_) {
    } finally {
      await conn?.close();
    }
    return false;
  }

  Future<UserModel?> fetchUserFromCloud(String identifier) async {
    Connection? conn;
    try {
      conn = await _getConnection();
      if (conn != null) {
        final clean = identifier.trim().toLowerCase();
        final result = await conn.execute(
          Sql.named(
            'SELECT id, username, email, password_hash, birth_date, timezone_pref, avatar_url, avatar_gender, role, currency_pref, biometric_enabled, created_at '
            'FROM cloud_users '
            'WHERE LOWER(username) = @id OR LOWER(email) = @id '
            'LIMIT 1',
          ),
          parameters: {'id': clean},
        );
        if (result.isNotEmpty) {
          final row = result.first;
          return UserModel(
            id: row[0] as int?,
            username: row[1] as String,
            email: row[2] as String,
            passwordHash: row[3] as String,
            birthDate: row[4] as String,
            timezonePref: (row[5] as String?) ?? 'WIB',
            avatarUrl: (row[6] as String?) ?? '',
            avatarGender: (row[7] as String?) ?? 'male',
            role: (row[8] as String?) ?? 'client',
            currencyPref: (row[9] as String?) ?? 'IDR',
            biometricEnabled: ((row[10] as int?) ?? 1) != 0,
            createdAt: row[11]?.toString(),
          );
        }
      }
    } catch (_) {
    } finally {
      await conn?.close();
    }
    return null;
  }

  Future<bool> deleteUserFromCloud(String username) async {
    Connection? conn;
    try {
      conn = await _getConnection();
      if (conn != null) {
        await conn.execute(
          Sql.named('DELETE FROM cloud_users WHERE LOWER(username) = @u'),
          parameters: {'u': username.trim().toLowerCase()},
        );
        return true;
      }
    } catch (_) {
    } finally {
      await conn?.close();
    }
    return false;
  }

  // 1. Sync Course Feedback to Online PostgreSQL Database (pgAdmin)
  Future<bool> syncFeedbackToCloud(CourseFeedbackModel feedback) async {
    Connection? conn;
    try {
      conn = await _getConnection();
      if (conn != null) {
        await conn.execute(
          Sql.named(
            'INSERT INTO cloud_course_feedback (student_name, nim, kesan, saran, rating_stars, created_at) '
            'VALUES (@name, @nim, @kesan, @saran, @stars, @created)',
          ),
          parameters: {
            'name': feedback.studentName,
            'nim': feedback.nim,
            'kesan': feedback.kesan,
            'saran': feedback.saran,
            'stars': feedback.ratingStars,
            'created': feedback.submittedAt,
          },
        );
        return true;
      }
    } catch (_) {
      // Fallback to HTTP REST
    } finally {
      await conn?.close();
    }

    // REST API Web Service Fallback
    try {
      final response = await http.post(
        Uri.parse(feedbackCloudEndpoint),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'table': 'course_feedback_cloud',
          'student_name': feedback.studentName,
          'nim': feedback.nim,
          'kesan': feedback.kesan,
          'saran': feedback.saran,
          'rating_stars': feedback.ratingStars,
          'timestamp': feedback.submittedAt,
        }),
      ).timeout(const Duration(seconds: 4));

      return response.statusCode == 201 || response.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  // 2. Sync Blockchain Block Hash to Online PostgreSQL Database (pgAdmin)
  Future<bool> syncBlockToCloud(BlockchainBlock block) async {
    Connection? conn;
    try {
      conn = await _getConnection();
      if (conn != null) {
        await conn.execute(
          Sql.named(
            'INSERT INTO cloud_blockchain_ledger (block_index, hash, previous_hash, nonce, session_data) '
            'VALUES (@index, @hash, @prev, @nonce, @data) '
            'ON CONFLICT (block_index) DO NOTHING',
          ),
          parameters: {
            'index': block.index,
            'hash': block.hash,
            'prev': block.previousHash,
            'nonce': block.nonce,
            'data': jsonEncode(block.sessionData),
          },
        );
        return true;
      }
    } catch (_) {
      // Fallback
    } finally {
      await conn?.close();
    }

    // REST API Fallback
    try {
      final response = await http.post(
        Uri.parse(blockchainCloudEndpoint),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'table': 'arcanova_blockchain_cloud',
          'block_index': block.index,
          'hash': block.hash,
          'previous_hash': block.previousHash,
          'nonce': block.nonce,
          'session_data': block.sessionData,
        }),
      ).timeout(const Duration(seconds: 4));

      return response.statusCode == 200 || response.statusCode == 201;
    } catch (_) {
      return false;
    }
  }

  // 3. Sync Booking Confirmation to Online PostgreSQL Database (pgAdmin)
  Future<bool> syncBookingToCloud(BookingModel booking) async {
    Connection? conn;
    try {
      conn = await _getConnection();
      if (conn != null) {
        await conn.execute(
          Sql.named(
            'INSERT INTO cloud_bookings (booking_id, user_id, service_title, session_date, session_time, sessions_count, duration_minutes, total_price, currency, payment_status) '
            'VALUES (@id, @uid, @service, @date, @time, @count, @duration, @price, @currency, @status) '
            'ON CONFLICT (booking_id) DO UPDATE SET payment_status = @status',
          ),
          parameters: {
            'id': booking.id,
            'uid': booking.userId,
            'service': booking.serviceTitle,
            'date': booking.sessionDate,
            'time': booking.sessionTimeWib,
            'count': booking.sessionsCount,
            'duration': booking.durationMinutes,
            'price': booking.totalPrice,
            'currency': booking.currencyUsed,
            'status': booking.paymentStatus,
          },
        );
        return true;
      }
    } catch (_) {
      // Fallback
    } finally {
      await conn?.close();
    }

    // REST API Fallback
    try {
      final response = await http.post(
        Uri.parse(blockchainCloudEndpoint),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'table': 'arcanova_bookings_cloud',
          'booking_id': booking.id,
          'service': booking.serviceTitle,
          'session_date': booking.sessionDate,
          'session_time_wib': booking.sessionTimeWib,
          'sessions_count': booking.sessionsCount,
          'status': booking.paymentStatus,
          'total_price': booking.totalPrice,
          'currency': booking.currencyUsed,
        }),
      ).timeout(const Duration(seconds: 4));

      return response.statusCode == 200 || response.statusCode == 201;
    } catch (_) {
      return false;
    }
  }

  // 4. Real-time Live Chat Synchronizer (Emulator <-> Physical Phone via PostgreSQL)
  Future<bool> sendLiveChatMessage({
    required String bookingId,
    required String sender,
    required String message,
    required String sessionDate,
  }) async {
    Connection? conn;
    try {
      conn = await _getConnection();
      if (conn != null) {
        await conn.execute(
          Sql.named(
            'INSERT INTO cloud_live_reader_chats (booking_id, sender, message, session_date) '
            'VALUES (@bid, @sender, @msg, @sdate)',
          ),
          parameters: {
            'bid': bookingId,
            'sender': sender,
            'msg': message,
            'sdate': sessionDate,
          },
        );
        return true;
      }
    } catch (_) {
    } finally {
      await conn?.close();
    }
    return false;
  }

  Future<List<Map<String, dynamic>>> fetchLiveChatMessages(String bookingId) async {
    Connection? conn;
    try {
      conn = await _getConnection();
      if (conn != null) {
        final result = await conn.execute(
          Sql.named(
            'SELECT booking_id, sender, message, session_date, created_at '
            'FROM cloud_live_reader_chats '
            'WHERE booking_id = @bid '
            'ORDER BY id ASC',
          ),
          parameters: {'bid': bookingId},
        );
        final list = <Map<String, dynamic>>[];
        for (final row in result) {
          list.add({
            'booking_id': row[0],
            'sender': row[1],
            'message': row[2],
            'session_date': row[3],
            'timestamp': row[4]?.toString() ?? DateTime.now().toIso8601String(),
          });
        }
        return list;
      }
    } catch (_) {
    } finally {
      await conn?.close();
    }
    return [];
  }

  // 5. Fetch Booked Slots from Cloud to Prevent Redundancy Across Devices
  Future<List<Map<String, dynamic>>> fetchBookedSlotDetailsForDate(String date) async {
    Connection? conn;
    try {
      conn = await _getConnection();
      if (conn != null) {
        final result = await conn.execute(
          Sql.named(
            'SELECT session_time, sessions_count, COALESCE(duration_minutes, 30) '
            'FROM cloud_bookings '
            'WHERE session_date = @sdate AND payment_status != \'CANCELLED\'',
          ),
          parameters: {'sdate': date},
        );
        final bookedSlots = <Map<String, dynamic>>[];
        for (final row in result) {
          final start = row[0] as String?;
          final count = (row[1] as int?) ?? 1;
          final duration = (row[2] as int?) ?? 30;
          if (start != null) {
            bookedSlots.add({
              'session_time': start,
              'sessions_count': count,
              'duration_minutes': duration,
            });
          }
        }
        return bookedSlots;
      }
    } catch (_) {
    } finally {
      await conn?.close();
    }
    return [];
  }

  Future<List<String>> fetchBookedSlotsForDate(String date) async {
    final details = await fetchBookedSlotDetailsForDate(date);
    return details
        .map((e) => e['session_time'] as String?)
        .whereType<String>()
        .toList();
  }

  // Diagnostic Test for Presentation
  Future<Map<String, dynamic>> testConnection() async {
    Connection? conn;
    try {
      conn = await _getConnection();
      if (conn != null) {
        return {
          'success': true,
          'host': _activeHost,
          'database': pgDatabase,
          'user': pgUser,
          'message': 'Terhubung ke PostgreSQL Laptop (pgAdmin) via $_activeHost',
        };
      }
    } catch (e) {
      return {'success': false, 'message': 'Gagal: $e'};
    } finally {
      await conn?.close();
    }
    return {'success': false, 'message': 'PostgreSQL offline, menggunakan Cloud Fallback'};
  }
}
