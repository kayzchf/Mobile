import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../constants/app_colors.dart';
import '../../models/tarot_card.dart';
import '../../services/db_helper.dart';
import '../../services/sensor_service.dart';
import '../../services/auth_service.dart';
import '../auth/login_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  List<TarotCard> _allCards = [];
  List<TarotCard> _filteredCards = [];
  TarotCard? _dailyCard;

  String _searchQuery = "";
  String _selectedElement = "Semua";
  final List<String> _elements = ["Semua", "Fire", "Water", "Air", "Earth"];

  double _tiltPitch = 0.0;
  double _tiltRoll = 0.0;
  bool _isSensorsActive = true;
  late AnimationController _flipController;

  bool _isEncyclopediaExpanded = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _flipController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );

    _loadCards();
    AuthService.instance.addListener(_onAuthChanged);
    _startSensors();
  }

  void _onAuthChanged() {
    if (mounted) setState(() {});
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Only use sensors when app is resumed / active!
    if (state == AppLifecycleState.resumed) {
      if (_isSensorsActive) _startSensors();
    } else {
      _stopSensors();
    }
  }

  Future<void> _loadCards() async {
    await DatabaseHelper.instance.refreshTarotImages();
    final cards = await DatabaseHelper.instance.getAllTarotCards();
    if (mounted) {
      setState(() {
        _allCards = cards;
        _filteredCards = cards;
        if (cards.isNotEmpty) {
          final dayIndex = DateTime.now().day % cards.length;
          _dailyCard = cards[dayIndex];
        }
      });
    }
  }

  void _startSensors() {
    // Accelerometer: Shake to Shuffle
    SensorService.instance.startShakeDetection(
      onShake: () {
        if (mounted && _isSensorsActive) {
          _drawNewRandomCard(isShake: true);
        }
      },
    );

    // Gyroscope: 3D Holographic Parallax Tilt
    SensorService.instance.startGyroscopeTilt(
      onTilt: (pitch, roll) {
        if (mounted && _isSensorsActive) {
          setState(() {
            _tiltPitch = pitch;
            _tiltRoll = roll;
          });
        }
      },
    );
  }

  void _stopSensors() {
    SensorService.instance.stopAll();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    AuthService.instance.removeListener(_onAuthChanged);
    _stopSensors();
    _flipController.dispose();
    super.dispose();
  }

  void _drawNewRandomCard({bool isShake = false}) {
    if (_allCards.isEmpty) return;
    final random = Random();
    final newCard = _allCards[random.nextInt(_allCards.length)];

    setState(() {
      _dailyCard = newCard;
    });

    _flipController.forward(from: 0.0);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: AppColors.neonPurple,
        duration: const Duration(seconds: 2),
        content: Text(
          isShake
              ? "✨ Semesta merasakan getaranmu! Kartu takdirmu: ${_dailyCard!.name}"
              : "🔮 Kartu pilihan semesta: ${_dailyCard!.name}",
        ),
      ),
    );
  }

  void _filterCards() {
    final query = _searchQuery.trim().toLowerCase();
    final selectedElement = _selectedElement.toLowerCase();

    setState(() {
      _filteredCards = _allCards.where((card) {
        final name = card.name.toLowerCase();
        final matchesQuery =
            query.isEmpty || name.contains(query);

        final matchesElement =
            _selectedElement == "Semua" ||
            card.element.toLowerCase() == selectedElement;

        return matchesQuery && matchesElement;
      }).toList();
    });
  }

  List<TarotCard> _spreadCards = [];

  void _drawThreeCardSpread() {
    if (_allCards.length < 3) return;
    final shuffled = List<TarotCard>.from(_allCards)..shuffle(Random());
    setState(() {
      _spreadCards = shuffled.take(3).toList();
    });
  }

  void _shareCardReflection(TarotCard card) {
    final shareText =
        "✨ Refleksi Kartu Harian ARCANOVA\n"
        "🃏 ${card.name} (${card.element})\n"
        "💬 \"${card.affirmation}\"\n"
        "🔮 Makna: ${card.uprightMeaning}\n"
        "— Jelajahi kartu tarot harian gratis tanpa login di ARCANOVA.";
    _showSharePreviewSheet(
      title: "Bagikan Refleksi Kartu",
      previewText: shareText,
    );
  }

  void _shareSpreadReflection(List<TarotCard> cards) {
    if (cards.length < 3) return;
    final shareText =
        "✨ Spread 3-Kartu ARCANOVA (Past · Present · Future)\n"
        "1) Masa Lalu: ${cards[0].name} — ${cards[0].affirmation}\n"
        "2) Saat Ini: ${cards[1].name} — ${cards[1].affirmation}\n"
        "3) Arah Ke Depan: ${cards[2].name} — ${cards[2].affirmation}\n"
        "— Refleksi diri aman & gratis tanpa login di ARCANOVA.";
    _showSharePreviewSheet(
      title: "Bagikan Hasil Spread 3-Kartu",
      previewText: shareText,
    );
  }

  void _showSharePreviewSheet({required String title, required String previewText}) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: const EdgeInsets.all(22),
        decoration: const BoxDecoration(
          color: AppColors.cardSurface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          boxShadow: [BoxShadow(color: AppColors.mysticViolet, blurRadius: 20)],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 44,
                height: 4,
                decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(2)),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              title,
              style: const TextStyle(color: AppColors.arcaneSilver, fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            const Text(
              "Hanya afirmasi kartu umum yang dibagikan — isi curhat pribadimu tetap aman.",
              style: TextStyle(color: AppColors.textMuted, fontSize: 11),
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.voidBlack.withValues(alpha: 0.7),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.celestialCyan.withValues(alpha: 0.4)),
              ),
              child: Text(
                previewText,
                style: const TextStyle(color: AppColors.textPrimary, fontSize: 12, height: 1.45),
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: () {
                Clipboard.setData(ClipboardData(text: previewText));
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    backgroundColor: AppColors.successEmerald,
                    content: Text("✨ Refleksi kartu disalin dan siap dibagikan!"),
                  ),
                );
              },
              icon: const Icon(Icons.share_outlined, size: 18),
              label: const Text("Salin & Bagikan Refleksi"),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.neonPurple,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  void _showThreeCardSpreadModal() {
    if (_spreadCards.length < 3) {
      _drawThreeCardSpread();
    }
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) {
          final labels = ['Masa Lalu (Past)', 'Saat Ini (Present)', 'Arah Ke Depan (Future)'];
          final accents = [AppColors.brightLavender, AppColors.celestialCyan, AppColors.successEmerald];
          return Container(
            height: MediaQuery.of(context).size.height * 0.85,
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
            decoration: const BoxDecoration(
              color: AppColors.cardSurface,
              borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
              boxShadow: [BoxShadow(color: AppColors.mysticViolet, blurRadius: 20)],
            ),
            child: Column(
              children: [
                Container(
                  width: 48,
                  height: 4,
                  decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(2)),
                ),
                const SizedBox(height: 14),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "SPREAD 3-KARTU REFLEKSI",
                          style: TextStyle(
                            color: AppColors.arcaneSilver,
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.1,
                          ),
                        ),
                        Text(
                          "Past • Present • Future (22 Major Arcana)",
                          style: TextStyle(color: AppColors.textMuted, fontSize: 11),
                        ),
                      ],
                    ),
                    IconButton(
                      icon: const Icon(Icons.refresh, color: AppColors.celestialCyan),
                      tooltip: "Kocok Ulang 3 Kartu",
                      onPressed: () {
                        _drawThreeCardSpread();
                        setModalState(() {});
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: ListView.builder(
                    itemCount: _spreadCards.length,
                    itemBuilder: (_, idx) {
                      final c = _spreadCards[idx];
                      final accent = accents[idx % accents.length];
                      return InkWell(
                        onTap: () => _showCardDetailModal(c),
                        borderRadius: BorderRadius.circular(18),
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: AppColors.cardSurfaceLight.withValues(alpha: 0.75),
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(color: accent.withValues(alpha: 0.45)),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 64,
                                height: 86,
                                clipBehavior: Clip.antiAlias,
                                decoration: BoxDecoration(
                                  color: AppColors.voidBlack,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: buildTarotImage(c, width: 64, height: 86, fallbackFontSize: 28),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      labels[idx],
                                      style: TextStyle(color: accent, fontSize: 11, fontWeight: FontWeight.bold),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      c.name,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 15,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      c.uprightMeaning,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(color: AppColors.textSecondary, fontSize: 12, height: 1.35),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 8),
                ElevatedButton.icon(
                  onPressed: () {
                    Navigator.pop(ctx);
                    _shareSpreadReflection(_spreadCards);
                  },
                  icon: const Icon(Icons.share_outlined, size: 18),
                  label: const Text("Bagikan Hasil Spread"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.neonPurple,
                    minimumSize: const Size.fromHeight(48),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget buildTarotImage(
    TarotCard card, {
    double? width,
    double? height,
    double fallbackFontSize = 30,
    BoxFit fit = BoxFit.cover,
  }) {
    final imagePath = card.imagePath?.trim();

    if (imagePath == null || imagePath.isEmpty) {
      return Center(
        child: Text(
          card.symbol,
          style: TextStyle(fontSize: 60),
        ),
      );
    }

    return Image.asset(
      imagePath,
      fit: BoxFit.contain,
      errorBuilder: (context, error, stackTrace) {
        return Center(
          child: Text(
            card.symbol,
            style: TextStyle(fontSize: 60),
          ),
        );
      },
    );
  }

  Color _getElementColor(String element) {
    switch (element.toLowerCase()) {
      case 'fire':
      case 'api':
        return AppColors.errorCrimson; // Merah untuk Api
      case 'water':
      case 'air': 
        return AppColors.celestialCyan; // Biru untuk Air
      case 'earth':
      case 'tanah':
      case 'bumi':
        return AppColors.successEmerald; // Hijau untuk Tanah/Bumi
      case 'wind': // Jika menggunakan elemen udara/angin
      case 'udara':
        return Colors.amber; // Kuning/Emas untuk Udara // Warna default jika tidak cocok
      default:
        return Colors.grey;
    }
  }

  void _showCardDetailModal(TarotCard card) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          height: MediaQuery.of(context).size.height * 0.85,
          decoration: const BoxDecoration(
            color: AppColors.cardSurface,
            borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
            boxShadow: [
              BoxShadow(color: AppColors.mysticViolet, blurRadius: 20, spreadRadius: 2),
            ],
          ),
          child: Column(
            children: [
              const SizedBox(height: 12),
              Container(width: 48, height: 4, decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(2))),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      // Photo/Image Placeholder for Tarot Card
                      Container(
                        width: 160,
                        decoration: BoxDecoration(
                          color: AppColors.cardSurfaceLight,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: AppColors.arcaneSilver.withValues(alpha: 0.5),
                            width: 1.5,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.neonPurple.withValues(alpha: 0.4),
                              blurRadius: 10,
                            ),
                          ],
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: buildTarotImage(
                          card,
                          width: 150,
                          height: 200,
                          fallbackFontSize: 54,
                          fit: BoxFit.cover,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        card.name.toUpperCase(),
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontSize: 22,
                              color: AppColors.arcaneSilver,
                            ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        "${card.arcanaType} • Elemen ${card.element}",
                        style: TextStyle(color: _getElementColor(card.element), fontWeight: FontWeight.w500),
                      ),
                      const SizedBox(height: 20),

                      if (card.affirmation.isNotEmpty)
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: AppColors.voidBlack.withValues(alpha: 0.5),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: AppColors.shimmerSilver.withValues(alpha: 0.3)),
                          ),
                          child: Column(
                            children: [
                              const Text("AFIRMASI", style: TextStyle(color: AppColors.arcaneSilver, fontWeight: FontWeight.bold, fontSize: 12, letterSpacing: 1.2)),
                              const SizedBox(height: 6),
                              Text(
                                "\"${card.affirmation}\"",
                                textAlign: TextAlign.center,
                                style: const TextStyle(color: Colors.white, fontStyle: FontStyle.italic, fontSize: 13),
                              ),
                            ],
                          ),
                        ),
                      const SizedBox(height: 20),

                      _buildDetailSection("Makna Tegak", card.uprightMeaning, Icons.arrow_upward, AppColors.successEmerald),
                      _buildDetailSection("Makna Terbalik", card.reversedMeaning, Icons.arrow_downward, AppColors.errorCrimson),
                      _buildDetailSection("Tips Asmara", card.loveAdvice, Icons.favorite, AppColors.brightLavender),
                      _buildDetailSection("Tips Karir & Cuan", card.careerAdvice, Icons.work_outline, AppColors.celestialCyan),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDetailSection(String title, String content, IconData icon, Color color) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardSurfaceLight.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: color),
              const SizedBox(width: 8),
              Text(title, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 14)),
            ],
          ),
          const SizedBox(height: 6),
          Text(content, style: const TextStyle(color: AppColors.textPrimary, fontSize: 13, height: 1.4)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = AuthService.instance.currentUser;

    return Scaffold(
      backgroundColor: AppColors.voidBlack,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            // Top Bar
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 14.0),
                
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          user != null
                              ? "Hai, ${user.username}"
                              : "Hai Querent",
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontSize: 16,
                            color: AppColors.arcaneSilver,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          user != null
                              ? "Zodiak: ${user.zodiacSign}"
                              : "Mode Tamu • Selamat mengeksplorasi!",
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: user != null
                                ? AppColors.brightLavender
                                : AppColors.shimmerSilver,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (user == null) ...[
                    const SizedBox(width: 6),
                    OutlinedButton(
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const LoginScreen(),
                        ),
                      ),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                        side: BorderSide(color: AppColors.celestialCyan.withValues(alpha: 0.6)),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      ),
                      child: const Text(
                        "Masuk",
                        style: TextStyle(
                          color: AppColors.arcaneSilver,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              ),
            ),

            // Daily Card (Only page with active sensor!)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          "KARTU HARI INI",
                          style: TextStyle(
                            color: AppColors.arcaneSilver,
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.2,
                          ),
                        ),
                        Row(
                          children: [
                            IconButton(
                              icon: Icon(
                                _isSensorsActive ? Icons.sensors : Icons.sensors_off,
                                color: _isSensorsActive ? AppColors.celestialCyan : AppColors.textMuted,
                                size: 18,
                              ),
                              tooltip: _isSensorsActive ? "Sensor Aktif" : "Sensor Mati",
                              onPressed: () {
                                setState(() {
                                  _isSensorsActive = !_isSensorsActive;
                                  if (_isSensorsActive) {
                                    _startSensors();
                                  } else {
                                    _stopSensors();
                                  }
                                });
                              },
                            ),
                            IconButton(
                              icon: const Icon(Icons.refresh, color: AppColors.brightLavender, size: 20),
                              tooltip: "Kocok Kartu Baru",
                              onPressed: () => _drawNewRandomCard(isShake: false),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),

                    // 3D Parallax Tilt Widget (Gyroscope + Interactive Pan Fallback)
                    Center(
                      child: Transform(
                        transform: Matrix4.identity()
                          ..setEntry(3, 2, 0.001)
                          ..rotateX(_tiltPitch * 0.25)
                          ..rotateY(_tiltRoll * 0.25),
                        alignment: Alignment.center,
                        child: GestureDetector(
                          onPanUpdate: (details) {
                            setState(() {
                              _tiltRoll = (_tiltRoll + details.delta.dx * 0.015).clamp(-1.2, 1.2);
                              _tiltPitch = (_tiltPitch - details.delta.dy * 0.015).clamp(-1.2, 1.2);
                            });
                          },
                          onPanEnd: (_) {
                            setState(() {
                              _tiltPitch = 0.0;
                              _tiltRoll = 0.0;
                            });
                          },
                          onTap: () {
                            if (_dailyCard != null) _showCardDetailModal(_dailyCard!);
                          },
                          child: Container(
                            width: double.infinity,
                            constraints: const BoxConstraints(maxWidth: 360),
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [
                                  AppColors.cardSurface,
                                  AppColors.astralIndigo.withValues(alpha: 0.9),
                                  AppColors.deepViolet.withValues(alpha: 0.4),
                                ],
                              ),
                              borderRadius: BorderRadius.circular(24),
                              border: Border.all(
                                color: AppColors.mysticViolet.withValues(alpha: 0.6),
                                width: 1.5,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.mysticViolet.withValues(alpha: 0.35),
                                  blurRadius: 20,
                                  offset: Offset(_tiltRoll * 8, _tiltPitch * 8),
                                ),
                              ],
                            ),
                            child: _dailyCard == null
                                ? const Center(child: CircularProgressIndicator())
                                : Column(
                                    children: [
                                      Row(
                                        children: [
                                          Expanded(
                                            child: Text(
                                              _dailyCard!.name.toUpperCase(),
                                              maxLines: 2,
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(
                                                color: AppColors.arcaneSilver,
                                                fontSize: 16,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 10,
                                              vertical: 4,
                                            ),
                                            decoration: BoxDecoration(
                                              color: AppColors.neonPurple.withValues(alpha: 0.3),
                                              borderRadius: BorderRadius.circular(12),
                                            ),
                                            child: Text(
                                              _dailyCard!.element,
                                              style: TextStyle(
                                                color: _getElementColor(_dailyCard!.element),
                                                fontSize: 11,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 16),
                                      SizedBox(
                                        width: 180,
                                        height: 230,
                                        child: ClipRRect(
                                          borderRadius: BorderRadius.circular(12),
                                          child: buildTarotImage(_dailyCard!),
                                        ),
                                      ),
                                      const SizedBox(height: 12),
                                      Text(
                                        _dailyCard!.uprightMeaning,
                                        textAlign: TextAlign.center,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
                                      ),
                                      const SizedBox(height: 12),
                                      FittedBox(
                                        fit: BoxFit.scaleDown,
                                        child: Row(
                                          mainAxisAlignment: MainAxisAlignment.center,
                                          children: [
                                            const Icon(Icons.screen_rotation, size: 14, color: AppColors.celestialCyan),
                                            const SizedBox(width: 4),
                                            const Icon(Icons.vibration, size: 14, color: AppColors.brightLavender),
                                            const SizedBox(width: 6),
                                            Text(
                                              "Miringkan HP (Gyroscope 3D) • Goyang (Kocok Kartu)",
                                              style: TextStyle(color: AppColors.shimmerSilver, fontSize: 12),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(height: 12),
                                      OutlinedButton.icon(
                                        onPressed: () => _shareCardReflection(_dailyCard!),
                                        icon: const Icon(Icons.share_outlined, size: 15, color: AppColors.celestialCyan),
                                        label: const Text(
                                          "Bagikan Refleksi",
                                          style: TextStyle(color: AppColors.celestialCyan, fontSize: 12),
                                        ),
                                        style: OutlinedButton.styleFrom(
                                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                          side: BorderSide(color: AppColors.celestialCyan.withValues(alpha: 0.45)),
                                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                                        ),
                                      ),
                                    ],
                                  ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SliverToBoxAdapter(child: SizedBox(height: 18)),

            // F-06: Spread 3-Kartu Refleksi (Past · Present · Future)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20.0),
                child: InkWell(
                  onTap: _showThreeCardSpreadModal,
                  borderRadius: BorderRadius.circular(20),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          AppColors.astralIndigo,
                          AppColors.neonPurple.withValues(alpha: 0.35),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: AppColors.celestialCyan.withValues(alpha: 0.45),
                        width: 1.2,
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: AppColors.voidBlack.withValues(alpha: 0.5),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(Icons.style_outlined, color: AppColors.brightLavender, size: 22),
                        ),
                        const SizedBox(width: 14),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "Tarik Spread 3-Kartu",
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
                                ),
                              ),
                              SizedBox(height: 2),
                              Text(
                                "Refleksi Masa Lalu, Saat Ini & Arah Ke Depan",
                                style: TextStyle(color: AppColors.shimmerSilver, fontSize: 12),
                              ),
                            ],
                          ),
                        ),
                        const Icon(Icons.arrow_forward_ios_rounded, color: AppColors.celestialCyan, size: 16),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            const SliverToBoxAdapter(child: SizedBox(height: 16)),

            // Encyclopedia Entry Button (Progressive Disclosure)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20.0),
                child: GestureDetector(
                  onTap: () {
                    setState(() {
                      _isEncyclopediaExpanded = !_isEncyclopediaExpanded;
                    });
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [AppColors.cardSurface, AppColors.astralIndigo],
                      ),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: _isEncyclopediaExpanded
                            ? AppColors.neonPurple
                            : AppColors.mysticViolet.withValues(alpha: 0.4),
                        width: 1.5,
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: AppColors.voidBlack.withValues(alpha: 0.5),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(Icons.auto_stories, color: AppColors.celestialCyan, size: 22),
                        ),
                        const SizedBox(width: 14),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "Jelajahi Ensiklopedia 22 Arkana",
                                style: TextStyle(
                                  color: AppColors.arcaneSilver,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
                                ),
                              ),
                              SizedBox(height: 2),
                              Text(
                                "Temukan makna setiap kartu Major Arcana",
                                style: TextStyle(
                                  color: AppColors.textMuted,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Icon(
                          _isEncyclopediaExpanded
                              ? Icons.keyboard_arrow_up_rounded
                              : Icons.keyboard_arrow_down_rounded,
                          color: AppColors.brightLavender,
                          size: 24,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            // Search & Filter — only shown when expanded
            if (_isEncyclopediaExpanded) ...[
              const SliverToBoxAdapter(child: SizedBox(height: 16)),

            // Search & Filter
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "KATALOG KARTU TAROT",
                      style: TextStyle(
                        color: AppColors.arcaneSilver,
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.2,
                      ),
                    ),
                    const SizedBox(height: 10),

                    // Search Input
                    TextField(
                      onChanged: (val) {
                        _searchQuery = val;
                        _filterCards();
                      },
                      decoration: InputDecoration(
                        hintText: "Cari nama kartu (The Fool, The Lovers, ...)",
                        hintStyle: const TextStyle(color: AppColors.mutedSilver, fontSize: 13),
                        prefixIcon: const Icon(Icons.search, color: AppColors.shimmerSilver),
                        fillColor: AppColors.cardSurfaceLight.withValues(alpha: 0.6),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                    ),
                    const SizedBox(height: 10),

                    // Element Filter Chips
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: _elements.map((el) {
                          final isSelected = _selectedElement == el;
                          return Padding(
                            padding: const EdgeInsets.only(right: 8.0),
                            child: FilterChip(
                              label: Text(el),
                              selected: isSelected,
                              selectedColor: AppColors.neonPurple,
                              checkmarkColor: Colors.white,
                              labelStyle: TextStyle(
                                color: isSelected ? Colors.white : AppColors.shimmerSilver,
                                fontSize: 12,
                              ),
                              backgroundColor: AppColors.cardSurfaceLight,
                              onSelected: (_) {
                                setState(() {
                                  _selectedElement = el;
                                  _filterCards();
                                });
                              },
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SliverToBoxAdapter(child: SizedBox(height: 14)),

            // Grid of Tarot Cards (Name & Symbol ONLY, clean!)
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 8.0),
              sliver: _filteredCards.isEmpty
                  ? const SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.symmetric(vertical: 40.0),
                        child: Center(
                          child: Text("Kartu tidak ditemukan.", style: TextStyle(color: AppColors.textMuted)),
                        ),
                      ),
                    )
                  : SliverGrid(
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 14,
                        mainAxisSpacing: 14,
                        childAspectRatio: 0.85,
                      ),
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          final card = _filteredCards[index];
                          return GestureDetector(
                            onTap: () => _showCardDetailModal(card),
                            child: Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: AppColors.cardSurface.withValues(alpha: 0.9),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(color: AppColors.mysticViolet.withValues(alpha: 0.3)),
                                boxShadow: [
                                  BoxShadow(
                                    color: AppColors.voidBlack.withValues(alpha: 0.6),
                                    blurRadius: 10,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Container(
                                    width: 90,
                                    height: 105,
                                    decoration: BoxDecoration(
                                      color: AppColors.cardSurfaceLight,
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(
                                        color: AppColors.mysticViolet.withValues(alpha: 0.6),
                                      ),
                                      boxShadow: [
                                        BoxShadow(
                                          color: AppColors.neonPurple.withValues(alpha: 0.15),
                                          blurRadius: 8,
                                        ),
                                      ],
                                    ),
                                    clipBehavior: Clip.antiAlias,
                                    child: buildTarotImage(
                                      card,
                                      fallbackFontSize: 30,
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  Text(
                                    card.name.toUpperCase(),
                                    textAlign: TextAlign.center,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: AppColors.textPrimary,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: AppColors.voidBlack,
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Text(
                                      card.element,
                                      style: TextStyle(color: _getElementColor(card.element), fontSize: 10),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                        childCount: _filteredCards.length,
                      ),
                    ),
            ),
            ], // end if (_isEncyclopediaExpanded)

            const SliverToBoxAdapter(child: SizedBox(height: 24)),
          ],
        ),
      ),
    );
  }
}
