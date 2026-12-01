import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;
import 'package:http/http.dart' as http;
import '../constants/tarot_data.dart';
import '../models/tarot_card.dart';

class TarotApiService {
  static final TarotApiService instance = TarotApiService._init();
  TarotApiService._init();

  static const String tarotApiUrl = 'https://tarostarot.com/tarot-card-data/tarot-cards.json';
  static const String bundledAssetPath = 'assets/data/tarot_cards.json';

  List<TarotCard>? _memoryCache;

  /// Fetches all 78 tarot cards from the Taro's Tarot JSON API.
  /// Falls back to the bundled API snapshot asset if the device is offline.
  Future<List<TarotCard>> fetchAllTarotCards({bool forceRefresh = false}) async {
    if (!forceRefresh && _memoryCache != null && _memoryCache!.length >= 78) {
      return _memoryCache!;
    }

    // 1. Try live API
    try {
      final response = await http
          .get(Uri.parse(tarotApiUrl))
          .timeout(const Duration(seconds: 8));

      if (response.statusCode == 200) {
        final cards = _parseTarotJson(response.body);
        if (cards.isNotEmpty) {
          _memoryCache = cards;
          return cards;
        }
      }
    } catch (_) {
      // Fallback to bundled JSON asset below
    }

    // 2. Fallback to bundled JSON asset (same API structure, 78 cards)
    try {
      final assetJson = await rootBundle.loadString(bundledAssetPath);
      final cards = _parseTarotJson(assetJson);
      if (cards.isNotEmpty) {
        _memoryCache = cards;
        return cards;
      }
    } catch (_) {
      // Ultimate fallback to local Major Arcana constants
    }

    return TarotDeckData.majorArcanaCards;
  }

  List<TarotCard> _parseTarotJson(String rawBody) {
    final decoded = jsonDecode(rawBody);
    final rawCards = (decoded is Map<String, dynamic> ? decoded['cards'] : decoded) as List<dynamic>?;
    if (rawCards == null) return [];

    // Map existing local Major Arcana cards by normalized name for offline asset image fallback & emojis
    final localByName = <String, TarotCard>{
      for (final card in TarotDeckData.majorArcanaCards)
        card.name.trim().toLowerCase(): card,
    };

    final result = <TarotCard>[];
    for (int i = 0; i < rawCards.length; i++) {
      final item = rawCards[i] as Map<String, dynamic>;
      final nameKey = (item['name'] as String? ?? '').trim().toLowerCase();
      final fallback = localByName[nameKey];
      result.add(TarotCard.fromApiJson(item, i, localFallback: fallback));
    }
    return result;
  }
}
