import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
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
import 'screens/add_food_method_sheet.dart';
import 'screens/audio_studio_screen.dart';
import 'screens/smart_timer_sheet.dart';
import 'screens/suggestions_screen.dart';
import 'screens/course_table_screen.dart';
import 'screens/workout_day_detail_screen.dart';
import 'services/audio_studio_service.dart';
import 'services/auth_service.dart';
import 'widgets/smart_nutrition_widgets.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AuthService.tryInitFirebase();
  await AudioStudioService.instance.init();
  runApp(const RiyadiSihiApp());
}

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
  int _homeTabIndex = 0; // 0: الوجبات, 1: التمارين, 2: الصحة

  String _userName = '';
  String _avatarPath = '';
  String _authEmail = '';
  String _authProvider = '';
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
      _avatarPath = p.getString('avatarPath') ?? '';
      _authEmail = p.getString('authEmail') ?? '';
      _authProvider = p.getString('authProvider') ?? '';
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
    await p.setString('avatarPath', _avatarPath);
    await p.setString('authEmail', _authEmail);
    await p.setString('authProvider', _authProvider);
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
        authEmail: _authEmail,
        authProvider: _authProvider,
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
        onSignIn: (email, provider) {
          setState(() {
            _authEmail = email;
            _authProvider = provider;
          });
          _saveAll();
        },
        onSignOut: () {
          setState(() {
            _authEmail = '';
            _authProvider = '';
          });
          _saveAll();
        },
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
            _targetProtein = (weight * 1.7).round();
            _targetCarbs = (((targetCal - (_targetProtein * 4)) * 0.58) / 4).round().clamp(50, 600);
            _targetFat = (((targetCal - (_targetProtein * 4)) * 0.42) / 9).round().clamp(30, 200);
          });
          _saveAll();
          AuthService.syncUserProfile({
            'userName': _userName,
            'currentWeight': _currentWeight,
            'targetWeight': _targetWeight,
            'height': _height,
            'age': _age,
            'targetCal': _targetCal,
            'targetProtein': _targetProtein,
            'updatedAt': DateTime.now().toIso8601String(),
          });
        },
      ),
      SuggestionsScreen(
        currentWeight: _currentWeight,
        targetWeight: _targetWeight,
        targetCal: _targetCal,
        onAddMeal: (m) {
          setState(() => _meals.add(m));
          _saveAll();
        },
      ),
    ];

    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 260),
        child: pages[_tabIndex],
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      floatingActionButton: FloatingActionButton(
        onPressed: _openQuickAddMenu,
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 6,
        shape: const CircleBorder(),
        child: const Icon(Icons.add_rounded, size: 30),
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AudioMiniPlayerBar(
                onOpenStudio: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const AudioStudioScreen()),
                ),
              ),
              BottomAppBar(
                shape: const CircularNotchedRectangle(),
                notchMargin: 8,
                height: 66,
                padding: EdgeInsets.zero,
                child: Row(
                  children: [
                    Expanded(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          _navItem(0, Icons.home_rounded, t('الرئيسية', 'Home')),
                          _navItem(1, Icons.menu_book_rounded, t('خططي', 'Plans')),
                          _navItem(4, Icons.auto_awesome_rounded, t('اقتراحات', 'Explore')),
                        ],
                      ),
                    ),
                    const SizedBox(width: 68), // exact center space for docked FAB
                    Expanded(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          _navItem(2, Icons.analytics_rounded, t('التحليلات', 'Stats')),
                          _navItem(3, Icons.settings_rounded, t('الإعدادات', 'Settings')),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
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
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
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
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 120),
        children: [
          // Header
          Row(
            children: [
              GestureDetector(
                onTap: () async {
                  try {
                    final picked = await ImagePicker().pickImage(
                      source: ImageSource.gallery,
                      imageQuality: 80,
                    );
                    if (picked != null) {
                      final dir = await getApplicationDocumentsDirectory();
                      final ext = picked.path.contains('.')
                          ? picked.path.split('.').last
                          : 'jpg';
                      final permanentFile = File(
                        '${dir.path}/profile_avatar_${DateTime.now().millisecondsSinceEpoch}.$ext',
                      );
                      await File(picked.path).copy(permanentFile.path);
                      // Remove previous copied avatar if inside app docs dir
                      if (_avatarPath.isNotEmpty &&
                          _avatarPath.startsWith(dir.path) &&
                          _avatarPath != permanentFile.path) {
                        final oldFile = File(_avatarPath);
                        if (oldFile.existsSync()) {
                          try {
                            await oldFile.delete();
                          } catch (_) {}
                        }
                      }
                      setState(() => _avatarPath = permanentFile.path);
                      await _saveAll();
                    }
                  } catch (_) {}
                },
                child: _avatarPath.isNotEmpty && File(_avatarPath).existsSync()
                    ? CircleAvatar(
                        radius: 23,
                        backgroundImage: FileImage(File(_avatarPath)),
                      )
                    : const EngineerBrandBadge(size: 46),
              ),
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
                tooltip: 'استوديو الصوتيات / Gym Beats',
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const AudioStudioScreen()),
                ),
                icon: const Icon(Icons.headphones_rounded, color: AppColors.primary),
              ),
              IconButton(
                tooltip: 'مؤقت التمرين الذكي',
                onPressed: () => showSmartGymTimerSheet(context),
                icon: const Icon(Icons.timer_rounded, color: AppColors.accent),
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
          const SizedBox(height: 10),
          // Smart Tools Quick Strip
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                ActionChip(
                  avatar: const Icon(Icons.restaurant_menu_rounded, size: 16, color: AppColors.primary),
                  label: const Text('شنو آكل حسب المتبقي؟'),
                  onPressed: () => showSmartMealSuggesterSheet(
                    context,
                    remainingCal: remainingCal,
                    remainingProtein: (_targetProtein - eatenP).clamp(0, 300),
                    onAddMeal: (m) {
                      setState(() => _meals.add(m));
                      _saveAll();
                    },
                  ),
                ),
                const SizedBox(width: 8),
                ActionChip(
                  avatar: const Icon(Icons.star_rounded, size: 16, color: AppColors.accent),
                  label: const Text('المفضلة'),
                  onPressed: () => showFavoriteMealsSheet(
                    context,
                    onAddMeal: (m) {
                      setState(() => _meals.add(m));
                      _saveAll();
                    },
                  ),
                ),
                const SizedBox(width: 8),
                ActionChip(
                  avatar: const Icon(Icons.pan_tool_rounded, size: 16, color: AppColors.secondary),
                  label: const Text('دليل القياس باليد'),
                  onPressed: () => showPortionGuideSheet(context),
                ),
                const SizedBox(width: 8),
                ActionChip(
                  avatar: const Icon(Icons.table_chart_rounded, size: 16, color: AppColors.purple),
                  label: const Text('جدول الكورس التدريبي'),
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const CourseTableScreen()),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          // رادار الالتزام اليومي (Streak Tracker) في أعلى الشاشة الرئيسية
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppColors.accent.withOpacity(0.22),
                  AppColors.primary.withOpacity(0.16),
                ],
              ),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: AppColors.accent.withOpacity(0.35),
                width: 1,
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: AppColors.accent.withOpacity(0.2),
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: const Text('🔥', style: TextStyle(fontSize: 20)),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        t('رادار الالتزام اليومي', 'Daily Streak Radar'),
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 12.5,
                          color: AppColors.accent,
                        ),
                      ),
                      Text(
                        t(
                          '$_streakDays ${_streakDays == 1 ? 'يوم متتالي' : 'أيام متتالية'} من الالتزام — استمر يا بطل!',
                          '$_streakDays consecutive day(s) — keep it up!',
                        ),
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.18),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    _streakDays >= 7 ? '🏅 وسام البطل' : '⭐ بداية قوية',
                    style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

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

          // 3-Way Top Tab Switcher: الوجبات / التمارين / الصحة
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Row(
              children: [
                _homeTabChip(0, t('الوجبات', 'Meals'), t('طعامك اليومي', 'Daily Food'), Icons.restaurant_menu_rounded),
                _homeTabChip(1, t('التمارين', 'Workouts'), t('نشاط رياضي', 'Activity'), Icons.fitness_center_rounded),
                _homeTabChip(2, t('الصحة', 'Health'), t('بياناتك الحيوية', 'Vitals'), Icons.favorite_rounded),
              ],
            ),
          ),
          const SizedBox(height: 12),

          if (_homeTabIndex == 0) ...[
            Text(t('الوجبات المسجلة', 'Logged Meals'),
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            ...['الفطور', 'الغداء', 'العشاء', 'سناكات'].map((cat) {
              final isSnack = cat == 'سناكات';
              final items = todayMeals.where((m) {
                if (isSnack) return m.category == 'سناكات' || m.category == 'سناك';
                return m.category == cat;
              }).toList();
              final sumCal = items.fold<int>(0, (s, m) => s + m.calories);
              final sumP = items.fold<int>(0, (s, m) => s + m.protein);
              final sumC = items.fold<int>(0, (s, m) => s + m.carbs);
              final sumF = items.fold<int>(0, (s, m) => s + m.fat);

              return Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: ExpansionTile(
                  leading: CircleAvatar(
                    backgroundColor: AppColors.primary.withOpacity(0.16),
                    child: Icon(
                      cat == 'الفطور'
                          ? Icons.wb_sunny_rounded
                          : cat == 'الغداء'
                              ? Icons.lunch_dining_rounded
                              : cat == 'العشاء'
                                  ? Icons.nights_stay_rounded
                                  : Icons.cookie_rounded,
                      color: AppColors.primary,
                      size: 20,
                    ),
                  ),
                  title: Text(cat, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                  subtitle: Text(
                    '$sumCal سعرة | $sumP بروتين | $sumC كارب | $sumF دهون',
                    style: const TextStyle(fontSize: 11.5),
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.add_circle_rounded, color: AppColors.primary, size: 28),
                        tooltip: 'إضافة إلى $cat',
                        onPressed: () => showAddFoodMethodSheet(
                          context,
                          mealCategory: cat,
                          isArabic: widget.isArabic,
                          onAddMeal: (m) {
                            setState(() => _meals.add(m));
                            _saveAll();
                          },
                        ),
                      ),
                      const Icon(Icons.keyboard_arrow_down_rounded),
                    ],
                  ),
                  children: items.isEmpty
                      ? [
                          const Padding(
                            padding: EdgeInsets.fromLTRB(16, 0, 16, 14),
                            child: Text('لا توجد أكلات مسجلة بعد — اضغط + للإضافة',
                                style: TextStyle(color: Colors.grey, fontSize: 12)),
                          ),
                        ]
                      : items.map((m) => ListTile(
                            dense: true,
                            title: Text(m.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                            subtitle: Text('${m.calories} سعرة • P:${m.protein}g C:${m.carbs}g F:${m.fat}g • ${m.time}'),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.edit_outlined, size: 18, color: AppColors.secondary),
                                  onPressed: () => showManualMealDialog(
                                    context,
                                    category: cat,
                                    existing: m,
                                    onSave: (updated) {
                                      setState(() {
                                        final idx = _meals.indexWhere((x) => x.id == m.id);
                                        if (idx != -1) _meals[idx] = updated;
                                      });
                                      _saveAll();
                                    },
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete_outline_rounded, size: 18, color: AppColors.danger),
                                  onPressed: () {
                                    setState(() => _meals.removeWhere((x) => x.id == m.id));
                                    _saveAll();
                                  },
                                ),
                              ],
                            ),
                          )).toList(),
                ),
              );
            }),
          ] else if (_homeTabIndex == 1) ...[
            Card(
              color: AppColors.primary.withOpacity(0.12),
              margin: const EdgeInsets.only(bottom: 10),
              child: ListTile(
                leading: const CircleAvatar(
                  backgroundColor: AppColors.primary,
                  child: Icon(Icons.military_tech_rounded, color: Colors.white),
                ),
                title: const Text(
                  'تمارين العسكريين',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: const Text(
                  'تمارين الإجازة (قاعة المدني) • تمارين المعسكر (ميداني)',
                  style: TextStyle(fontSize: 11.5),
                ),
                trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const MilitaryWorkoutsScreen(),
                  ),
                ),
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(t('تمارين اليوم', "Today's Workouts"),
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                TextButton.icon(
                  onPressed: () => Navigator.push(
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
                  ),
                  icon: const Icon(Icons.add_rounded, size: 18),
                  label: Text(t('إضافة تمرين', 'Add Workout')),
                ),
              ],
            ),
            if (todayEx.isEmpty)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Text(t('لا توجد تمارين مسجلة لليوم بعد.', 'No workouts logged today yet.'),
                      style: const TextStyle(color: Colors.grey)),
                ),
              ),
            ...todayEx.map((ex) => Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => WorkoutDayDetailScreen(
                          workoutId: ex.id,
                          title: ex.title,
                          subtitle: '${ex.type} • ${ex.minutes} د • اضغط لفتح جدول التمارين',
                        ),
                      ),
                    ),
                    leading: Checkbox(
                      value: ex.completed,
                      activeColor: AppColors.primary,
                      onChanged: (_) {
                        setState(() => ex.completed = !ex.completed);
                        _saveAll();
                      },
                    ),
                    title: Text(ex.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text('${ex.type} • ${ex.minutes} د • ${ex.burnedCal} سعرة • اضغط للتفاصيل'),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete_outline_rounded, size: 18),
                      onPressed: () {
                        setState(() => _exercises.removeWhere((x) => x.id == ex.id));
                        _saveAll();
                      },
                    ),
                  ),
                )),
          ] else ...[
            // Water Tracker Card inside الصحة tab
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
            const SizedBox(height: 10),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _sideStat(t('الوزن', 'Weight'), '${_currentWeight.toStringAsFixed(1)} كغ', AppColors.primary),
                    _sideStat(t('الهدف', 'Target'), '${_targetWeight.toStringAsFixed(1)} كغ', AppColors.accent),
                    _sideStat(
                      'BMI',
                      (_currentWeight / ((_height / 100) * (_height / 100))).toStringAsFixed(1),
                      AppColors.purple,
                    ),
                  ],
                ),
              ),
            ),
          ],
          const SizedBox(height: 14),
          // بطاقة معدل شرب الماء اليومي (أسفل الشاشة الرئيسية)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.water_drop_rounded, color: AppColors.secondary),
                      const SizedBox(width: 6),
                      const Expanded(
                        child: Text(
                          'معدل شرب الماء اليومي',
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5),
                        ),
                      ),
                      Text(
                        '\u200F${_waterLiters.toStringAsFixed(2)}\u200F / \u200F${waterGoal.toStringAsFixed(2)}\u200F لتر',
                        style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.secondary, fontSize: 12.5),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: (_waterLiters / waterGoal).clamp(0.0, 1.0),
                      minHeight: 7,
                      color: AppColors.secondary,
                      backgroundColor: Colors.grey.withOpacity(0.2),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () {
                            setState(() => _waterLiters += 0.25);
                            _saveAll();
                          },
                          icon: const Icon(Icons.add_rounded, size: 16),
                          label: const Text('+كوب (250مل)'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () {
                            setState(() => _waterLiters += 0.5);
                            _saveAll();
                          },
                          icon: const Icon(Icons.add_rounded, size: 16),
                          label: const Text('+500 مل'),
                        ),
                      ),
                      IconButton(
                        tooltip: 'تذكير شرب الماء',
                        icon: Icon(
                          _waterReminder ? Icons.notifications_active_rounded : Icons.notifications_off_outlined,
                          color: _waterReminder ? AppColors.secondary : Colors.grey,
                        ),
                        onPressed: () {
                          setState(() => _waterReminder = !_waterReminder);
                          _saveAll();
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          // بطاقة السعرات المحروقة من التمارين (أسفل الشاشة الرئيسية)
          Card(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              child: Row(
                children: [
                  const Icon(Icons.local_fire_department_rounded, color: AppColors.accent, size: 28),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'السعرات المحروقة من التمارين: \u200F$burnedCal\u200F سعرة',
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5),
                        ),
                        const Text(
                          'إضافتها تلقائياً إلى رصيد السعرات اليومي',
                          style: TextStyle(fontSize: 11, color: Colors.grey),
                        ),
                      ],
                    ),
                  ),
                  Switch(
                    value: _addBurnedToGoal,
                    activeColor: AppColors.primary,
                    onChanged: (v) {
                      setState(() => _addBurnedToGoal = v);
                      _saveAll();
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _homeTabChip(int idx, String title, String subtitle, IconData icon) {
    final active = _homeTabIndex == idx;
    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => setState(() => _homeTabIndex = idx),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
          decoration: BoxDecoration(
            color: active ? AppColors.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Column(
            children: [
              Icon(icon, size: 18, color: active ? Colors.white : Colors.grey),
              const SizedBox(height: 2),
              Text(
                title,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: active ? Colors.white : null,
                ),
              ),
              Text(
                subtitle,
                style: TextStyle(
                  fontSize: 9.5,
                  color: active ? Colors.white70 : Colors.grey,
                ),
              ),
            ],
          ),
        ),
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
