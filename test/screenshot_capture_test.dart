import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:sensors_plus/sensors_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:finalproject/constants/app_colors.dart';
import 'package:finalproject/constants/app_theme.dart';
import 'package:finalproject/constants/tarot_data.dart';
import 'package:finalproject/models/booking_model.dart';
import 'package:finalproject/services/auth_service.dart';
import 'package:finalproject/services/db_helper.dart';
import 'package:finalproject/services/online_cloud_service.dart';

import 'package:finalproject/views/main_navigation.dart';
import 'package:finalproject/views/auth/login_screen.dart';
import 'package:finalproject/views/auth/register_screen.dart';
import 'package:finalproject/views/booking/payment_screen.dart';
import 'package:finalproject/views/booking/session_waiting_screen.dart';
import 'package:finalproject/views/booking/order_history_screen.dart';
import 'package:finalproject/views/live_chat/reader_chat_screen.dart';
import 'package:finalproject/views/reader_portal/reader_portal_screen.dart';

class _MockSensors extends SensorsPlatform {
  @override
  Stream<AccelerometerEvent> accelerometerEventStream({
    Duration samplingPeriod = SensorInterval.normalInterval,
  }) =>
      const Stream.empty();

  @override
  Stream<GyroscopeEvent> gyroscopeEventStream({
    Duration samplingPeriod = SensorInterval.normalInterval,
  }) =>
      const Stream.empty();

  @override
  Stream<UserAccelerometerEvent> userAccelerometerEventStream({
    Duration samplingPeriod = SensorInterval.normalInterval,
  }) =>
      const Stream.empty();

  @override
  Stream<MagnetometerEvent> magnetometerEventStream({
    Duration samplingPeriod = SensorInterval.normalInterval,
  }) =>
      const Stream.empty();
}

Future<void> _loadFontFamily(String family, List<String> paths) async {
  final loader = FontLoader(family);
  for (final path in paths) {
    final file = File(path);
    if (file.existsSync()) {
      final bytes = file.readAsBytesSync();
      loader.addFont(Future.value(ByteData.view(bytes.buffer)));
    }
  }
  await loader.load();
}

Future<void> _loadSingleFont(String family, String path) async {
  final file = File(path);
  if (!file.existsSync()) return;
  final loader = FontLoader(family);
  final bytes = file.readAsBytesSync();
  loader.addFont(Future.value(ByteData.view(bytes.buffer)));
  await loader.load();
}

ThemeData _buildAppTheme() {
  final base = AppTheme.darkTheme;
  TextStyle? withFallback(TextStyle? style, {String? family}) {
    if (style == null) return null;
    return style.copyWith(
      fontFamily: family ?? style.fontFamily,
      fontFamilyFallback: const ['Segoe UI Emoji', 'Poppins', 'Roboto'],
    );
  }

  return base.copyWith(
    textTheme: base.textTheme.copyWith(
      displayLarge: withFallback(base.textTheme.displayLarge, family: 'CinzelDecorative'),
      displayMedium: withFallback(base.textTheme.displayMedium, family: 'CinzelDecorative'),
      displaySmall: withFallback(base.textTheme.displaySmall, family: 'CinzelDecorative'),
      headlineLarge: withFallback(base.textTheme.headlineLarge, family: 'Cinzel'),
      headlineMedium: withFallback(base.textTheme.headlineMedium, family: 'Cinzel'),
      headlineSmall: withFallback(base.textTheme.headlineSmall, family: 'Cinzel'),
      titleLarge: withFallback(base.textTheme.titleLarge, family: 'Cinzel'),
      titleMedium: withFallback(base.textTheme.titleMedium, family: 'Poppins'),
      titleSmall: withFallback(base.textTheme.titleSmall, family: 'Poppins'),
      bodyLarge: withFallback(base.textTheme.bodyLarge, family: 'Poppins'),
      bodyMedium: withFallback(base.textTheme.bodyMedium, family: 'Poppins'),
      bodySmall: withFallback(base.textTheme.bodySmall, family: 'Poppins'),
      labelLarge: withFallback(base.textTheme.labelLarge, family: 'Poppins'),
      labelMedium: withFallback(base.textTheme.labelMedium, family: 'Poppins'),
      labelSmall: withFallback(base.textTheme.labelSmall, family: 'Poppins'),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.neonPurple,
        foregroundColor: Colors.white,
        elevation: 6,
        shadowColor: AppColors.neonPurple.withValues(alpha: 0.5),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        textStyle: const TextStyle(
          fontFamily: 'Poppins',
          fontFamilyFallback: ['Segoe UI Emoji', 'Roboto'],
          fontSize: 15,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.8,
        ),
      ),
    ),
  );
}

Future<void> _settleFrames(WidgetTester tester, {int frames = 16, int stepMs = 40}) async {
  for (int i = 0; i < frames; i++) {
    await tester.pump(Duration(milliseconds: stepMs));
  }
}

Future<void> _waitUntilLoaded(WidgetTester tester, {int maxSteps = 25}) async {
  for (int i = 0; i < maxSteps; i++) {
    if (find.byType(CircularProgressIndicator).evaluate().isEmpty) break;
    await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 100)));
    await tester.pump(const Duration(milliseconds: 80));
  }
}

Future<void> _pumpAndPrecache(
  WidgetTester tester,
  Widget home, {
  int asyncWaitMs = 200,
  bool waitForLoaders = true,
}) async {
  tester.view.physicalSize = const Size(1170, 2532);
  tester.view.devicePixelRatio = 3.0;

  await tester.pumpWidget(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: _buildAppTheme(),
      home: home,
    ),
  );

  await tester.runAsync(() async {
    final BuildContext ctx = tester.element(find.byType(MaterialApp));
    for (final card in TarotDeckData.majorArcanaCards) {
      if (card.imagePath != null && card.imagePath!.isNotEmpty) {
        try {
          await precacheImage(AssetImage(card.imagePath!), ctx);
        } catch (_) {}
      }
    }
    await Future.delayed(Duration(milliseconds: asyncWaitMs));
  });

  await tester.pump(const Duration(milliseconds: 220));
  await tester.pump(const Duration(milliseconds: 220));

  if (waitForLoaders) {
    await _waitUntilLoaded(tester);
  }
}

Future<void> _capture(WidgetTester tester, String fileName) async {
  await expectLater(
    find.byType(MaterialApp),
    matchesGoldenFile('../gambar/screenshots_v2/$fileName'),
  );
}

late int gClientUserId;
late String gTodayStr;
late String gTomorrowStr;
late BookingModel gTodayConfirmedBooking;
late BookingModel gTomorrowBooking;
late BookingModel gPendingQrisBooking;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    GoogleFonts.config.allowRuntimeFetching = false;
    OnlineCloudService.candidateHosts.clear();

    SensorsPlatform.instance = _MockSensors();
    AndroidFlutterLocalNotificationsPlugin.registerWith();

    const notifChannel = MethodChannel('dexterous.com/flutter/local_notifications');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(notifChannel, (call) async => true);

    SharedPreferences.setMockInitialValues({});

    // Isolated SQLite FFI database
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    final tempRoot = Platform.environment['TEMP'] ?? Directory.systemTemp.path;
    final dbDir = Directory('$tempRoot\\arcanova_test_db_v5');
    if (!dbDir.existsSync()) dbDir.createSync(recursive: true);
    final oldDb = File('${dbDir.path}\\arcanova_master_v5.db');
    if (oldDb.existsSync()) oldDb.deleteSync();
    await databaseFactory.setDatabasesPath(dbDir.path);

    // Load cached fonts
    const materialFontsDir = r'C:\Users\HYPE AMD\flutter\bin\cache\artifacts\material_fonts';
    await _loadFontFamily('MaterialIcons', ['$materialFontsDir\\materialicons-regular.otf']);
    await _loadFontFamily('Roboto', [
      '$materialFontsDir\\roboto-regular.ttf',
      '$materialFontsDir\\roboto-medium.ttf',
      '$materialFontsDir\\roboto-bold.ttf',
    ]);
    await _loadFontFamily('Segoe UI Emoji', [r'C:\Windows\Fonts\seguiemj.ttf']);

    final fontsDir = '$tempRoot\\arcanova_fonts';
    final poppinsReg = '$fontsDir\\Poppins-Regular.ttf';
    final poppinsMed = '$fontsDir\\Poppins-Medium.ttf';
    final poppinsSemi = '$fontsDir\\Poppins-SemiBold.ttf';
    final poppinsBold = '$fontsDir\\Poppins-Bold.ttf';
    final cinzelBold = '$fontsDir\\Cinzel-Bold.ttf';
    final cinzelDecReg = '$fontsDir\\CinzelDecorative-Regular.ttf';
    final cinzelDecBold = '$fontsDir\\CinzelDecorative-Bold.ttf';

    await _loadFontFamily('Poppins', [poppinsReg, poppinsMed, poppinsSemi, poppinsBold]);
    await _loadFontFamily('Cinzel', [cinzelBold]);
    await _loadFontFamily('CinzelDecorative', [cinzelDecReg, cinzelDecBold]);

    final gfBindings = <String?, String>{
      GoogleFonts.poppins().fontFamily: poppinsReg,
      GoogleFonts.poppins(fontWeight: FontWeight.w400).fontFamily: poppinsReg,
      GoogleFonts.poppins(fontWeight: FontWeight.w500).fontFamily: poppinsMed,
      GoogleFonts.poppins(fontWeight: FontWeight.w600).fontFamily: poppinsSemi,
      GoogleFonts.poppins(fontWeight: FontWeight.bold).fontFamily: poppinsBold,
      GoogleFonts.cinzel().fontFamily: cinzelBold,
      GoogleFonts.cinzel(fontWeight: FontWeight.w600).fontFamily: cinzelBold,
      GoogleFonts.cinzel(fontWeight: FontWeight.bold).fontFamily: cinzelBold,
      GoogleFonts.cinzelDecorative().fontFamily: cinzelDecReg,
      GoogleFonts.cinzelDecorative(fontWeight: FontWeight.w600).fontFamily: cinzelDecBold,
      GoogleFonts.cinzelDecorative(fontWeight: FontWeight.bold).fontFamily: cinzelDecBold,
    };
    for (final entry in gfBindings.entries) {
      if (entry.key != null) {
        await _loadSingleFont(entry.key!, entry.value);
      }
    }

    // Seed client, bookings & reader-initiated chat
    final regRes = await AuthService.instance.register(
      username: 'rania_safira',
      email: 'rania@arcanova.id',
      password: 'Password123',
      birthDate: '2004-05-15',
      avatarGender: 'female',
    );
    gClientUserId = (regRes['user'])?.id ?? 2;

    final now = DateTime.now();
    final tomorrow = now.add(const Duration(days: 1));
    String fmtDate(DateTime d) =>
        "${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}";

    gTodayStr = fmtDate(now);
    gTomorrowStr = fmtDate(tomorrow);

    gTodayConfirmedBooking = BookingModel(
      id: 'ARC-88241',
      userId: gClientUserId,
      serviceId: 1,
      serviceTitle: 'Love Reading',
      durationMinutes: 30,
      sessionsCount: 1,
      sessionDate: gTodayStr,
      sessionTimeWib: '21:00',
      totalPrice: 175000,
      paymentStatus: 'CONFIRMED',
      qrisReference: 'SANDBOX-QRIS-ARC-88241',
      reminderMinutes: 10,
      createdAt: now.subtract(const Duration(hours: 2)).toIso8601String(),
    );

    gTomorrowBooking = BookingModel(
      id: 'ARC-88249',
      userId: gClientUserId,
      serviceId: 2,
      serviceTitle: 'Career & Finance Reading',
      durationMinutes: 30,
      sessionsCount: 2,
      sessionDate: gTomorrowStr,
      sessionTimeWib: '22:00',
      totalPrice: 300000,
      paymentStatus: 'CONFIRMED',
      qrisReference: 'SANDBOX-QRIS-ARC-88249',
      reminderMinutes: 5,
      createdAt: now.subtract(const Duration(minutes: 40)).toIso8601String(),
    );

    gPendingQrisBooking = BookingModel(
      id: 'ARC-88310',
      userId: gClientUserId,
      serviceId: 4,
      serviceTitle: 'Full Life Reading',
      durationMinutes: 60,
      sessionsCount: 1,
      sessionDate: gTomorrowStr,
      sessionTimeWib: '23:00',
      totalPrice: 300000,
      paymentStatus: 'PENDING_PAYMENT',
      qrisReference: 'SANDBOX-QRIS-ARC-88310',
      reminderMinutes: 10,
    );

    await DatabaseHelper.instance.insertBooking(gTodayConfirmedBooking);
    await DatabaseHelper.instance.insertBooking(gTomorrowBooking);

    await DatabaseHelper.instance.insertReaderChat(
      bookingId: gTodayConfirmedBooking.id,
      sender: 'reader',
      message: 'Halo Rania! Kartu The Lovers sudah terbuka di mejaku. Yuk ceritakan apa yang ingin kamu gali malam ini.',
      sessionDate: gTodayStr,
    );
    await DatabaseHelper.instance.insertReaderChat(
      bookingId: gTodayConfirmedBooking.id,
      sender: 'user',
      message: 'Halo Master Alistair, aku lagi bimbang soal arah hubungan dan rencana setelah lulus kuliah.',
      sessionDate: gTodayStr,
    );
  });

  testWidgets('01 S-09 LoginScreen', (tester) async {
    await _pumpAndPrecache(tester, const LoginScreen());
    await _capture(tester, '01_S09_login.png');
  }, timeout: const Timeout(Duration(seconds: 30)));

  testWidgets('02 S-10 RegisterScreen', (tester) async {
    await _pumpAndPrecache(tester, const RegisterScreen());
    await tester.enterText(find.byType(TextFormField).at(0), 'dimas_prasetyo');
    await tester.enterText(find.byType(TextFormField).at(1), 'dimas@arcanova.id');
    await tester.enterText(find.byType(TextFormField).at(2), 'arcanova123');
    await tester.pump(const Duration(milliseconds: 200));
    await _capture(tester, '02_S10_register.png');
  }, timeout: const Timeout(Duration(seconds: 30)));

  testWidgets('03-04 S-01 S-02 HomeScreen & Spread 3-Kartu', (tester) async {
    await tester.runAsync(() async {
      await AuthService.instance.login(usernameOrEmail: 'rania_safira', password: 'Password123');
    });

    await _pumpAndPrecache(tester, const MainNavigationScreen(), asyncWaitMs: 400);
    await _waitUntilLoaded(tester);
    await _capture(tester, '03_S02_home_beranda.png');

    await tester.tap(find.text('Tarik Spread 3-Kartu'));
    await _settleFrames(tester, frames: 16, stepMs: 40);
    expect(find.text('SPREAD 3-KARTU REFLEKSI'), findsOneWidget);
    await _capture(tester, '04_S02_spread_3_kartu.png');
  }, timeout: const Timeout(Duration(seconds: 40)));

  testWidgets('05-06 S-03 ServicesScreen & Multi-Slot Modal', (tester) async {
    await tester.runAsync(() async {
      await AuthService.instance.login(usernameOrEmail: 'rania_safira', password: 'Password123');
    });

    await _pumpAndPrecache(tester, const MainNavigationScreen(initialIndex: 1), asyncWaitMs: 400);
    await _waitUntilLoaded(tester);
    await _settleFrames(tester, frames: 12, stepMs: 40);
    await _capture(tester, '05_S03_services_catalog.png');

    await tester.tap(find.text('Pesan Sekarang').first);
    await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 350)));
    await _settleFrames(tester, frames: 14, stepMs: 40);
    await _waitUntilLoaded(tester);

    final addIcon = find.byIcon(Icons.add_circle_outline);
    await tester.ensureVisible(addIcon);
    await tester.tap(addIcon);
    await _settleFrames(tester, frames: 6, stepMs: 40);
    await tester.drag(find.byType(SingleChildScrollView).last, const Offset(0, -240));
    await _settleFrames(tester, frames: 6, stepMs: 40);

    final slot2100 = find.text('21:00 WIB').last;
    await tester.ensureVisible(slot2100);
    await tester.tap(slot2100);
    await _settleFrames(tester, frames: 10, stepMs: 40);
    await _capture(tester, '06_S03_booking_modal.png');
  }, timeout: const Timeout(Duration(seconds: 40)));

  testWidgets('07 S-04 PaymentScreen Sandbox QRIS', (tester) async {
    await _pumpAndPrecache(tester, PaymentScreen(booking: gPendingQrisBooking));
    await tester.pump(const Duration(seconds: 1));
    await _capture(tester, '07_S04_payment_qris.png');
  }, timeout: const Timeout(Duration(seconds: 30)));

  testWidgets('08 S-05 SessionWaitingScreen', (tester) async {
    await _pumpAndPrecache(tester, SessionWaitingScreen(booking: gTodayConfirmedBooking), asyncWaitMs: 250);
    await _capture(tester, '08_S05_session_waiting.png');
  }, timeout: const Timeout(Duration(seconds: 30)));

  testWidgets('09 S-07 AiChatScreen', (tester) async {
    await tester.runAsync(() async {
      await AuthService.instance.login(usernameOrEmail: 'rania_safira', password: 'Password123');
    });
    await _pumpAndPrecache(tester, const MainNavigationScreen(initialIndex: 2), asyncWaitMs: 250);
    await _settleFrames(tester, frames: 12, stepMs: 40);

    await tester.tap(find.text('Curhat soal cinta'));
    await _settleFrames(tester, frames: 35, stepMs: 40);
    await _capture(tester, '09_S07_ai_chat.png');
  }, timeout: const Timeout(Duration(seconds: 35)));

  testWidgets('10 S-11 LiveChat Room', (tester) async {
    await tester.runAsync(() async {
      await AuthService.instance.login(usernameOrEmail: 'rania_safira', password: 'Password123');
    });
    await _pumpAndPrecache(tester, ReaderRoomchatScreen(booking: gTodayConfirmedBooking), asyncWaitMs: 350);
    await _settleFrames(tester, frames: 12, stepMs: 40);
    await _capture(tester, '10_S11_live_chat_room.png');
  }, timeout: const Timeout(Duration(seconds: 35)));

  testWidgets('11 S-12 TarotReaderPortalScreen', (tester) async {
    await tester.runAsync(() async {
      await AuthService.instance.loginAsReader();
    });
    await _pumpAndPrecache(tester, const TarotReaderPortalScreen(), asyncWaitMs: 350);
    await tester.tap(find.text('Jadwal Konsultasi'));
    await _settleFrames(tester, frames: 16, stepMs: 40);
    await _waitUntilLoaded(tester);
    await _capture(tester, '11_S12_reader_portal.png');
  }, timeout: const Timeout(Duration(seconds: 35)));

  testWidgets('12 S-06 OrderHistoryScreen', (tester) async {
    await tester.runAsync(() async {
      await AuthService.instance.login(usernameOrEmail: 'rania_safira', password: 'Password123');
    });
    await _pumpAndPrecache(tester, const OrderHistoryScreen(), asyncWaitMs: 300);
    await _settleFrames(tester, frames: 12, stepMs: 40);
    await _capture(tester, '12_S06_order_history.png');
  }, timeout: const Timeout(Duration(seconds: 30)));

  testWidgets('13 S-08 ProfileScreen', (tester) async {
    await tester.runAsync(() async {
      await AuthService.instance.login(usernameOrEmail: 'rania_safira', password: 'Password123');
    });
    await _pumpAndPrecache(tester, const MainNavigationScreen(initialIndex: 3), asyncWaitMs: 250);
    await _settleFrames(tester, frames: 12, stepMs: 40);
    await _capture(tester, '13_S08_profile.png');
  }, timeout: const Timeout(Duration(seconds: 30)));
}
