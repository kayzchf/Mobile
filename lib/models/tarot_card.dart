class TarotCard {
  final int id;
  final String slug;
  final int number;
  final String name;
  final String arcanaType;
  final String? suit;
  final String? rank;
  final String element;
  final String uprightMeaning;
  final String reversedMeaning;
  final String yesNoUpright;
  final String yesNoReversed;
  final String yesNoSummary;
  final String? astrologySign;
  final String? astrologyPlanet;
  final String? astrologyDecan;
  final String? astrologyDates;
  final String? elementalDignity;
  final String loveAdvice;
  final String careerAdvice;
  final List<String> keywords;
  final String affirmation;
  final String symbol;
  final String? imagePath;
  final String? imageUrl;
  final String? cardUrl;

  const TarotCard({
    required this.id,
    this.slug = '',
    required this.number,
    required this.name,
    required this.arcanaType,
    this.suit,
    this.rank,
    required this.element,
    required this.uprightMeaning,
    required this.reversedMeaning,
    this.yesNoUpright = '',
    this.yesNoReversed = '',
    this.yesNoSummary = '',
    this.astrologySign,
    this.astrologyPlanet,
    this.astrologyDecan,
    this.astrologyDates,
    this.elementalDignity,
    required this.loveAdvice,
    required this.careerAdvice,
    required this.keywords,
    required this.affirmation,
    required this.symbol,
    this.imagePath,
    this.imageUrl,
    this.cardUrl,
  });

  /// Returns category label for dashboard filtering & badges:
  /// "Major Arcana", "Wands", "Cups", "Swords", or "Pentacles".
  String get categoryLabel {
    if (suit == null || suit!.trim().isEmpty) {
      return 'Major Arcana';
    }
    final clean = suit!.trim().toLowerCase();
    return clean[0].toUpperCase() + clean.substring(1);
  }

  static String _capitalize(String value) {
    final clean = value.trim();
    if (clean.isEmpty) return '';
    return clean[0].toUpperCase() + clean.substring(1).toLowerCase();
  }

  static String _defaultSymbolFor(String arcana, String? suit, String element) {
    if (suit != null) {
      switch (suit.toLowerCase()) {
        case 'wands':
          return '🪄';
        case 'cups':
          return '🏆';
        case 'swords':
          return '⚔️';
        case 'pentacles':
          return '🪙';
      }
    }
    switch (element.toLowerCase()) {
      case 'fire':
        return '🔥';
      case 'water':
        return '💧';
      case 'air':
        return '🌬️';
      case 'earth':
        return '🌿';
    }
    return arcana == 'major' ? '🔮' : '✨';
  }

  factory TarotCard.fromApiJson(
    Map<String, dynamic> json,
    int index, {
    TarotCard? localFallback,
  }) {
    final rawArcana = (json['arcana'] as String? ?? 'major').toLowerCase();
    final arcanaLabel = rawArcana == 'major' ? 'Major Arcana' : 'Minor Arcana';
    final rawSuit = json['suit'] as String?;
    final rawRank = json['rank'] as String?;
    final rawElement = json['element'] as String? ?? 'air';
    final elementLabel = _capitalize(rawElement);

    final keywordsList = (json['keywords'] as List<dynamic>? ?? [])
        .map((e) => e.toString().trim())
        .where((e) => e.isNotEmpty)
        .toList();

    final yesNo = json['yes_no'] as Map<String, dynamic>? ?? {};
    final astrology = json['astrology'] as Map<String, dynamic>? ?? {};

    final upright = (json['upright'] as String? ?? '').trim();
    final reversed = (json['reversed'] as String? ?? '').trim();
    final cardName = (json['name'] as String? ?? '').trim();

    final topKeywords = keywordsList.take(3).join(', ');
    final derivedLoveAdvice = localFallback?.loveAdvice ??
        (topKeywords.isNotEmpty
            ? "Energi $cardName membawa nuansa $topKeywords dalam hubunganmu. $upright"
            : upright);
    final derivedCareerAdvice = localFallback?.careerAdvice ??
        (topKeywords.isNotEmpty
            ? "Dalam karir dan tujuanmu, fokus pada $topKeywords. $upright"
            : upright);
    final derivedAffirmation = localFallback?.affirmation ??
        (keywordsList.isNotEmpty
            ? "I embrace the wisdom of $cardName: ${keywordsList.take(2).join(' and ')}."
            : "I trust the guidance of $cardName.");

    return TarotCard(
      id: index,
      slug: (json['id'] as String? ?? '').trim(),
      number: (json['number'] as num?)?.toInt() ?? index,
      name: cardName,
      arcanaType: arcanaLabel,
      suit: rawSuit?.trim().toLowerCase(),
      rank: rawRank?.trim().toLowerCase(),
      element: elementLabel.isEmpty ? 'Air' : elementLabel,
      uprightMeaning: upright,
      reversedMeaning: reversed,
      yesNoUpright: (yesNo['upright']?.toString() ?? '').trim(),
      yesNoReversed: (yesNo['reversed']?.toString() ?? '').trim(),
      yesNoSummary: (yesNo['summary']?.toString() ?? '').trim(),
      astrologySign: astrology['sign']?.toString().trim(),
      astrologyPlanet: astrology['planet']?.toString().trim(),
      astrologyDecan: astrology['decan']?.toString().trim(),
      astrologyDates: astrology['dates']?.toString().trim(),
      elementalDignity: astrology['elemental_dignity']?.toString().trim(),
      loveAdvice: derivedLoveAdvice,
      careerAdvice: derivedCareerAdvice,
      keywords: keywordsList,
      affirmation: derivedAffirmation,
      symbol: localFallback?.symbol ?? _defaultSymbolFor(rawArcana, rawSuit, rawElement),
      imagePath: localFallback?.imagePath,
      imageUrl: (json['image'] as String?)?.trim(),
      cardUrl: (json['url'] as String?)?.trim(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'slug': slug,
      'number': number,
      'name': name,
      'arcana_type': arcanaType,
      'suit': suit,
      'rank': rank,
      'element': element,
      'upright_meaning': uprightMeaning,
      'reversed_meaning': reversedMeaning,
      'yes_no_upright': yesNoUpright,
      'yes_no_reversed': yesNoReversed,
      'yes_no_summary': yesNoSummary,
      'astrology_sign': astrologySign,
      'astrology_planet': astrologyPlanet,
      'astrology_decan': astrologyDecan,
      'astrology_dates': astrologyDates,
      'elemental_dignity': elementalDignity,
      'love_advice': loveAdvice,
      'career_advice': careerAdvice,
      'keywords': keywords.join(','),
      'affirmation': affirmation,
      'symbol': symbol,
      'image_path': imagePath,
      'image_url': imageUrl,
      'card_url': cardUrl,
    };
  }

  factory TarotCard.fromMap(Map<String, dynamic> map) {
    final rawKeywords = (map['keywords'] as String? ?? '').trim();
    return TarotCard(
      id: map['id'] as int,
      slug: map['slug'] as String? ?? '',
      number: map['number'] as int,
      name: map['name'] as String,
      arcanaType: map['arcana_type'] as String,
      suit: map['suit'] as String?,
      rank: map['rank'] as String?,
      element: map['element'] as String,
      uprightMeaning: map['upright_meaning'] as String,
      reversedMeaning: map['reversed_meaning'] as String,
      yesNoUpright: map['yes_no_upright'] as String? ?? '',
      yesNoReversed: map['yes_no_reversed'] as String? ?? '',
      yesNoSummary: map['yes_no_summary'] as String? ?? '',
      astrologySign: map['astrology_sign'] as String?,
      astrologyPlanet: map['astrology_planet'] as String?,
      astrologyDecan: map['astrology_decan'] as String?,
      astrologyDates: map['astrology_dates'] as String?,
      elementalDignity: map['elemental_dignity'] as String?,
      loveAdvice: map['love_advice'] as String? ?? '',
      careerAdvice: map['career_advice'] as String? ?? '',
      keywords: rawKeywords.isEmpty
          ? []
          : rawKeywords.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList(),
      affirmation: map['affirmation'] as String? ?? '',
      symbol: map['symbol'] as String? ?? '🔮',
      imagePath: map['image_path'] as String?,
      imageUrl: map['image_url'] as String?,
      cardUrl: map['card_url'] as String?,
    );
  }
}
