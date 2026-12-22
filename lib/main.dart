import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'models.dart';
import 'widgets/brand_widgets.dart';
import 'screens/auth_onboarding_screen.dart';
import 'screens/scanner_and_scale_sheets.dart';
import 'screens/workout_screens.dart';
import 'screens/plans_screen.dart';
import 'screens/ai_coach_sheet.dart';
import 'screens/analytics_screen.dart';
import 'screens/settings_screen.dart';

void main() => runApp(const RiyadiSihiApp());

class RiyadiSihiApp extends StatefulWidget {
  const RiyadiSihiApp({super.key});

  @override
  State<RiyadiSihiApp> createState() => _RiyadiSihiAppState();
}

class _RiyadiSihiAppState extends State<RiyadiSihiApp> {
  bool _isDark = true;
  bool _isArabic = true;
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    _loadPrefs();
  }

  Future<void> _loadPrefs() async {
    final p = await SharedPreferences.getInstance();
    setState(() {
      _isDark = p.getBool('isDark') ?? true;
      _isArabic = p.getBool('isArabic') ?? true;
      _loaded = true;
    });
  }

  Future<void> _toggleTheme() async {
    final p = await SharedPreferences.getInstance();
    setState(() => _isDark = !_isDark);
    await p.setBool('isDark', _isDark);
  }

  Future<void> _toggleLanguage() async {
    final p = await SharedPreferences.getInstance();
    setState(() => _isArabic = !_isArabic);
    await p.setBool('isArabic', _isArabic);
  }

  @override
  Widget build(BuildContext context) {
    if (!_loaded) {
      return const MaterialApp(
        debugShowCheckedModeBanner: false,
        home: Scaffold(body: Center(child: CircularProgressIndicator())),
      );
    }

    final darkTheme = ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: AppColors.darkBg,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.primary,
        secondary: AppColors.secondary,
        surface: AppColors.darkSurface,
      ),
      cardTheme: CardThemeData(
        color: AppColors.darkCard,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.darkBg,
        elevation: 0,
        centerTitle: false,
      ),
    );

    final lightTheme = ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: AppColors.lightBg,
      colorScheme: const ColorScheme.light(
        primary: AppColors.primary,
        secondary: AppColors.secondary,
        surface: AppColors.lightSurface,
      ),
      cardTheme: CardThemeData(
        color: AppColors.lightCard,
        elevation: 1,
        shadowColor: Colors.black12,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.lightBg,
        foregroundColor: Color(0xFF0F172A),
        elevation: 0,
        centerTitle: false,
      ),
    );

    return MaterialApp(
      title: 'برنامج رياضي صحي',
      debugShowCheckedModeBanner: false,
      themeMode: _isDark ? ThemeMode.dark : ThemeMode.light,
      theme: lightTheme,
      darkTheme: darkTheme,
      home: Directionality(
        textDirection: _isArabic ? TextDirection.rtl : TextDirection.ltr,
        child: MainShell(
          isArabic: _isArabic,
          isDark: _isDark,
          onToggleTheme: _toggleTheme,
          onToggleLanguage: _toggleLanguage,
        ),
      ),
    );
  }
}

class MainShell extends StatefulWidget {
  final bool isArabic;
  final bool isDark;
  final VoidCallback onToggleTheme;
  final VoidCallback onToggleLanguage;

  const MainShell({
    super.key,
    required this.isArabic,
    required this.isDark,
    required this.onToggleTheme,
    required this.onToggleLanguage,
  });

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  bool _isLoading = true;
  bool _profileCompleted = false;
  int _tabIndex = 0;

  String _userName = '';
  String _gender = 'male';
  int _age = 26;
  double _height = 175.0;
  double _currentWeight = 80.0;
  double _targetWeight = 75.0;
  String _activityLevel = 'متوسط';

  int _targetCal = 2000;
  int _targetProtein = 150;
  int _targetCarbs = 200;
  int _targetFat = 67;

  double _waterLiters = 0.0;
  int _streakDays = 1;
  bool _addBurnedToGoal = false;

  bool _waterReminder = true;
  bool _mealReminder = true;
  bool _workoutReminder = true;

  List<MealLog> _meals = [];
  List<CustomExercise> _exercises = [];
  List<Map<String, dynamic>> _weightHistory = [];
  List<String> _savedRecipeIds = [];
  List<ChatMessage> _chatHistory = [];

  String t(String ar, String en) => widget.isArabic ? ar : en;

  @override
  void initState() {
    super.initState();
    _loadAll();
  }

  Future<void> _loadAll() async {
    final p = await SharedPreferences.getInstance();
    final savedDone = p.getBool('profileCompleted') ?? false;
    final savedName = p.getString('userName') ?? '';
    setState(() {
      _profileCompleted = savedDone && savedName.trim().isNotEmpty;
      _userName = savedName;
      _gender = p.getString('gender') ?? 'male';
      _age = p.getInt('age') ?? 26;
      _height = p.getDouble('height') ?? 175.0;
      _currentWeight = p.getDouble('currentWeight') ?? 80.0;
      _targetWeight = p.getDouble('targetWeight') ?? 75.0;
      _activityLevel = p.getString('activityLevel') ?? 'متوسط';
      _targetCal = p.getInt('targetCal') ?? 2000;
      _targetProtein = p.getInt('targetProtein') ?? 150;
      _targetCarbs = p.getInt('targetCarbs') ?? 200;
      _targetFat = p.getInt('targetFat') ?? 67;
      _waterLiters = p.getDouble('waterLiters') ?? 0.0;
      _streakDays = p.getInt('streakDays') ?? 1;
      _addBurnedToGoal = p.getBool('addBurnedToGoal') ?? false;
      _waterReminder = p.getBool('waterReminder') ?? true;
      _mealReminder = p.getBool('mealReminder') ?? true;
      _workoutReminder = p.getBool('workoutReminder') ?? true;
      _savedRecipeIds = p.getStringList('savedRecipeIds') ?? [];

      final mStr = p.getString('meals_v2');
      if (mStr != null) {
        _meals = (jsonDecode(mStr) as List).map((e) => MealLog.fromJson(e)).toList();
      }
      final eStr = p.getString('exercises_v2');
      if (eStr != null) {
        _exercises = (jsonDecode(eStr) as List).map((e) => CustomExercise.fromJson(e)).toList();
      }
      final wStr = p.getString('weights_v2');
      if (wStr != null) {
        _weightHistory = List<Map<String, dynamic>>.from(jsonDecode(wStr));
      }
      final cStr = p.getString('chat_history_v1');
      if (cStr != null) {
        _chatHistory = (jsonDecode(cStr) as List).map((e) => ChatMessage.fromJson(e)).toList();
      }
      _isLoading = false;
    });
  }

  Future<void> _saveAll() async {
    final p = await SharedPreferences.getInstance();
    await p.setBool('profileCompleted', _profileCompleted);
    await p.setString('userName', _userName);
    await p.setString('gender', _gender);
    await p.setInt('age', _age);
    await p.setDouble('height', _height);
    await p.setDouble('currentWeight', _currentWeight);
    await p.setDouble('targetWeight', _targetWeight);
    await p.setString('activityLevel', _activityLevel);
    await p.setInt('targetCal', _targetCal);
    await p.setInt('targetProtein', _targetProtein);
    await p.setInt('targetCarbs', _targetCarbs);
    await p.setInt('targetFat', _targetFat);
    await p.setDouble('waterLiters', _waterLiters);
    await p.setInt('streakDays', _streakDays);
    await p.setBool('addBurnedToGoal', _addBurnedToGoal);
    await p.setBool('waterReminder', _waterReminder);
    await p.setBool('mealReminder', _mealReminder);
    await p.setBool('workoutReminder', _workoutReminder);
    await p.setStringList('savedRecipeIds', _savedRecipeIds);
    await p.setString('meals_v2', jsonEncode(_meals.map((e) => e.toJson()).toList()));
    await p.setString('exercises_v2', jsonEncode(_exercises.map((e) => e.toJson()).toList()));
    await p.setString('weights_v2', jsonEncode(_weightHistory));
    await p.setString('chat_history_v1', jsonEncode(_chatHistory.map((e) => e.toJson()).toList()));
  }

  Future<void> _completeOnboarding({
    required String name,
    required String gender,
    required int age,
    required double height,
    required double currentWeight,
    required double targetWeight,
    required String activityLevel,
    required int targetCal,
    required int targetProtein,
    required int targetCarbs,
    required int targetFat,
  }) async {
    setState(() {
      _userName = name;
      _gender = gender;
      _age = age;
      _height = height;
      _currentWeight = currentWeight;
      _targetWeight = targetWeight;
      _activityLevel = activityLevel;
      _targetCal = targetCal;
      _targetProtein = targetProtein;
      _targetCarbs = targetCarbs;
      _targetFat = targetFat;
      _profileCompleted = true;
      _weightHistory = [
        {'date': todayKey(), 'weight': currentWeight},
      ];
    });
    await _saveAll();
  }

  void _openQuickAddMenu() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const ScaleIconBadge(size: 40),
                title: Text(t('حاسبة السعرات الذكية (الميزان)', 'Smart Calorie Scale')),
                onTap: () {
                  Navigator.pop(ctx);
                  showSmartCalorieScaleSheet(
                    context,
                    isArabic: widget.isArabic,
                    onAddMeal: (m) {
                      setState(() => _meals.add(m));
                      _saveAll();
                    },
                  );
                },
              ),
              ListTile(
                leading: const CircleAvatar(
                  backgroundColor: AppColors.secondary,
                  child: Icon(Icons.qr_code_scanner_rounded, color: Colors.white),
                ),
                title: Text(t('ماسح الباركود بالكاميرا', 'Barcode Scanner')),
                onTap: () {
                  Navigator.pop(ctx);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => BarcodeScannerScreen(
                        onAddMeal: (m) {
                          setState(() => _meals.add(m));
                          _saveAll();
                        },
                      ),
                    ),
                  );
                },
              ),
              ListTile(
                leading: const CircleAvatar(
                  backgroundColor: AppColors.accent,
                  child: Icon(Icons.fitness_center_rounded, color: Colors.white),
                ),
                title: Text(t('إضافة تمرين جديد (مع المؤقتات)', 'Add Workout (with Timers)')),
                onTap: () {
                  Navigator.pop(ctx);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => AddWorkoutSheet(
                        currentWeight: _currentWeight,
                        defaultDay: arabicDayName(DateTime.now().weekday),
                        onSave: (ex) {
                          setState(() => _exercises.add(ex));
                          _saveAll();
                        },
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (!_profileCompleted) {
      return AuthOnboardingScreen(
        isArabic: widget.isArabic,
        isDark: widget.isDark,
        onToggleTheme: widget.onToggleTheme,
        onToggleLanguage: widget.onToggleLanguage,
        onComplete: _completeOnboarding,
      );
    }

    final tKey = todayKey();
    final todayDayName = arabicDayName(DateTime.now().weekday);
    final todayMeals = _meals.where((m) => m.dateKey == tKey).toList();
    final eatenCal = todayMeals.fold<int>(0, (s, m) => s + m.calories);
    final eatenP = todayMeals.fold<int>(0, (s, m) => s + m.protein);
    final eatenC = todayMeals.fold<int>(0, (s, m) => s + m.carbs);
    final eatenF = todayMeals.fold<int>(0, (s, m) => s + m.fat);

    final todayEx = _exercises
        .where((e) => e.dateKey == tKey || e.day == todayDayName)
        .toList();
    final burnedCal = todayEx
        .where((e) => e.completed)
        .fold<int>(0, (s, e) => s + e.burnedCal);

    final effectiveTarget = _addBurnedToGoal ? _targetCal + burnedCal : _targetCal;
    final remainingCal = effectiveTarget - eatenCal;

    final pages = [
      _buildHomeDashboard(
        todayMeals: todayMeals,
        todayEx: todayEx,
        eatenCal: eatenCal,
        effectiveTarget: effectiveTarget,
        remainingCal: remainingCal,
        burnedCal: burnedCal,
        eatenP: eatenP,
        eatenC: eatenC,
        eatenF: eatenF,
      ),
      PlansScreen(
        isArabic: widget.isArabic,
        targetCal: effectiveTarget,
        eatenCal: eatenCal,
        targetProtein: _targetProtein,
        eatenProtein: eatenP,
        targetCarbs: _targetCarbs,
        eatenCarbs: eatenC,
        targetFat: _targetFat,
        eatenFat: eatenF,
        currentWeight: _currentWeight,
        exercises: _exercises,
        savedRecipeIds: _savedRecipeIds,
        onToggleSavedRecipe: (id) {
          setState(() {
            if (_savedRecipeIds.contains(id)) {
              _savedRecipeIds.remove(id);
            } else {
              _savedRecipeIds.add(id);
            }
          });
          _saveAll();
        },
        onAddMealFromRecipe: (m) {
          setState(() => _meals.add(m));
          _saveAll();
        },
        onAddExercise: (ex) {
          setState(() => _exercises.add(ex));
          _saveAll();
        },
        onToggleExerciseDone: (ex) {
          setState(() => ex.completed = !ex.completed);
          _saveAll();
        },
        onDeleteExercise: (id) {
          setState(() => _exercises.removeWhere((e) => e.id == id));
          _saveAll();
        },
      ),
      AnalyticsScreen(
        currentWeight: _currentWeight,
        targetWeight: _targetWeight,
        heightCm: _height,
        weightHistory: _weightHistory,
        meals: _meals,
        exercises: _exercises,
        onLogWeight: (w) {
          setState(() {
            _currentWeight = w;
            _weightHistory.add({'date': todayKey(), 'weight': w});
          });
          _saveAll();
        },
      ),
      SettingsScreen(
        isArabic: widget.isArabic,
        isDark: widget.isDark,
        addBurnedToGoal: _addBurnedToGoal,
        waterReminder: _waterReminder,
        mealReminder: _mealReminder,
        workoutReminder: _workoutReminder,
        userName: _userName,
        currentWeight: _currentWeight,
        targetWeight: _targetWeight,
        heightCm: _height,
        age: _age,
        targetCal: _targetCal,
        onToggleTheme: widget.onToggleTheme,
        onToggleLanguage: widget.onToggleLanguage,
        onToggleBurned: (v) {
          setState(() => _addBurnedToGoal = v);
          _saveAll();
        },
        onToggleWaterReminder: (v) {
          setState(() => _waterReminder = v);
          _saveAll();
        },
        onToggleMealReminder: (v) {
          setState(() => _mealReminder = v);
          _saveAll();
        },
        onToggleWorkoutReminder: (v) {
          setState(() => _workoutReminder = v);
          _saveAll();
        },
        onOpenAnalytics: () => setState(() => _tabIndex = 2),
        onSaveProfile: ({
          required name,
          required weight,
          required targetWeight,
          required height,
          required age,
          required targetCal,
        }) {
          setState(() {
            _userName = name;
            _currentWeight = weight;
            _targetWeight = targetWeight;
            _height = height;
            _age = age;
            _targetCal = targetCal;
            _targetProtein = ((targetCal * 0.30) / 4).round();
            _targetCarbs = ((targetCal * 0.40) / 4).round();
            _targetFat = ((targetCal * 0.30) / 9).round();
          });
          _saveAll();
        },
      ),
    ];

    return Scaffold(
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 260),
        child: pages[_tabIndex],
      ),
      // Elevated center-docked FAB so it NEVER overlaps bottom nav items or Settings
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      floatingActionButton: FloatingActionButton(
        onPressed: _openQuickAddMenu,
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 6,
        shape: const CircleBorder(),
        child: const Icon(Icons.add_rounded, size: 30),
      ),
      bottomNavigationBar: BottomAppBar(
        shape: const CircularNotchedRectangle(),
        notchMargin: 8,
        height: 64,
        padding: EdgeInsets.zero,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _navItem(0, Icons.home_rounded, t('الرئيسية', 'Home')),
            _navItem(1, Icons.menu_book_rounded, t('خططي', 'Plans')),
            const SizedBox(width: 48), // space for centered FAB
            _navItem(2, Icons.analytics_rounded, t('التحليلات', 'Stats')),
            _navItem(3, Icons.settings_rounded, t('الإعدادات', 'Settings')),
          ],
        ),
      ),
    );
  }

  Widget _navItem(int idx, IconData icon, String label) {
    final active = _tabIndex == idx;
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () => setState(() => _tabIndex = idx),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: active ? AppColors.primary : Colors.grey, size: 24),
            Text(
              label,
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: active ? FontWeight.bold : FontWeight.normal,
                color: active ? AppColors.primary : Colors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHomeDashboard({
    required List<MealLog> todayMeals,
    required List<CustomExercise> todayEx,
    required int eatenCal,
    required int effectiveTarget,
    required int remainingCal,
    required int burnedCal,
    required int eatenP,
    required int eatenC,
    required int eatenF,
  }) {
    final waterGoal = (_currentWeight * 0.035).clamp(1.8, 4.5);
    final ctxSummary =
        'الاسم: $_userName، الوزن: ${_currentWeight.toStringAsFixed(1)}كغ، الهدف: ${_targetWeight.toStringAsFixed(1)}كغ، المستهلك اليوم: $eatenCal/$effectiveTarget سعرة، المحروق: $burnedCal سعرة';

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 95),
        children: [
          // Header
          Row(
            children: [
              const EngineerBrandBadge(size: 46),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      t('أهلاً، $_userName 👋', 'Hello, $_userName 👋'),
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    Text(
                      formatArabicDate(DateTime.now()),
                      style: const TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: () => showShareAchievementDialog(
                  context,
                  userName: _userName,
                  eatenCal: eatenCal,
                  targetCal: effectiveTarget,
                  burnedCal: burnedCal,
                  currentWeight: _currentWeight,
                  targetWeight: _targetWeight,
                  streakDays: _streakDays,
                ),
                icon: const Icon(Icons.share_rounded, color: AppColors.primary),
                tooltip: t('مشاركة الإنجاز', 'Share Achievement'),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Streak & Badges Strip
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppColors.accent.withOpacity(0.18),
                  AppColors.primary.withOpacity(0.14),
                ],
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                const Text('🔥', style: TextStyle(fontSize: 20)),
                const SizedBox(width: 8),
                Text(
                  t('سلسلة الالتزام: $_streakDays يوم', 'Streak: $_streakDays days'),
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                ),
                const Spacer(),
                Text(
                  _streakDays >= 7 ? '🏅 وسام البطل' : '⭐ بداية قوية',
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Main Calories Ring Card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _sideStat(t('المستهلك', 'Eaten'), '$eatenCal', AppColors.secondary),
                      AnimatedRingProgress(
                        progress: effectiveTarget > 0 ? eatenCal / effectiveTarget : 0,
                        size: 128,
                        strokeWidth: 11,
                        color: remainingCal >= 0 ? AppColors.primary : AppColors.danger,
                        backgroundColor: Colors.grey.withOpacity(0.18),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              '$remainingCal',
                              style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: remainingCal >= 0 ? AppColors.primary : AppColors.danger,
                              ),
                            ),
                            Text(t('متبقي', 'Left'), style: const TextStyle(fontSize: 11, color: Colors.grey)),
                          ],
                        ),
                      ),
                      _sideStat(t('المحروق', 'Burned'), '$burnedCal', AppColors.accent),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(child: _macroBar(t('بروتين', 'Protein'), eatenP, _targetProtein, AppColors.primary)),
                      const SizedBox(width: 10),
                      Expanded(child: _macroBar(t('كارب', 'Carbs'), eatenC, _targetCarbs, AppColors.secondary)),
                      const SizedBox(width: 10),
                      Expanded(child: _macroBar(t('دهون', 'Fat'), eatenF, _targetFat, AppColors.pink)),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Quick Actions: Scale Icon + AI Coach + Barcode
          Row(
            children: [
              Expanded(
                child: _quickActionCard(
                  iconWidget: const ScaleIconBadge(size: 40),
                  label: t('الميزان الذكي', 'Calorie Scale'),
                  onTap: () => showSmartCalorieScaleSheet(
                    context,
                    isArabic: widget.isArabic,
                    onAddMeal: (m) {
                      setState(() => _meals.add(m));
                      _saveAll();
                    },
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _quickActionCard(
                  iconWidget: const AiCoachOrb(size: 40),
                  label: t('المساعد الذكي', 'AI Coach'),
                  onTap: () => showAiCoachSheet(
                    context,
                    contextSummary: ctxSummary,
                    history: _chatHistory,
                    onUpdateHistory: (h) {
                      setState(() => _chatHistory = h);
                      _saveAll();
                    },
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _quickActionCard(
                  iconWidget: const CircleAvatar(
                    radius: 20,
                    backgroundColor: AppColors.secondary,
                    child: Icon(Icons.qr_code_scanner_rounded, color: Colors.white, size: 22),
                  ),
                  label: t('الباركود', 'Barcode'),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => BarcodeScannerScreen(
                        onAddMeal: (m) {
                          setState(() => _meals.add(m));
                          _saveAll();
                        },
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Water Tracker Card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.water_drop_rounded, color: AppColors.secondary),
                          const SizedBox(width: 6),
                          Text(t('تتبع شرب الماء اليومي', 'Daily Water Tracker'),
                              style: const TextStyle(fontWeight: FontWeight.bold)),
                        ],
                      ),
                      Text(
                        '${_waterLiters.toStringAsFixed(2)} / ${waterGoal.toStringAsFixed(2)} لتر',
                        style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.secondary),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: (_waterLiters / waterGoal).clamp(0.0, 1.0),
                      minHeight: 8,
                      color: AppColors.secondary,
                      backgroundColor: Colors.grey.withOpacity(0.2),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () {
                            setState(() => _waterLiters += 0.25);
                            _saveAll();
                          },
                          icon: const Icon(Icons.add_rounded, size: 18),
                          label: const Text('+1 كوب (250مل)'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () {
                            setState(() => _waterLiters += 0.5);
                            _saveAll();
                          },
                          icon: const Icon(Icons.add_rounded, size: 18),
                          label: const Text('+500 مل'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Today's Meals
          Text(t('وجبات اليوم', "Today's Meals"),
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 6),
          if (todayMeals.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Text(
                  t('لم تضف وجبات اليوم بعد — اضغط أيقونة الميزان أو (+) لإضافة وجبة.',
                      'No meals logged today yet.'),
                  style: const TextStyle(color: Colors.grey, fontSize: 12.5),
                ),
              ),
            ),
          ...todayMeals.map((m) => Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: AppColors.primary,
                    child: Icon(Icons.restaurant_rounded, color: Colors.white, size: 20),
                  ),
                  title: Text(m.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text('${m.category} • ${m.time}  |  P:${m.protein}g C:${m.carbs}g F:${m.fat}g'),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('${m.calories}',
                          style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.accent)),
                      IconButton(
                        icon: const Icon(Icons.delete_outline_rounded, size: 18),
                        onPressed: () {
                          setState(() => _meals.removeWhere((x) => x.id == m.id));
                          _saveAll();
                        },
                      ),
                    ],
                  ),
                ),
              )),
        ],
      ),
    );
  }

  Widget _sideStat(String label, String value, Color c) {
    return Column(
      children: [
        Text(value, style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold, color: c)),
        Text(label, style: const TextStyle(fontSize: 11, color: Colors.grey)),
      ],
    );
  }

  Widget _macroBar(String label, int val, int target, Color c) {
    final pct = target > 0 ? (val / target).clamp(0.0, 1.0) : 0.0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('$label $val/$target', style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w600)),
        const SizedBox(height: 4),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: LinearProgressIndicator(
            value: pct,
            minHeight: 7,
            color: c,
            backgroundColor: Colors.grey.withOpacity(0.18),
          ),
        ),
      ],
    );
  }

  Widget _quickActionCard({
    required Widget iconWidget,
    required String label,
    required VoidCallback onTap,
  }) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
          child: Column(
            children: [
              iconWidget,
              const SizedBox(height: 6),
              Text(
                label,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
