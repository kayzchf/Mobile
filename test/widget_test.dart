import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:finalproject/models/booking_model.dart';
import 'package:finalproject/services/ai_service.dart';
import 'package:finalproject/services/timezone_service.dart';
import 'package:finalproject/views/booking/payment_screen.dart';
import 'package:finalproject/views/main_navigation.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('Core Business Logic (Fase 1 Verification)', () {
    test('formatIdr formats Indonesian Rupiah cleanly', () {
      expect(formatIdr(150000), 'Rp 150.000');
      expect(formatIdr(175000), 'Rp 175.000');
      expect(formatIdr(300000), 'Rp 300.000');
      expect(formatIdr(1250000), 'Rp 1.250.000');
    });

    test('TimezoneService operational hours match 21:00 - 03:00 WIB', () {
      final tz = TimezoneService.instance;
      // 21:30 WIB = 14:30 UTC
      expect(tz.isOperationalHoursWib(DateTime.utc(2026, 11, 25, 14, 30)), isTrue);
      // 01:00 WIB = 18:00 UTC previous day
      expect(tz.isOperationalHoursWib(DateTime.utc(2026, 11, 25, 18, 0)), isTrue);
      // 02:59 WIB = 19:59 UTC
      expect(tz.isOperationalHoursWib(DateTime.utc(2026, 11, 25, 19, 59)), isTrue);
      // 03:00 WIB = 20:00 UTC -> closed
      expect(tz.isOperationalHoursWib(DateTime.utc(2026, 11, 25, 20, 0)), isFalse);
      // 14:00 WIB = 07:00 UTC -> closed (old 09-18 bug fixed!)
      expect(tz.isOperationalHoursWib(DateTime.utc(2026, 11, 25, 7, 0)), isFalse);
    });

    test('Sequential Auto-Blocking returns consecutive night slots & range', () {
      final tz = TimezoneService.instance;
      expect(tz.getSlotsForSession('21:00', 3), ['21:00', '21:30', '22:00']);
      expect(tz.getSlotsForSession('02:30', 3), ['02:30', '03:00']); // overflows 3 slots
      expect(
        tz.calculateTimeRangeWib(
          startWib: '23:00',
          durationMinutesPerSession: 30,
          sessionsCount: 3,
        ),
        '23:00 - 00:30 WIB',
      );
    });

    test('AI Topical Guardrails reject out-of-scope topics politely', () async {
      final res = await AiTarotService.instance.consultArcanova(
        userMessage: 'Tolong bantu coding flutter dan hitung rumus aljabar',
      );
      expect(res.contains('di luar ruang konsultasi'), isTrue);
    });
  });

  group('Refactored UI Widgets', () {
    testWidgets('MainNavigationScreen displays exactly 4 focused tabs (no Eksplorasi)', (tester) async {
      await tester.pumpWidget(const MaterialApp(home: MainNavigationScreen()));
      await tester.pump(const Duration(milliseconds: 200));

      expect(find.text('Beranda'), findsOneWidget);
      expect(find.text('Layanan'), findsOneWidget);
      expect(find.text('AI Chat'), findsOneWidget);
      expect(find.text('Profil'), findsOneWidget);
      expect(find.text('Eksplorasi'), findsNothing);
    });

    testWidgets('PaymentScreen locks confirmation and shows EXPIRED when countdown reaches 0', (tester) async {
      final booking = BookingModel(
        id: 'ARC-99901',
        userId: 1,
        serviceId: 1,
        serviceTitle: 'Love Reading',
        durationMinutes: 30,
        sessionsCount: 1,
        sessionDate: '2026-11-26',
        sessionTimeWib: '21:00',
        totalPrice: 175000,
        qrisReference: 'SANDBOX-QRIS-ARC-99901',
      );

      await tester.pumpWidget(
        MaterialApp(
          home: PaymentScreen(booking: booking, initialCountdownSeconds: 0),
        ),
      );
      await tester.pump();

      expect(find.text('Status: EXPIRED'), findsOneWidget);
      expect(find.text('Buat Tagihan Ulang'), findsOneWidget);
      expect(find.text('Konfirmasi Simulasi Pembayaran'), findsNothing);
    });
  });
}
