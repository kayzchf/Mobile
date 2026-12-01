import 'package:flutter_test/flutter_test.dart';
import 'package:finalproject/services/ai_service.dart';
import 'package:finalproject/services/tarot_api_service.dart';
import 'package:finalproject/services/timezone_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('TarotApiService loads full 78 tarot cards with suits and details', () async {
    final cards = await TarotApiService.instance.fetchAllTarotCards(forceRefresh: true);
    expect(cards.length, 78);

    expect(cards.where((c) => c.categoryLabel == 'Major Arcana').length, 22);
    expect(cards.where((c) => c.categoryLabel == 'Wands').length, 14);
    expect(cards.where((c) => c.categoryLabel == 'Cups').length, 14);
    expect(cards.where((c) => c.categoryLabel == 'Swords').length, 14);
    expect(cards.where((c) => c.categoryLabel == 'Pentacles').length, 14);

    final fool = cards.firstWhere((c) => c.name == 'The Fool');
    expect(fool.imageUrl, isNotNull);
    expect(fool.uprightMeaning, isNotEmpty);
    expect(fool.reversedMeaning, isNotEmpty);
    expect(fool.yesNoSummary, isNotEmpty);
  });

  test('AiTarotService generateSoulInsight produces tailored recommendations', () async {
    final result = await AiTarotService.instance.generateSoulInsight(
      mood: 'Lelah',
      story: 'Hari ini capek banget ngerjain tugas kuliah dan deadline.',
    );

    expect(result.mood, 'Lelah');
    expect(result.insightMessage, isNotEmpty);
    expect(result.clothingRecommendation, isNotEmpty);
    expect(result.foodRecommendation, isNotEmpty);
    expect(result.activityRecommendation, isNotEmpty);
    expect(result.affirmation, isNotEmpty);
  });

  test('TimezoneService handles 2 sessions, missed slots, and Full Life Reading 60-min blocking', () {
    final today = DateTime(2026, 11, 29, 22, 0);
    final tomorrow = DateTime(2026, 11, 30);
    final earlyMorning = DateTime(2026, 11, 29, 1, 15);

    // Sesi 1 (00:00-03:00) hidden during daytime/night after 03:00 on today, shown before 03:00 or tomorrow
    expect(TimezoneService.instance.shouldShowSession1ForDate(today, today), isFalse);
    expect(TimezoneService.instance.shouldShowSession1ForDate(today, earlyMorning), isTrue);
    expect(TimezoneService.instance.shouldShowSession1ForDate(tomorrow, today), isTrue);

    // At 22:00 today, 21:00 and 21:30 are missed (Terlewat); 22:30 is available; tomorrow none are missed
    expect(TimezoneService.instance.isSlotMissed('21:00', today, today), isTrue);
    expect(TimezoneService.instance.isSlotMissed('21:30', today, today), isTrue);
    expect(TimezoneService.instance.isSlotMissed('22:30', today, today), isFalse);
    expect(TimezoneService.instance.isSlotMissed('21:00', tomorrow, today), isFalse);

    // Full Life Reading (60 min) x 1 session blocks 2 consecutive 30-min slots
    final fullLife1 = TimezoneService.instance.getSlotsForSession(
      '21:00',
      1,
      durationMinutesPerSession: 60,
    );
    expect(fullLife1, ['21:00', '21:30']);

    // At 23:30 in Sesi 2, 60 min cannot fit (only 1 slot left before 00:00)
    final fullLifeOverflow = TimezoneService.instance.getSlotsForSession(
      '23:30',
      1,
      durationMinutesPerSession: 60,
    );
    expect(fullLifeOverflow, ['23:30']);
    expect(TimezoneService.calculateBlocksNeeded(60, 1), 2);
  });
}
