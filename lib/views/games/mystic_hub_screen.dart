import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../constants/app_colors.dart';
import '../../services/ai_service.dart';
import '../../services/auth_service.dart';
import '../../services/lbs_service.dart';
import '../../services/notification_service.dart';

class MysticHubScreen extends StatefulWidget {
  const MysticHubScreen({super.key});

  @override
  State<MysticHubScreen> createState() => _MysticHubScreenState();
}

class _MysticHubScreenState extends State<MysticHubScreen>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late TabController _tabController;

  // 1. Creative Love Matcher State
  final _p1NameController = TextEditingController();
  final _p2NameController = TextEditingController();
  String _p1Gender = "Pria";
  String _p2Gender = "Wanita";
  DateTime _p1BirthDate = DateTime(2002, 3, 25);
  DateTime _p2BirthDate = DateTime(2003, 7, 28);

  bool _hasCalculatedLove = false;
  int _lovePercentage = 0;
  String _loveTitle = "";
  String _loveDescription = "";
  String _loveAdvice = "";

  // 2. Soul Insight AI State (Persisted once per calendar day)
  bool _soulInsightDailyNotif = true;
  String _selectedMood = 'Tenang';
  final TextEditingController _soulStoryController = TextEditingController();
  SoulInsightResult? _soulInsightResult;
  String? _soulInsightDate;
  bool _isGeneratingSoulInsight = false;

  final List<Map<String, String>> _moodOptions = const [
    {'label': 'Bahagia', 'emoji': '😊'},
    {'label': 'Tenang', 'emoji': '😌'},
    {'label': 'Lelah', 'emoji': '😮‍💨'},
    {'label': 'Cemas', 'emoji': '😰'},
    {'label': 'Sedih', 'emoji': '😢'},
    {'label': 'Bingung', 'emoji': '🤔'},
    {'label': 'Tertekan', 'emoji': '😤'},
  ];

  // 3. LBS Sanctuary State
  double? _distanceKm;
  String? _detectedCity;
  DeviceLocationInfo? _locationInfo;
  bool _isLoadingDistance = false;
  bool _isAuraZone = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _tabController = TabController(length: 3, vsync: this);
    _loadSavedSoulInsight();
    _checkSanctuaryDistance();
    AuthService.instance.addListener(_onAuthChanged);
  }

  void _onAuthChanged() {
    _loadSavedSoulInsight();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _loadSavedSoulInsight();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    AuthService.instance.removeListener(_onAuthChanged);
    _tabController.dispose();
    _p1NameController.dispose();
    _p2NameController.dispose();
    _soulStoryController.dispose();
    super.dispose();
  }

  String _todayDateKey() {
    final now = DateTime.now();
    return "${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}";
  }

  String _soulInsightPrefsKey() {
    final uid = AuthService.instance.currentUser?.id;
    return 'soul_insight_daily_${uid ?? 'guest'}';
  }

  Future<void> _loadSavedSoulInsight() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_soulInsightPrefsKey());
      final today = _todayDateKey();
      if (raw != null && raw.isNotEmpty) {
        final decoded = jsonDecode(raw) as Map<String, dynamic>;
        if (decoded['date'] == today && decoded['result'] is Map<String, dynamic>) {
          final loaded = SoulInsightResult.fromMap(decoded['result'] as Map<String, dynamic>);
          if (mounted) {
            setState(() {
              _soulInsightResult = loaded;
              _soulInsightDate = today;
              _selectedMood = loaded.mood.isNotEmpty ? loaded.mood : 'Tenang';
            });
          }
          return;
        }
      }

      if (mounted) {
        setState(() {
          _soulInsightResult = null;
          _soulInsightDate = null;
        });
      }
    } catch (_) {}
  }

  Future<void> _saveSoulInsight(SoulInsightResult result) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final today = _todayDateKey();
      final payload = jsonEncode({
        'date': today,
        'result': result.toMap(),
      });
      await prefs.setString(_soulInsightPrefsKey(), payload);
    } catch (_) {}
  }

  Future<void> _checkSanctuaryDistance() async {
    setState(() => _isLoadingDistance = true);
    final info = await LbsService.instance.getDeviceLocationInfo();
    if (mounted) {
      setState(() {
        _locationInfo = info;
        _distanceKm = info.distanceKm;
        _detectedCity = info.cityName;
        _isAuraZone = info.isAuraZone;
        _isLoadingDistance = false;
      });
    }
  }

  String _getZodiac(DateTime date) {
    final m = date.month;
    final d = date.day;
    if ((m == 3 && d >= 21) || (m == 4 && d <= 19)) return 'Aries ♈ (Api)';
    if ((m == 4 && d >= 20) || (m == 5 && d <= 20)) return 'Taurus ♉ (Tanah)';
    if ((m == 5 && d >= 21) || (m == 6 && d <= 20)) return 'Gemini ♊ (Udara)';
    if ((m == 6 && d >= 21) || (m == 7 && d <= 22)) return 'Cancer ♋ (Air)';
    if ((m == 7 && d >= 23) || (m == 8 && d <= 22)) return 'Leo ♌ (Api)';
    if ((m == 8 && d >= 23) || (m == 9 && d <= 22)) return 'Virgo ♍ (Tanah)';
    if ((m == 9 && d >= 23) || (m == 10 && d <= 22)) return 'Libra ♎ (Udara)';
    if ((m == 10 && d >= 23) || (m == 11 && d <= 21)) return 'Scorpio ♏ (Air)';
    if ((m == 11 && d >= 22) || (m == 12 && d <= 21)) return 'Sagittarius ♐ (Api)';
    if ((m == 12 && d >= 22) || (m == 1 && d <= 19)) return 'Capricorn ♑ (Tanah)';
    if ((m == 1 && d >= 20) || (m == 2 && d <= 18)) return 'Aquarius ♒ (Udara)';
    return 'Pisces ♓ (Air)';
  }

  void _calculateLoveMatch() {
    if (_p1NameController.text.trim().isEmpty || _p2NameController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: AppColors.warningOrange,
          content: Text("Yuk tulis nama kamu dan pasangan dulu ya!"),
        ),
      );
      return;
    }

    final combined = "${_p1NameController.text.toLowerCase()}&${_p2NameController.text.toLowerCase()}";
    int hash = 0;
    for (int i = 0; i < combined.length; i++) {
      hash += combined.codeUnitAt(i);
    }
    hash += _p1BirthDate.day + _p2BirthDate.day;

    final score = 78 + (hash % 21); // Score 78% to 98%
    final z1 = _getZodiac(_p1BirthDate);
    final z2 = _getZodiac(_p2BirthDate);

    setState(() {
      _hasCalculatedLove = true;
      _lovePercentage = score;
      if (score >= 90) {
        _loveTitle = "Soulmate Sejati! 💖";
        _loveDescription = "Koneksi batin kalian ($z1 & $z2) selaras banget! Tanpa perlu banyak kata, kalian saling mengerti perasaan satu sama lain.";
        _loveAdvice = "Saran Hubungan: Luangkan waktu ngobrol santai tanpa gadget biar chemistry kalian makin awet!";
      } else if (score >= 84) {
        _loveTitle = "Pasangan Harmonis ✨";
        _loveDescription = "Perpaduan energi $z1 dan $z2 saling melengkapi dengan manis. Kadang ada beda pendapat, tapi kalian selalu bisa cari jalan tengah.";
        _loveAdvice = "Saran Hubungan: Berikan apresiasi kecil dan perhatian sederhana ke pasangan setiap hari.";
      } else {
        _loveTitle = "Gairah Penuh Warna 🔥";
        _loveDescription = "Hubungan yang seru dan gak ngebosenin antara $z1 dan $z2. Sifat kalian yang sama-sama kuat bikin dinamika asmara jadi seru!";
        _loveAdvice = "Saran Hubungan: Saat emosi lagi panas, dinginkan kepala dulu ya sebelum lanjut ngobrol.";
      }
    });
  }

  Future<void> _pickBirthDate(bool isP1) async {
    final current = isP1 ? _p1BirthDate : _p2BirthDate;
    final picked = await showDatePicker(
      context: context,
      initialDate: current,
      firstDate: DateTime(1960),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: ThemeData.dark().copyWith(
            colorScheme: const ColorScheme.dark(
              primary: AppColors.neonPurple,
              surface: AppColors.cardSurface,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        if (isP1) {
          _p1BirthDate = picked;
        } else {
          _p2BirthDate = picked;
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.voidBlack,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          "MYSTIC HUB",
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: AppColors.arcaneSilver,
                letterSpacing: 2,
              ),
        ),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppColors.celestialCyan,
          indicatorWeight: 3,
          labelColor: AppColors.brightLavender,
          unselectedLabelColor: AppColors.textMuted,
          tabs: const [
            Tab(icon: Icon(Icons.favorite), text: "Cinta"),
            Tab(icon: Icon(Icons.psychology_alt_outlined), text: "Soul Insight"),
            Tab(icon: Icon(Icons.place_outlined), text: "Sanctuary"),
          ],
        ),
      ),
      body: SafeArea(
        child: TabBarView(
          controller: _tabController,
          children: [
            _buildCreativeLoveMatcherTab(),
            _buildSoulInsightTab(),
            _buildLbsSanctuaryTab(),
          ],
        ),
      ),
    );
  }

  // --- TAB 1: CREATIVE LOVE COMPATIBILITY MATCHER ---
  Widget _buildCreativeLoveMatcherTab() {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        // Creative Header Banner with Avatar Connection
        Container(
          padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [AppColors.astralIndigo, AppColors.deepViolet.withValues(alpha: 0.6)],
            ),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: Colors.pinkAccent.withValues(alpha: 0.4)),
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  // Partner 1 Avatar
                  Column(
                    children: [
                      Container(
                        width: 64,
                        height: 64,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.cardSurfaceLight,
                          border: Border.all(
                            color: _p1Gender == "Pria" ? AppColors.celestialCyan : Colors.pinkAccent,
                            width: 2.5,
                          ),
                        ),
                        child: Center(
                          child: Text(_p1Gender == "Pria" ? "👨" : "👩", style: const TextStyle(fontSize: 32)),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        _p1NameController.text.isNotEmpty ? _p1NameController.text : "Kamu",
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
                      ),
                    ],
                  ),

                  // Animated Connecting Heart Icon
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.pinkAccent.withValues(alpha: 0.2),
                      border: Border.all(color: Colors.pinkAccent),
                    ),
                    child: const Icon(Icons.favorite, color: Colors.pinkAccent, size: 28),
                  ),

                  // Partner 2 Avatar
                  Column(
                    children: [
                      Container(
                        width: 64,
                        height: 64,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.cardSurfaceLight,
                          border: Border.all(
                            color: _p2Gender == "Pria" ? AppColors.celestialCyan : Colors.pinkAccent,
                            width: 2.5,
                          ),
                        ),
                        child: Center(
                          child: Text(_p2Gender == "Pria" ? "👨" : "👩", style: const TextStyle(fontSize: 32)),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        _p2NameController.text.isNotEmpty ? _p2NameController.text : "Dia",
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 14),
              const Text(
                "Yuk cek seberapa cocok frekuensi kalian berdua!",
                style: TextStyle(color: AppColors.shimmerSilver, fontSize: 12),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),

        // Creative Form with Visual Controls
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppColors.cardSurface,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: AppColors.mysticViolet.withValues(alpha: 0.3)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Insan 1
              const Row(
                children: [
                  Icon(Icons.person, color: AppColors.celestialCyan, size: 18),
                  SizedBox(width: 8),
                  Text("Data Diri Kamu", style: TextStyle(color: AppColors.celestialCyan, fontWeight: FontWeight.bold, fontSize: 14)),
                ],
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _p1NameController,
                onChanged: (_) => setState(() {}),
                decoration: const InputDecoration(labelText: "Nama Lengkap Kamu", hintText: "Misal: Arga"),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  // Gender Toggle with Icons
                  Expanded(
                    child: Row(
                      children: [
                        Expanded(
                          child: InkWell(
                            onTap: () => setState(() => _p1Gender = "Pria"),
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              decoration: BoxDecoration(
                                color: _p1Gender == "Pria" ? AppColors.celestialCyan.withValues(alpha: 0.3) : AppColors.cardSurfaceLight,
                                border: Border.all(color: _p1Gender == "Pria" ? AppColors.celestialCyan : Colors.transparent, width: 1.5),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Center(child: Text("👨 Pria", style: TextStyle(fontSize: 12, color: Colors.white))),
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: InkWell(
                            onTap: () => setState(() => _p1Gender = "Wanita"),
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              decoration: BoxDecoration(
                                color: _p1Gender == "Wanita" ? Colors.pinkAccent.withValues(alpha: 0.3) : AppColors.cardSurfaceLight,
                                border: Border.all(color: _p1Gender == "Wanita" ? Colors.pinkAccent : Colors.transparent, width: 1.5),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Center(child: Text("👩 Wanita", style: TextStyle(fontSize: 12, color: Colors.white))),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  // Birthday Picker
                  OutlinedButton.icon(
                    onPressed: () => _pickBirthDate(true),
                    icon: const Icon(Icons.cake, size: 15, color: AppColors.brightLavender),
                    label: Text("${_p1BirthDate.day}/${_p1BirthDate.month}/${_p1BirthDate.year}", style: const TextStyle(fontSize: 11, color: Colors.white)),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
                      side: BorderSide(color: AppColors.mysticViolet.withValues(alpha: 0.4)),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text("Zodiak: ${_getZodiac(_p1BirthDate)}", style: const TextStyle(color: AppColors.shimmerSilver, fontSize: 11)),

              const Divider(color: Colors.white12, height: 28),

              // Insan 2
              const Row(
                children: [
                  Icon(Icons.favorite_border, color: Colors.pinkAccent, size: 18),
                  SizedBox(width: 8),
                  Text("Data Si Dia", style: TextStyle(color: Colors.pinkAccent, fontWeight: FontWeight.bold, fontSize: 14)),
                ],
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _p2NameController,
                onChanged: (_) => setState(() {}),
                decoration: const InputDecoration(labelText: "Nama Dia", hintText: "Misal: Nova"),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  // Gender Toggle with Icons
                  Expanded(
                    child: Row(
                      children: [
                        Expanded(
                          child: InkWell(
                            onTap: () => setState(() => _p2Gender = "Pria"),
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              decoration: BoxDecoration(
                                color: _p2Gender == "Pria" ? AppColors.celestialCyan.withValues(alpha: 0.3) : AppColors.cardSurfaceLight,
                                border: Border.all(color: _p2Gender == "Pria" ? AppColors.celestialCyan : Colors.transparent, width: 1.5),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Center(child: Text("👨 Pria", style: TextStyle(fontSize: 12, color: Colors.white))),
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: InkWell(
                            onTap: () => setState(() => _p2Gender = "Wanita"),
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              decoration: BoxDecoration(
                                color: _p2Gender == "Wanita" ? Colors.pinkAccent.withValues(alpha: 0.3) : AppColors.cardSurfaceLight,
                                border: Border.all(color: _p2Gender == "Wanita" ? Colors.pinkAccent : Colors.transparent, width: 1.5),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Center(child: Text("👩 Wanita", style: TextStyle(fontSize: 12, color: Colors.white))),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  // Birthday Picker
                  OutlinedButton.icon(
                    onPressed: () => _pickBirthDate(false),
                    icon: const Icon(Icons.cake, size: 15, color: AppColors.brightLavender),
                    label: Text("${_p2BirthDate.day}/${_p2BirthDate.month}/${_p2BirthDate.year}", style: const TextStyle(fontSize: 11, color: Colors.white)),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
                      side: BorderSide(color: AppColors.mysticViolet.withValues(alpha: 0.4)),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text("Zodiak: ${_getZodiac(_p2BirthDate)}", style: const TextStyle(color: AppColors.shimmerSilver, fontSize: 11)),
              const SizedBox(height: 24),

              ElevatedButton.icon(
                onPressed: _calculateLoveMatch,
                icon: const Icon(Icons.favorite, color: Colors.pinkAccent),
                label: const Text("Hitung Kecocokan Cinta"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.neonPurple,
                  minimumSize: const Size.fromHeight(50),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
              ),
            ],
          ),
        ),

        // Love Result Card
        if (_hasCalculatedLove) ...[
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [AppColors.astralIndigo, AppColors.deepViolet.withValues(alpha: 0.7)],
              ),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: Colors.pinkAccent.withValues(alpha: 0.6), width: 1.5),
              boxShadow: [
                BoxShadow(color: Colors.pinkAccent.withValues(alpha: 0.3), blurRadius: 20),
              ],
            ),
            child: Column(
              children: [
                Text("$_lovePercentage%", style: const TextStyle(fontSize: 48, fontWeight: FontWeight.bold, color: Colors.pinkAccent)),
                const Text("Tingkat Kecocokan Jiwa", style: TextStyle(color: Colors.white70, fontSize: 12)),
                const SizedBox(height: 14),
                Text(_loveTitle, textAlign: TextAlign.center, style: const TextStyle(color: AppColors.arcaneSilver, fontWeight: FontWeight.bold, fontSize: 16)),
                const SizedBox(height: 10),
                Text(_loveDescription, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white, fontSize: 13, height: 1.4)),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.voidBlack.withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.shimmerSilver.withValues(alpha: 0.3)),
                  ),
                  child: Text(_loveAdvice, style: const TextStyle(color: AppColors.shimmerSilver, fontSize: 12, fontStyle: FontStyle.italic)),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Future<void> _generateSoulInsight() async {
    final story = _soulStoryController.text.trim();
    if (story.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: AppColors.warningOrange,
          content: Text("Yuk ceritakan dulu kondisi mood atau harimu di kotak input!"),
        ),
      );
      return;
    }

    FocusScope.of(context).unfocus();
    setState(() => _isGeneratingSoulInsight = true);

    await Future.delayed(const Duration(milliseconds: 600));
    final user = AuthService.instance.currentUser;
    final result = await AiTarotService.instance.generateSoulInsight(
      mood: _selectedMood,
      story: story,
      userZodiac: user?.zodiacSign,
    );

    await _saveSoulInsight(result);
    _soulStoryController.clear();

    if (mounted) {
      setState(() {
        _soulInsightResult = result;
        _soulInsightDate = _todayDateKey();
        _isGeneratingSoulInsight = false;
      });
    }
  }

  // --- TAB 2: SOUL INSIGHT AI ---
  Widget _buildSoulInsightTab() {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        // Header Banner
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                AppColors.astralIndigo,
                AppColors.deepViolet.withValues(alpha: 0.7),
              ],
            ),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: AppColors.celestialCyan.withValues(alpha: 0.4)),
          ),
          child: const Row(
            children: [
              Text("✨", style: TextStyle(fontSize: 32)),
              SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "SOUL INSIGHT AI",
                      style: TextStyle(
                        color: AppColors.arcaneSilver,
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                        letterSpacing: 1.2,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      "Pilih keadaan mood kamu hari ini dan ceritakan harimu. AI akan mengusulkan rekomendasi pakaian, makanan, dan aktivitas yang paling pas untukmu (1x sehari).",
                      style: TextStyle(
                        color: AppColors.shimmerSilver,
                        fontSize: 12,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        if (_soulInsightResult == null) ...[
          // Input Card: Mood Selector + Daily Story Input (shown only when not filled today)
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppColors.cardSurface,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: AppColors.mysticViolet.withValues(alpha: 0.35)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.mood, color: AppColors.celestialCyan, size: 18),
                    SizedBox(width: 8),
                    Text(
                      "Bagaimana Keadaan Moodmu Hari Ini?",
                      style: TextStyle(
                        color: AppColors.celestialCyan,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _moodOptions.map((item) {
                    final label = item['label']!;
                    final emoji = item['emoji']!;
                    final isSelected = _selectedMood == label;
                    return ChoiceChip(
                      label: Text("$emoji $label"),
                      selected: isSelected,
                      selectedColor: AppColors.neonPurple,
                      backgroundColor: AppColors.cardSurfaceLight,
                      side: BorderSide(
                        color: isSelected
                            ? AppColors.celestialCyan
                            : AppColors.mysticViolet.withValues(alpha: 0.3),
                      ),
                      labelStyle: TextStyle(
                        color: isSelected ? Colors.white : AppColors.shimmerSilver,
                        fontSize: 12,
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                      ),
                      onSelected: (_) {
                        setState(() => _selectedMood = label);
                      },
                    );
                  }).toList(),
                ),
                const SizedBox(height: 18),

                const Row(
                  children: [
                    Icon(Icons.edit_note, color: AppColors.brightLavender, size: 18),
                    SizedBox(width: 8),
                    Text(
                      "Ceritakan Mood & Hari-Harimu",
                      style: TextStyle(
                        color: AppColors.brightLavender,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _soulStoryController,
                  minLines: 4,
                  maxLines: 6,
                  style: const TextStyle(color: Colors.white, fontSize: 13),
                  decoration: InputDecoration(
                    hintText:
                        "Ceritakan apa yang sedang kamu rasakan atau alami hari ini (misal: lagi capek ngejar deadline tugas, kepikiran hubungan, atau lagi semangat banget...)",
                    hintStyle: const TextStyle(color: AppColors.mutedSilver, fontSize: 12),
                    filled: true,
                    fillColor: AppColors.cardSurfaceLight.withValues(alpha: 0.7),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide(color: AppColors.mysticViolet.withValues(alpha: 0.3)),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide(color: AppColors.mysticViolet.withValues(alpha: 0.3)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: const BorderSide(color: AppColors.celestialCyan),
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                ElevatedButton.icon(
                  onPressed: _isGeneratingSoulInsight ? null : _generateSoulInsight,
                  icon: _isGeneratingSoulInsight
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                        )
                      : const Icon(Icons.auto_awesome, color: AppColors.celestialCyan),
                  label: Text(
                    _isGeneratingSoulInsight
                        ? "AI Sedang Merangkai Saran..."
                        : "Dapatkan Rekomendasi Soul Insight AI",
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.neonPurple,
                    minimumSize: const Size.fromHeight(48),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                ),
              ],
            ),
          ),
        ] else ...[
          // Daily Locked Banner + AI Recommendation Results (replaces mood input until tomorrow)
          Container(
            margin: const EdgeInsets.only(bottom: 14),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.deepSpace,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.successEmerald.withValues(alpha: 0.45)),
            ),
            child: Row(
              children: [
                const Icon(Icons.check_circle, color: AppColors.successEmerald, size: 18),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    "Soul Insight hari ini (${_soulInsightDate ?? _todayDateKey()}) sudah tercatat. Kembali lagi besok untuk mengisi refleksi baru.",
                    style: const TextStyle(color: AppColors.shimmerSilver, fontSize: 11, height: 1.35),
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppColors.astralIndigo.withValues(alpha: 0.9),
                  AppColors.cardSurface,
                ],
              ),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.celestialCyan.withValues(alpha: 0.5)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.psychology_alt, color: AppColors.celestialCyan, size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        "Insight Jiwa AI • Mood ${_soulInsightResult!.mood}",
                        style: const TextStyle(
                          color: AppColors.arcaneSilver,
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  _soulInsightResult!.insightMessage,
                  style: const TextStyle(color: Colors.white, fontSize: 13, height: 1.45),
                ),
                if (_soulInsightResult!.affirmation.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.voidBlack.withValues(alpha: 0.45),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.shimmerSilver.withValues(alpha: 0.25)),
                    ),
                    child: Text(
                      "✨ \"${_soulInsightResult!.affirmation}\"",
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: AppColors.shimmerSilver,
                        fontSize: 12,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 14),

          _buildInsightCard(
            title: "Rekomendasi Pakaian & Warna",
            icon: Icons.checkroom,
            color: AppColors.celestialCyan,
            content: _soulInsightResult!.clothingRecommendation,
          ),
          _buildInsightCard(
            title: "Rekomendasi Makanan & Minuman",
            icon: Icons.restaurant,
            color: AppColors.arcaneSilver,
            content: _soulInsightResult!.foodRecommendation,
          ),
          _buildInsightCard(
            title: "Rekomendasi Aktivitas",
            icon: Icons.self_improvement,
            color: AppColors.brightLavender,
            content: _soulInsightResult!.activityRecommendation,
          ),
        ],

        const SizedBox(height: 10),
        // Daily Notification Toggle Card
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.cardSurface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.mysticViolet.withValues(alpha: 0.3)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("Notifikasi Soul Insight Harian", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14)),
                    Text("Pengingat cek mood & saran AI setiap pagi", style: TextStyle(color: AppColors.textMuted, fontSize: 11)),
                  ],
                ),
              ),
              Switch(
                value: _soulInsightDailyNotif,
                activeThumbColor: AppColors.arcaneSilver,
                activeTrackColor: AppColors.neonPurple,
                onChanged: (val) {
                  setState(() => _soulInsightDailyNotif = val);
                  if (val) {
                    NotificationService.instance.sendDailySoulInsightNotification();
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        backgroundColor: AppColors.neonPurple,
                        content: Text("✨ Pengingat Soul Insight harian diaktifkan!"),
                      ),
                    );
                  }
                },
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildInsightCard({required String title, required IconData icon, required Color color, required String content}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.cardSurfaceLight.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 20),
              const SizedBox(width: 10),
              Expanded(
                child: Text(title, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 14)),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(content, style: const TextStyle(color: AppColors.textPrimary, fontSize: 13, height: 1.45)),
        ],
      ),
    );
  }

  // --- TAB 3: LBS OFFLINE SANCTUARY MALIOBORO WITH MAP IMAGE ---
  Widget _buildLbsSanctuaryTab() {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppColors.cardSurface,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: AppColors.celestialCyan.withValues(alpha: 0.4)),
            boxShadow: [
              BoxShadow(color: AppColors.celestialCyan.withValues(alpha: 0.15), blurRadius: 20),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text("LOKASI OFFLINE SANCTUARY", style: TextStyle(color: AppColors.arcaneSilver, fontWeight: FontWeight.bold, fontSize: 13)),
                  IconButton(
                    icon: const Icon(Icons.refresh, color: AppColors.celestialCyan, size: 20),
                    onPressed: _checkSanctuaryDistance,
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(LbsService.sanctuaryName, style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              Text(LbsService.sanctuaryAddress, style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
              const SizedBox(height: 16),

              // Visual Map Preview Image of Malioboro Sanctuary
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Image.network(
                      "https://static-maps.yandex.ru/1.x/?ll=110.3658,-7.7928&z=15&l=map&size=650,300",
                      height: 150,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => Container(
                        height: 150,
                        color: AppColors.cardSurfaceLight,
                        child: const Center(child: Icon(Icons.map, size: 50, color: AppColors.celestialCyan)),
                      ),
                    ),
                    Container(
                      height: 150,
                      color: AppColors.voidBlack.withValues(alpha: 0.4),
                    ),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: const BoxDecoration(color: Colors.redAccent, shape: BoxShape.circle),
                          child: const Icon(Icons.location_on, color: Colors.white, size: 24),
                        ),
                        const SizedBox(height: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.voidBlack.withValues(alpha: 0.8),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Text("Malioboro, Yogyakarta", style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Detected User City via Reverse Geocoding LBS
              if (_detectedCity != null) ...[
                Container(
                  margin: const EdgeInsets.only(bottom: 14),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: AppColors.deepSpace,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.brightLavender.withValues(alpha: 0.5)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.my_location, color: AppColors.brightLavender, size: 18),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          "Lokasi GPS Terdeteksi: $_detectedCity",
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],

              // Distance & Radar
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.deepSpace,
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.celestialCyan.withValues(alpha: 0.5)),
                    ),
                    child: const Icon(Icons.radar, color: AppColors.celestialCyan, size: 24),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text("Jarak GPS Anda saat ini:", style: TextStyle(color: AppColors.textMuted, fontSize: 11)),
                        _isLoadingDistance
                            ? const Text("Mencari sinyal GPS perangkat...", style: TextStyle(color: AppColors.celestialCyan, fontSize: 13))
                            : Text(
                                _distanceKm != null ? "$_distanceKm km dari Malioboro" : "Lokasi GPS belum tersedia",
                                style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                              ),
                        if (!_isLoadingDistance && _locationInfo?.latitude != null && _locationInfo?.longitude != null)
                          Text(
                            "Koordinat: ${_locationInfo!.latitude!.toStringAsFixed(5)}, ${_locationInfo!.longitude!.toStringAsFixed(5)}",
                            style: const TextStyle(color: AppColors.textMuted, fontSize: 10, fontFamily: 'monospace'),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
              if (!_isLoadingDistance && _locationInfo?.errorMessage != null) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.warningOrange.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.warningOrange.withValues(alpha: 0.5)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _locationInfo!.errorMessage!,
                        style: const TextStyle(color: AppColors.warningOrange, fontSize: 12),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        children: [
                          OutlinedButton.icon(
                            onPressed: _checkSanctuaryDistance,
                            icon: const Icon(Icons.refresh, size: 14),
                            label: const Text("Coba Lagi", style: TextStyle(fontSize: 11)),
                          ),
                          if (_locationInfo!.locationServiceDisabled)
                            OutlinedButton.icon(
                              onPressed: () async {
                                await LbsService.instance.openLocationSettings();
                                _checkSanctuaryDistance();
                              },
                              icon: const Icon(Icons.location_searching, size: 14),
                              label: const Text("Aktifkan GPS", style: TextStyle(fontSize: 11)),
                            ),
                          if (_locationInfo!.permissionDeniedForever)
                            OutlinedButton.icon(
                              onPressed: () async {
                                await LbsService.instance.openAppSettings();
                                _checkSanctuaryDistance();
                              },
                              icon: const Icon(Icons.settings, size: 14),
                              label: const Text("Buka Pengaturan", style: TextStyle(fontSize: 11)),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 16),

              if (_isAuraZone)
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.celestialCyan.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.celestialCyan),
                  ),
                  child: const Row(
                    children: [
                      Text("✨", style: TextStyle(fontSize: 22)),
                      SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          "Kamu ada di sekitar Malioboro! Dapatkan Diskon 20% untuk Walk-in Reading di Sanctuary kami hari ini!",
                          style: TextStyle(color: AppColors.celestialCyan, fontSize: 12, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                ),

              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: () => LbsService.instance.openSanctuaryInMaps(),
                icon: const Icon(Icons.directions),
                label: const Text("Buka Rute di Google Maps"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.neonPurple,
                  minimumSize: const Size.fromHeight(50),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
