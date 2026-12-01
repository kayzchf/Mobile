import 'package:flutter_test/flutter_test.dart';
import 'package:finalproject/models/blockchain_block.dart';
import 'package:finalproject/models/booking_model.dart';
import 'package:finalproject/models/feedback_model.dart';
import 'package:finalproject/models/user_model.dart';
import 'package:finalproject/services/ai_service.dart';
import 'package:finalproject/services/auth_service.dart';
import 'package:finalproject/services/currency_service.dart';
import 'package:finalproject/services/tarot_api_service.dart';
import 'package:finalproject/services/timezone_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Arcanova Core Rubric Verification Tests', () {
    test('AuthService hashes password with SHA-256 + salt and UserModel detects role & zodiac', () {
      final hash1 = AuthService.instance.hashPassword('readernz');
      final hash2 = AuthService.instance.hashPassword('readernz');
      final otherHash = AuthService.instance.hashPassword('different');

      expect(hash1.length, 64); // SHA-256 hex length
      expect(hash1, hash2);
      expect(hash1, isNot('readernz'));
      expect(hash1, isNot(otherHash));

      final reader = UserModel(
        username: 'arcreader',
        email: 'arcreader@arcanova.id',
        passwordHash: hash1,
        birthDate: '1995-10-24',
        timezonePref: 'WIB',
        role: 'reader',
      );
      expect(reader.isReader, isTrue);
      expect(reader.avatarEmoji, '🧙‍♂️');
      expect(reader.zodiacSign, contains('Scorpio'));

      final client = UserModel(
        username: 'kayla',
        email: 'kayla@mail.com',
        passwordHash: otherHash,
        birthDate: '2004-06-15',
        timezonePref: 'WIB',
        avatarGender: 'female',
      );
      expect(client.isReader, isFalse);
      expect(client.avatarEmoji, '👩');
      expect(client.zodiacSign, contains('Gemini'));
    });

    test('TimezoneService converts WIB to WITA, WIT, and London (GMT) accurately', () {
      final zones = TimezoneService.instance.getAllZoneTimes('21:00');
      expect(zones['WIB'], '21:00 WIB');
      expect(zones['WITA'], '22:00 WITA');
      expect(zones['WIT'], '23:00 WIT');
      expect(zones['London'], '14:00 London (GMT)');
    });

    test('CurrencyService converts between IDR, USD, and GBP and syncs with timezone', () {
      CurrencyService.instance.syncWithTimezone('WIB');
      expect(CurrencyService.instance.currencyCode, 'IDR');
      expect(CurrencyService.instance.formatPrice(156000), contains('Rp'));

      CurrencyService.instance.syncWithTimezone(
        'London (GMT)',
        preferredInternationalCurrency: CurrencyType.usd,
      );
      expect(CurrencyService.instance.currencyCode, 'USD');
      expect(CurrencyService.instance.convertFromIdr(15600), 1.0);
      expect(CurrencyService.instance.formatPrice(15600), '\$ 1.00');

      CurrencyService.instance.setCurrency(CurrencyType.gbp);
      expect(CurrencyService.instance.currencyCode, 'GBP');
      expect(CurrencyService.instance.convertFromIdr(19650), 1.0);
      expect(CurrencyService.instance.formatPrice(19650), '£ 1.00');

      // Reset to IDR
      CurrencyService.instance.syncWithTimezone('WIB');
    });

    test('TarotApiService provides 78 cards across all 5 dashboard filter categories', () async {
      final cards = await TarotApiService.instance.fetchAllTarotCards();
      expect(cards.length, 78);

      final wands = cards.where((c) => c.categoryLabel == 'Wands').toList();
      final cups = cards.where((c) => c.categoryLabel == 'Cups').toList();
      final swords = cards.where((c) => c.categoryLabel == 'Swords').toList();
      final pentacles = cards.where((c) => c.categoryLabel == 'Pentacles').toList();
      final major = cards.where((c) => c.categoryLabel == 'Major Arcana').toList();

      expect(major.length, 22);
      expect(wands.length, 14);
      expect(cups.length, 14);
      expect(swords.length, 14);
      expect(pentacles.length, 14);
    });

    test('AiTarotService enforces life/tarot scope guardrail and generates empathetic replies', () async {
      final inScope = await AiTarotService.instance.consultArcanova(
        userMessage: 'Aku lagi capek tugas kuliah PAM dan overthinking',
        userZodiac: 'Gemini',
      );
      expect(inScope.toLowerCase(), isNot(contains('di luar ruang konsultasi')));
      expect(inScope.trim(), isNotEmpty);

      final outOfScope = await AiTarotService.instance.consultArcanova(
        userMessage: 'Tolong buatkan coding python select * database query',
      );
      expect(outOfScope, contains('di luar ruang konsultasi jiwa Arcanova'));
    });

    test('BlockchainBlock mines valid Proof-of-Work hash and detects data tampering', () {
      final genesis = BlockchainBlock.mineBlock(
        index: 0,
        sessionData: {'event': 'GENESIS'},
        previousHash: '0000000000000000000000000000000000000000000000000000000000000000',
        difficulty: 2,
      );
      expect(genesis.hash.startsWith('00'), isTrue);

      final block1 = BlockchainBlock.mineBlock(
        index: 1,
        sessionData: {'booking_id': 'ARC-1001', 'service_title': 'Love Reading'},
        previousHash: genesis.hash,
        difficulty: 2,
      );
      expect(block1.previousHash, genesis.hash);
      expect(block1.hash.startsWith('00'), isTrue);

      final recalculated = BlockchainBlock.calculateHash(
        index: block1.index,
        timestamp: block1.timestamp,
        sessionData: block1.sessionData,
        previousHash: block1.previousHash,
        nonce: block1.nonce,
      );
      expect(recalculated, block1.hash);

      final tamperedHash = BlockchainBlock.calculateHash(
        index: block1.index,
        timestamp: block1.timestamp,
        sessionData: {'booking_id': 'ARC-1001', 'service_title': 'TAMPERED'},
        previousHash: block1.previousHash,
        nonce: block1.nonce,
      );
      expect(tamperedHash, isNot(block1.hash));
    });

    test('BookingModel and CourseFeedbackModel serialize cleanly to and from Map', () {
      final booking = BookingModel(
        id: 'ARC-9999',
        userId: 1,
        serviceId: 4,
        serviceTitle: 'Full Life Reading',
        durationMinutes: 60,
        sessionsCount: 1,
        sessionDate: '2026-12-01',
        sessionTimeWib: '21:00',
        userTimezone: 'WIB',
        totalPrice: 300000,
        currencyUsed: 'IDR',
        paymentStatus: 'CONFIRMED',
        qrisReference: 'QRIS-TEST',
      );
      final restoredBooking = BookingModel.fromMap(booking.toMap());
      expect(restoredBooking.id, 'ARC-9999');
      expect(restoredBooking.serviceTitle, 'Full Life Reading');
      expect(restoredBooking.paymentStatus, 'CONFIRMED');

      final feedback = CourseFeedbackModel(
        id: 10,
        userId: 1,
        studentName: 'Kayla',
        nim: '124240087',
        kesan: 'Sangat menantang',
        saran: 'Mantap',
        ratingStars: 5,
      );
      final restoredFb = CourseFeedbackModel.fromMap(feedback.toMap());
      expect(restoredFb.studentName, 'Kayla');
      expect(restoredFb.ratingStars, 5);
    });
  });
}
