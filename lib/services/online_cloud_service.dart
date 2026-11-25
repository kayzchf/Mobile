import 'package:postgres/postgres.dart';
import '../models/booking_model.dart';

class OnlineCloudService {
  static final OnlineCloudService instance = OnlineCloudService._init();
  OnlineCloudService._init();

  // PostgreSQL Database Configuration (jaringan lokal)
  static const String pgUser = "postgres";
  static const String pgPassword = "kaylaneza";
  static const String pgDatabase = "arcanova_db";
  static const int pgPort = 5432;

  static final List<String> candidateHosts = [
    '10.0.2.2',
    '127.0.0.1',
    'localhost',
  ];

  String? _activeHost;
  bool isPostgresConnected = false;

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

      return await Connection.open(
        endpoint,
        settings: const ConnectionSettings(
          sslMode: SslMode.disable,
          connectTimeout: Duration(milliseconds: 1500),
        ),
      );
    } catch (_) {
      return null;
    }
  }

  Future<void> _initDatabaseTables(Connection connection) async {
    try {
      await connection.execute('''
        CREATE TABLE IF NOT EXISTS cloud_bookings (
          booking_id VARCHAR(50) PRIMARY KEY,
          user_id INT NOT NULL,
          service_title VARCHAR(100) NOT NULL,
          session_date VARCHAR(20) NOT NULL,
          session_time VARCHAR(20) NOT NULL,
          sessions_count INT DEFAULT 1,
          total_price NUMERIC(15, 2) NOT NULL,
          currency VARCHAR(10) NOT NULL DEFAULT 'IDR',
          payment_status VARCHAR(20) DEFAULT 'CONFIRMED',
          created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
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

  /// Sync Booking Confirmation to PostgreSQL Database
  Future<bool> syncBookingToCloud(BookingModel booking) async {
    Connection? conn;
    try {
      conn = await _getConnection();
      if (conn != null) {
        await conn.execute(
          Sql.named(
            'INSERT INTO cloud_bookings (booking_id, user_id, service_title, session_date, session_time, sessions_count, total_price, currency, payment_status) '
            'VALUES (@id, @uid, @service, @date, @time, @count, @price, @currency, @status) '
            'ON CONFLICT (booking_id) DO UPDATE SET payment_status = @status',
          ),
          parameters: {
            'id': booking.id,
            'uid': booking.userId,
            'service': booking.serviceTitle,
            'date': booking.sessionDate,
            'time': booking.sessionTimeWib,
            'count': booking.sessionsCount,
            'price': booking.totalPrice,
            'currency': 'IDR',
            'status': booking.paymentStatus,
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

  /// Real-time Live Chat Synchronizer via PostgreSQL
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

  /// Fetch Booked Slots from PostgreSQL to prevent slot collisions across devices
  Future<List<String>> fetchBookedSlotsForDate(String date) async {
    Connection? conn;
    try {
      conn = await _getConnection();
      if (conn != null) {
        final result = await conn.execute(
          Sql.named(
            'SELECT session_time, sessions_count '
            'FROM cloud_bookings '
            "WHERE session_date = @sdate AND payment_status NOT IN ('CANCELLED', 'EXPIRED')",
          ),
          parameters: {'sdate': date},
        );
        final bookedSlots = <String>[];
        for (final row in result) {
          final start = row[0] as String?;
          if (start != null) {
            bookedSlots.add(start);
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
          'message': 'Terhubung ke PostgreSQL lokal via $_activeHost',
        };
      }
    } catch (e) {
      return {'success': false, 'message': 'Gagal: $e'};
    } finally {
      await conn?.close();
    }
    return {'success': false, 'message': 'PostgreSQL offline, menggunakan penyimpanan SQLite lokal'};
  }
}
