import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:video_player/video_player.dart';
import 'package:share_plus/share_plus.dart';
import 'package:http/http.dart' as http;
void main() => runApp(const RiyadiSihiProApp());

class RiyadiSihiProApp extends StatelessWidget {
  const RiyadiSihiProApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'برنامج رياضي صحي',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF0E0F12),
        primaryColor: const Color(0xFF00E676),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF00E676),
          secondary: Color(0xFFFFB300),
          surface: Color(0xFF1A1C20),
        ),
        cardTheme: CardThemeData(
          color: const Color(0xFF1A1C20),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          elevation: 0,
        ),
      ),
      home: const Directionality(textDirection: TextDirection.rtl, child: MainShell()),
    );
  }
}

class EngineerBrandBadge extends StatelessWidget {
  final double size;
  final bool showNameBelow;
  const EngineerBrandBadge({super.key, this.size = 44, this.showNameBelow = false});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: const LinearGradient(colors: [Color(0xFF00E676), Color(0xFF00B0FF)]),
            boxShadow: [BoxShadow(color: const Color(0xFF00E676).withOpacity(0.35), blurRadius: 10)],
          ),
          padding: const EdgeInsets.all(2.5),
          child: ClipOval(
            child: Image.asset(
              'logo.jpg',
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                color: const Color(0xFF14161A),
                alignment: Alignment.center,
                child: const Text('م.هيثم', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFF00E676))),
              ),
            ),
          ),
        ),
        if (showNameBelow) ...[
          const SizedBox(height: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
            decoration: BoxDecoration(
              color: const Color(0xFF00E676).withOpacity(0.15),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFF00E676).withOpacity(0.5)),
            ),
            child: const Text('م. هيثم طاهر حبيب', style: TextStyle(color: Color(0xFF00E676), fontWeight: FontWeight.bold, fontSize: 12)),
          ),
        ]
      ],
    );
  }
}

class MealLog {
  String category;
  String name;
  int calories;
  int protein;
  int carbs;
  int fat;
  String? imagePath;
  String time;

  MealLog({required this.category, required this.name, required this.calories, required this.protein, required this.carbs, required this.fat, this.imagePath, required this.time});

  Map<String, dynamic> toJson() => {'category': category, 'name': name, 'calories': calories, 'protein': protein, 'carbs': carbs, 'fat': fat, 'imagePath': imagePath, 'time': time};

  factory MealLog.fromJson(Map<String, dynamic> j) => MealLog(category: j['category'], name: j['name'], calories: j['calories'], protein: j['protein'], carbs: j['carbs'], fat: j['fat'], imagePath: j['imagePath'], time: j['time'] ?? '');
}

class CustomExercise {
  String day;
  String title;
  String type;
  String intensity;
  int minutes;
  int burnedCal;
  String setsReps;
  String mediaPath;
  bool isVideo;
  bool completed;

  CustomExercise({required this.day, required this.title, required this.type, required this.intensity, required this.minutes, required this.burnedCal, required this.setsReps, required this.mediaPath, required this.isVideo, this.completed = false});

  Map<String, dynamic> toJson() => {'day': day, 'title': title, 'type': type, 'intensity': intensity, 'minutes': minutes, 'burnedCal': burnedCal, 'setsReps': setsReps, 'mediaPath': mediaPath, 'isVideo': isVideo, 'completed': completed};

  factory CustomExercise.fromJson(Map<String, dynamic> j) => CustomExercise(day: j['day'] ?? 'الكل', title: j['title'], type: j['type'], intensity: j['intensity'] ?? 'متوسط', minutes: j['minutes'] ?? 30, burnedCal: j['burnedCal'] ?? 150, setsReps: j['setsReps'] ?? '', mediaPath: j['mediaPath'] ?? '', isVideo: j['isVideo'] ?? false, completed: j['completed'] ?? false);
}
class MainShell extends StatefulWidget {
  const MainShell({super.key});
  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  bool _isArabic = true;
  bool _isLoading = true;
  bool _profileCompleted = false;
  int _tabIndex = 0;
  int _selectedDayIndex = 3;
  String _userName = '';
  String _gender = 'male';
  int _age = 0;
  double _height = 0.0;
  double _currentWeight = 0.0;
  double _targetWeight = 0.0;
  String _activityLevel = 'خفيف';
  String _dietType = 'عادي اكل كل شي';

  int _targetCal = 0;
  int _targetProtein = 0;
  int _targetCarbs = 0;
  int _targetFat = 0;

  double _waterLiters = 0.0;
  int _streakDays = 1;
  bool _addBurnedToGoal = false;
  List<MealLog> _meals = [];
  List<CustomExercise> _exercises = [];
  List<Map<String, dynamic>> _weightHistory = [];

  String t(String ar, String en) => _isArabic ? ar : en;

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
      _isArabic = p.getBool('isArabic') ?? true;
      _profileCompleted = savedDone && savedName.trim().isNotEmpty;
      _userName = savedName;
      _gender = p.getString('gender') ?? 'male';
      _age = p.getInt('age') ?? 0;
      _height = p.getDouble('height') ?? 0.0;
      _currentWeight = p.getDouble('currentWeight') ?? 0.0;
      _targetWeight = p.getDouble('targetWeight') ?? 0.0;
      _activityLevel = p.getString('activityLevel') ?? 'خفيف';
      _dietType = p.getString('dietType') ?? 'عادي اكل كل شي';
      _targetCal = p.getInt('targetCal') ?? 0;
      _targetProtein = p.getInt('targetProtein') ?? 0;
      _targetCarbs = p.getInt('targetCarbs') ?? 0;
      _targetFat = p.getInt('targetFat') ?? 0;
      _waterLiters = p.getDouble('waterLiters') ?? 0.0;
      _streakDays = p.getInt('streakDays') ?? 1;
      _addBurnedToGoal = p.getBool('addBurnedToGoal') ?? false;

      final mStr = p.getString('meals_v2');
      if (mStr != null) _meals = (jsonDecode(mStr) as List).map((e) => MealLog.fromJson(e)).toList();

      final eStr = p.getString('exercises_v2');
      if (eStr != null) _exercises = (jsonDecode(eStr) as List).map((e) => CustomExercise.fromJson(e)).toList();

      final wStr = p.getString('weights_v2');
      if (wStr != null) _weightHistory = List<Map<String, dynamic>>.from(jsonDecode(wStr));
      if (_profileCompleted && _weightHistory.isEmpty && _currentWeight > 0) {
        _weightHistory.add({'date': 'البداية', 'weight': _currentWeight});
      }
      _isLoading = false;
    });
  }

  Future<void> _saveAll() async {
    final p = await SharedPreferences.getInstance();
    await p.setBool('isArabic', _isArabic);
    await p.setBool('profileCompleted', _profileCompleted);
    await p.setString('userName', _userName);
    await p.setString('gender', _gender);
    await p.setInt('age', _age);
    await p.setDouble('height', _height);
    await p.setDouble('currentWeight', _currentWeight);
    await p.setDouble('targetWeight', _targetWeight);
    await p.setString('activityLevel', _activityLevel);
    await p.setString('dietType', _dietType);
    await p.setInt('targetCal', _targetCal);
    await p.setInt('targetProtein', _targetProtein);
    await p.setInt('targetCarbs', _targetCarbs);
    await p.setInt('targetFat', _targetFat);
    await p.setDouble('waterLiters', _waterLiters);
    await p.setInt('streakDays', _streakDays);
    await p.setBool('addBurnedToGoal', _addBurnedToGoal);
    await p.setString('meals_v2', jsonEncode(_meals.map((e) => e.toJson()).toList()));
    await p.setString('exercises_v2', jsonEncode(_exercises.map((e) => e.toJson()).toList()));
    await p.setString('weights_v2', jsonEncode(_weightHistory));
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
      _waterLiters = 0.0;
      _streakDays = 1;
      _meals = [];
      _exercises = [];
      _weightHistory = [
        {'date': _isArabic ? 'البداية' : 'Start', 'weight': currentWeight},
      ];
      _tabIndex = 0;
      _profileCompleted = true;
    });
    await _saveAll();
  }

  Future<void> _resetUserProfile() async {
    final p = await SharedPreferences.getInstance();
    await p.clear();
    setState(() {
      _profileCompleted = false;
      _userName = '';
      _gender = 'male';
      _age = 0;
      _height = 0.0;
      _currentWeight = 0.0;
      _targetWeight = 0.0;
      _activityLevel = 'خفيف';
      _targetCal = 0;
      _targetProtein = 0;
      _targetCarbs = 0;
      _targetFat = 0;
      _waterLiters = 0.0;
      _streakDays = 1;
      _meals = [];
      _exercises = [];
      _weightHistory = [];
      _tabIndex = 0;
    });
  }

  int get _consumedCal => _meals.fold(0, (s, m) => s + m.calories);
  int get _consumedProtein => _meals.fold(0, (s, m) => s + m.protein);
  int get _consumedCarbs => _meals.fold(0, (s, m) => s + m.carbs);
  int get _consumedFat => _meals.fold(0, (s, m) => s + m.fat);
  int get _burnedCal => _exercises.where((e) => e.completed).fold(0, (s, e) => s + e.burnedCal);
  int get _totalExerciseMins => _exercises.where((e) => e.completed).fold(0, (s, e) => s + e.minutes);
  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        backgroundColor: Color(0xFF0E0F12),
        body: Center(child: CircularProgressIndicator(color: Color(0xFF00E676))),
      );
    }

    if (!_profileCompleted) {
      return OnboardingScreen(
        isArabic: _isArabic,
        onToggleLanguage: () {
          setState(() => _isArabic = !_isArabic);
          _saveAll();
        },
        onComplete: _completeOnboarding,
      );
    }

    final pages = [
      _buildMainDashboardPage(),
      _buildMomentsPage(),
      _buildMyPlansPage(),
      _buildAnalyticsPage(),
      _buildSettingsAndCalcPage(),
    ];

    return Directionality(
      textDirection: _isArabic ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: const Color(0xFF0E0F12),
          elevation: 0,
          leadingWidth: 110,
          leading: Row(
            children: [
              const SizedBox(width: 10),
              const EngineerBrandBadge(size: 38),
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(color: const Color(0xFF1A1C20), borderRadius: BorderRadius.circular(14)),
                child: Row(
                  children: [
                    const Icon(Icons.local_fire_department, color: Colors.orangeAccent, size: 18),
                    const SizedBox(width: 3),
                    Text('$_streakDays', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                  ],
                ),
              ),
            ],
          ),
          title: Text(t('برنامج رياضي صحي', 'Healthy Fitness App'), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17)),
          centerTitle: true,
          actions: [
                        IconButton(
              icon: const Icon(Icons.smart_toy_rounded, color: Color(0xFF00E676)),
              onPressed: () => showModalBottomSheet(
                context: context,
                isScrollControlled: true,
                backgroundColor: const Color(0xFF1A1C20),
                shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
                builder: (_) => AIChatSheet(
                  isArabic: _isArabic,
                  userContext: 'المستخدم: $_userName، الوزن: $_currentWeight كج، الهدف: $_targetWeight كج، السعرات المتبقية اليوم: ${(_targetCal - _consumedCal).clamp(0, 9999)} سعرة، البروتين المتبقي: ${(_targetProtein - _consumedProtein).clamp(0, 999)} غرام.',
                ),
              ),
            ),

            TextButton(
              onPressed: () {
                setState(() => _isArabic = !_isArabic);
                _saveAll();
              },
              child: Text(_isArabic ? 'EN' : 'عربي', style: const TextStyle(color: Color(0xFF00E676), fontWeight: FontWeight.bold)),
            ),
            IconButton(
              icon: const Icon(Icons.info_outline, color: Color(0xFF00E676)),
              onPressed: _showAboutDialog,
            ),
          ],
        ),
        body: pages[_tabIndex],
        floatingActionButton: FloatingActionButton(
          backgroundColor: Colors.white,
          foregroundColor: Colors.black,
          shape: const CircleBorder(),
          onPressed: _showQuickActionMenu,
          child: const Icon(Icons.add, size: 32),
        ),
        floatingActionButtonLocation: FloatingActionButtonLocation.endDocked,
        bottomNavigationBar: BottomNavigationBar(
          currentIndex: _tabIndex,
          type: BottomNavigationBarType.fixed,
          backgroundColor: const Color(0xFF14161A),
          selectedItemColor: const Color(0xFF00E676),
          unselectedItemColor: Colors.grey,
          selectedFontSize: 11,
          unselectedFontSize: 11,
          onTap: (i) => setState(() => _tabIndex = i),
          items: [
            BottomNavigationBarItem(icon: const Icon(Icons.home_filled), label: t('الرئيسية', 'Home')),
            BottomNavigationBarItem(icon: const Icon(Icons.camera_alt_outlined), label: t('لحظاتي', 'Moments')),
            BottomNavigationBarItem(icon: const Icon(Icons.calendar_month_outlined), label: t('خططي', 'Plans')),
            BottomNavigationBarItem(icon: const Icon(Icons.bar_chart_rounded), label: t('التحليلات', 'Analytics')),
            BottomNavigationBarItem(icon: const Icon(Icons.settings_outlined), label: t('الإعدادات', 'Settings')),
          ],
        ),
      ),
    );
  }
  Widget _buildMainDashboardPage() {
    int effectiveTarget = _targetCal + (_addBurnedToGoal ? _burnedCal : 0);
    int remainingCal = (effectiveTarget - _consumedCal).clamp(0, 99999);
    double calProgress = (_consumedCal / (effectiveTarget == 0 ? 1 : effectiveTarget)).clamp(0.0, 1.0);

    int remProtein = (_targetProtein - _consumedProtein).clamp(0, 9999);
    int remCarbs = (_targetCarbs - _consumedCarbs).clamp(0, 9999);
    int remFat = (_targetFat - _consumedFat).clamp(0, 9999);

    final days = _isArabic
        ? ['السبت', 'الأحد', 'الإثنين', 'اليوم', 'الأربعاء', 'الخميس', 'الجمعة']
        : ['Sat', 'Sun', 'Mon', 'Today', 'Wed', 'Thu', 'Fri'];
    final nums = ['18', '19', '20', '21', '22', '23', '24'];

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 90),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: 68,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: days.length,
              itemBuilder: (ctx, i) {
                bool isSel = _selectedDayIndex == i;
                return GestureDetector(
                  onTap: () => setState(() => _selectedDayIndex = i),
                  child: Container(
                    width: 54,
                    margin: const EdgeInsets.only(left: 8),
                    decoration: BoxDecoration(
                      color: isSel ? const Color(0xFF1A1C20) : Colors.transparent,
                      borderRadius: BorderRadius.circular(16),
                      border: isSel ? Border.all(color: Colors.blueAccent, width: 1.5) : null,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(days[i], style: TextStyle(fontSize: 11, color: isSel ? Colors.white : Colors.grey)),
                        const SizedBox(height: 6),
                        CircleAvatar(
                          radius: 14,
                          backgroundColor: isSel ? Colors.blueAccent : const Color(0xFF1A1C20),
                          child: Text(nums[i], style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white)),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 12),

          SmartCoachBanner(
            isArabic: _isArabic,
            remainingCal: remainingCal,
            remainingProtein: remProtein,
            waterLiters: _waterLiters,
            completedWorkouts: _exercises.where((e) => e.completed).length,
            totalMeals: _meals.length,
          ),
          const SizedBox(height: 12),

          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(color: const Color(0xFF1A1C20), borderRadius: BorderRadius.circular(22)),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox(
                      width: 66,
                      height: 66,
                      child: CircularProgressIndicator(value: calProgress, strokeWidth: 6, backgroundColor: Colors.grey.shade800, color: const Color(0xFF00E676)),
                    ),
                    const Icon(Icons.local_fire_department, color: Colors.orangeAccent, size: 28),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text('$remainingCal', style: const TextStyle(fontSize: 36, fontWeight: FontWeight.bold, color: Colors.white)),
                    Text(t('السعرات المتبقية', 'Remaining Calories'), style: const TextStyle(color: Colors.grey, fontSize: 14)),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          Row(
            children: [
              Expanded(child: _MacroFlipCard(title: t('البروتين\nالمتبقي', 'Protein\nLeft'), remaining: remProtein, consumed: _consumedProtein, target: _targetProtein, icon: '🥚', color: const Color(0xFFFF7043), isArabic: _isArabic)),
              const SizedBox(width: 10),
              Expanded(child: _MacroFlipCard(title: t('الكارب\nالمتبقي', 'Carbs\nLeft'), remaining: remCarbs, consumed: _consumedCarbs, target: _targetCarbs, icon: '🌾', color: const Color(0xFFFFCA28), isArabic: _isArabic)),
              const SizedBox(width: 10),
              Expanded(child: _MacroFlipCard(title: t('الدهون\nالمتبقي', 'Fat\nLeft'), remaining: remFat, consumed: _consumedFat, target: _targetFat, icon: '🧈', color: const Color(0xFF42A5F5), isArabic: _isArabic)),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(child: _quickNavBox(t('الوجبات', 'Meals'), t('طعامك اليومي', 'Daily food'), Icons.restaurant_menu, Colors.blueAccent, () => _showAddMealOptions('الفطور'))),
              const SizedBox(width: 8),
              Expanded(child: _quickNavBox(t('التمارين', 'Workouts'), t('نشاط رياضي', 'Activity'), Icons.fitness_center, Colors.amber, () => setState(() => _tabIndex = 2))),
              const SizedBox(width: 8),
              Expanded(child: _quickNavBox(t('الصحة', 'Health'), t('بياناتك الحيوية', 'Vitals'), Icons.monitor_heart, Colors.pinkAccent, () => setState(() => _tabIndex = 3))),
            ],
          ),
          const SizedBox(height: 20),

          Text(t('الوجبات المسجلة', 'Logged Meals'), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          _mealCategoryTile('الفطور', 'Breakfast', '☀️'),
          _mealCategoryTile('الغداء', 'Lunch', '🍽️'),
          _mealCategoryTile('العشاء', 'Dinner', '🍱'),
          _mealCategoryTile('سناكات', 'Snacks', '🍪'),
          const SizedBox(height: 20),

          Text(t('التمارين المسجلة', 'Logged Workouts'), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: const Color(0xFF1A1C20), borderRadius: BorderRadius.circular(18)),
            child: Column(
              children: [
                Row(
                  children: [
                    IconButton(
                      icon: const CircleAvatar(backgroundColor: Color(0xFF2A2D34), child: Icon(Icons.add, color: Colors.white)),
                      onPressed: () => setState(() => _tabIndex = 2),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(t('إجمالي اليوم', 'Daily Total'), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                          Text('$_burnedCal ${t('سعرة', 'kcal')} • $_totalExerciseMins ${t('دقيقة تمرين', 'min workout')}', style: const TextStyle(color: Colors.grey, fontSize: 13)),
                        ],
                      ),
                    ),
                    const Text('🏋️', style: TextStyle(fontSize: 28)),
                  ],
                ),
                const Divider(color: Colors.white12, height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Switch(
                      value: _addBurnedToGoal,
                      activeColor: const Color(0xFF00E676),
                      onChanged: (v) {
                        setState(() => _addBurnedToGoal = v);
                        _saveAll();
                      },
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(t('السعرات المحروقة', 'Burned Calories'), style: const TextStyle(fontWeight: FontWeight.bold)),
                          Text(t('نضيف السعرات اللي حرقتها لهدفك اليومي', 'Add burned calories to daily goal'), style: const TextStyle(color: Colors.grey, fontSize: 11)),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          Text(t('البيانات الحيوية', 'Vital Data'), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: const Color(0xFF1A1C20), borderRadius: BorderRadius.circular(18)),
            child: Row(
              children: [
                ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.blueAccent, foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                  onPressed: _showAddWaterSheet,
                  child: Text(t('إضافة ماء', 'Add Water')),
                ),
                const Spacer(),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text('${_waterLiters.toStringAsFixed(2)} ${t('لتر', 'L')}', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                    Text(t('الماء المستهلك', 'Water Consumed'), style: const TextStyle(color: Colors.grey, fontSize: 12)),
                  ],
                ),
                const SizedBox(width: 12),
                const CircleAvatar(backgroundColor: Color(0xFF252830), child: Icon(Icons.water_drop, color: Colors.lightBlueAccent)),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: const Color(0xFF1A1C20), borderRadius: BorderRadius.circular(18)),
            child: Row(
              children: [
                OutlinedButton.icon(
                  onPressed: _showAddWeightDialog,
                  icon: const Icon(Icons.add, size: 18),
                  label: Text(t('تسجيل', 'Log')),
                ),
                const Spacer(),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text('${_currentWeight.toStringAsFixed(1)} ${t('كج', 'kg')}', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                    Text('${t('الهدف', 'Goal')}: ${_targetWeight.toStringAsFixed(1)} ${t('كج', 'kg')}', style: const TextStyle(color: Color(0xFF00E676), fontSize: 12)),
                  ],
                ),
                const SizedBox(width: 12),
                const CircleAvatar(backgroundColor: Color(0xFF252830), child: Icon(Icons.monitor_weight, color: Colors.amber)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _quickNavBox(String title, String sub, IconData icon, Color c, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
        decoration: BoxDecoration(color: const Color(0xFF1A1C20), borderRadius: BorderRadius.circular(16)),
        child: Column(
          children: [
            Icon(icon, color: c, size: 26),
            const SizedBox(height: 6),
            Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
            Text(sub, style: const TextStyle(color: Colors.grey, fontSize: 10), textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }

  Widget _mealCategoryTile(String catAr, String catEn, String emoji) {
    final catMeals = _meals.where((m) => m.category == catAr).toList();
    int cals = catMeals.fold(0, (s, m) => s + m.calories);
    int prot = catMeals.fold(0, (s, m) => s + m.protein);
    int carb = catMeals.fold(0, (s, m) => s + m.carbs);
    int fat = catMeals.fold(0, (s, m) => s + m.fat);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(color: const Color(0xFF1A1C20), borderRadius: BorderRadius.circular(18)),
      child: ExpansionTile(
        leading: IconButton(
          icon: const CircleAvatar(radius: 16, backgroundColor: Color(0xFF2A2D34), child: Icon(Icons.add, color: Colors.white, size: 18)),
          onPressed: () => _showAddMealOptions(catAr),
        ),
        title: Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(t(catAr, catEn), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                Text('$cals ${t('سعرة', 'kcal')} • ${prot}g P | ${carb}g C | ${fat}g F', style: const TextStyle(color: Colors.grey, fontSize: 11)),
              ],
            ),
            const SizedBox(width: 10),
            Text(emoji, style: const TextStyle(fontSize: 26)),
          ],
        ),
        children: catMeals.map((m) => ListTile(
          title: Text(m.name),
          subtitle: Text('${m.calories} kcal (${m.protein}p / ${m.carbs}c / ${m.fat}f)'),
          trailing: IconButton(
            icon: const Icon(Icons.delete_outline, color: Colors.redAccent, size: 20),
            onPressed: () {
              setState(() => _meals.remove(m));
              _saveAll();
            },
          ),
        )).toList(),
      ),
    );
  }
  Widget _buildMyPlansPage() {
    final weekDays = ['السبت', 'الأحد', 'الإثنين', 'الثلاثاء', 'الأربعاء', 'الخميس', 'الجمعة'];
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 90),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF00E676), foregroundColor: Colors.black, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
                onPressed: _showAddExerciseModal,
                icon: const Icon(Icons.add),
                label: Text(t('إضافة تمرين / كورس', 'Add Workout'), style: const TextStyle(fontWeight: FontWeight.bold)),
              ),
              Text(t('جدول تماريني وكورساتي', 'My Workout Schedule'), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: const Color(0xFF1A1C20), borderRadius: BorderRadius.circular(16)),
            child: Row(
              children: [
                const Text('💡', style: TextStyle(fontSize: 22)),
                const SizedBox(width: 10),
                Expanded(child: Text(t('أضف تمارينك لكل يوم (مشي، كارديو، قوة) وارفع صور أو فيديوهات توضيحية للحركة بدون الحاجة للإنترنت.', 'Add daily workouts (walk, cardio, strength) with photos or videos offline.'), style: const TextStyle(color: Colors.grey, fontSize: 12))),
              ],
            ),
          ),
          const SizedBox(height: 16),
          ...weekDays.map((dayName) {
            final dayEx = _exercises.where((e) => e.day == dayName).toList();
            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(color: const Color(0xFF1A1C20), borderRadius: BorderRadius.circular(18)),
              child: ExpansionTile(
                initiallyExpanded: dayEx.isNotEmpty,
                title: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: dayEx.isEmpty ? Colors.white10 : const Color(0xFF00E676).withOpacity(0.2),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(dayEx.isEmpty ? t('يوم راحة 😴', 'Rest Day 😴') : '${dayEx.length} ${t('تمارين 💪', 'Workouts 💪')}', style: TextStyle(fontSize: 12, color: dayEx.isEmpty ? Colors.grey : const Color(0xFF00E676), fontWeight: FontWeight.bold)),
                    ),
                    Text(dayName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  ],
                ),
                children: [
                  if (dayEx.isEmpty)
                    Padding(
                      padding: const EdgeInsets.all(14),
                      child: TextButton.icon(
                        onPressed: () => _showAddExerciseModal(defaultDay: dayName),
                        icon: const Icon(Icons.add_circle_outline, color: Color(0xFF00E676)),
                        label: Text('${t('أضف تمرين ليوم', 'Add workout for')} $dayName', style: const TextStyle(color: Color(0xFF00E676))),
                      ),
                    ),
                  ...dayEx.map((ex) => Column(
                    children: [
                      if (ex.mediaPath.isNotEmpty && File(ex.mediaPath).existsSync())
                        ex.isVideo
                            ? _InlineVideoPlayer(path: ex.mediaPath)
                            : Image.file(File(ex.mediaPath), height: 190, width: double.infinity, fit: BoxFit.cover),
                      ListTile(
                        leading: Checkbox(
                          value: ex.completed,
                          activeColor: const Color(0xFF00E676),
                          onChanged: (v) {
                            setState(() => ex.completed = v ?? false);
                            _saveAll();
                          },
                        ),
                        title: Text(ex.title, style: TextStyle(fontWeight: FontWeight.bold, decoration: ex.completed ? TextDecoration.lineThrough : null)),
                        subtitle: Text('${ex.type} • ${ex.minutes} min • ${ex.setsReps}', style: const TextStyle(fontSize: 12, color: Color(0xFF00E676))),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.timer, color: Colors.amber),
                              onPressed: () => showModalBottomSheet(
                                context: context,
                                backgroundColor: const Color(0xFF1A1C20),
                                builder: (_) => RestTimerModal(exerciseName: ex.title, isArabic: _isArabic),
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                              onPressed: () {
                                setState(() => _exercises.remove(ex));
                                _saveAll();
                              },
                            ),
                          ],
                        ),
                      ),
                    ],
                  )),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
  Widget _buildMomentsPage() {
    final photoMeals = _meals.where((m) => m.imagePath != null && File(m.imagePath!).existsSync()).toList();
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(t('لحظاتي ويومياتي الغذائية 📸', 'Food Moments 📸'), style: const TextStyle(fontSize: 19, fontWeight: FontWeight.bold)),
          const SizedBox(height: 6),
          Text(t('صوّر وجباتك واحفظ ذكريات التزامك الصحي', 'Snap your meals and track progress'), style: const TextStyle(color: Colors.grey, fontSize: 13)),
          const SizedBox(height: 16),
          Expanded(
            child: photoMeals.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.camera_alt_outlined, size: 64, color: Colors.grey),
                        const SizedBox(height: 12),
                        Text(t('لا توجد صور وجبات مسجلة بعد', 'No meal photos yet'), style: const TextStyle(color: Colors.grey)),
                        const SizedBox(height: 12),
                        ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF00E676), foregroundColor: Colors.black),
                          onPressed: () => _showAddMealOptions('الغداء'),
                          icon: const Icon(Icons.camera_alt),
                          label: Text(t('صوّر وجبتك الآن', 'Add Meal Photo')),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    itemCount: photoMeals.length,
                    itemBuilder: (ctx, i) {
                      final m = photoMeals[i];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 14),
                        clipBehavior: Clip.antiAlias,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Image.file(File(m.imagePath!), height: 200, width: double.infinity, fit: BoxFit.cover),
                            Padding(
                              padding: const EdgeInsets.all(12),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text('${m.name} (${m.category})', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                                  const SizedBox(height: 4),
                                  Text('${m.calories} kcal • ${m.protein}g P • ${m.carbs}g C • ${m.fat}g F', style: const TextStyle(color: Color(0xFF00E676), fontSize: 12)),
                                ],
                              ),
                            )
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildAnalyticsPage() {
    double heightM = _height / 100.0;
    double bmi = heightM > 0 ? (_currentWeight / (heightM * heightM)) : 0;
    String bmiStatus = bmi < 18.5
        ? t('نقص في الوزن', 'Underweight')
        : (bmi < 25 ? t('وزن مثالي وصحي ✅', 'Healthy Weight ✅') : (bmi < 30 ? t('زيادة معتدلة', 'Overweight') : t('سمنة - تحتاج تنشيف', 'Obese')));

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 90),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(t('التحليلات ومؤشرات التقدم 📊', 'Analytics & Progress 📊'), style: const TextStyle(fontSize: 19, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(color: const Color(0xFF1A1C20), borderRadius: BorderRadius.circular(20)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(t('مؤشر كتلة الجسم (BMI)', 'Body Mass Index (BMI)'), style: const TextStyle(color: Colors.grey, fontSize: 13)),
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(color: Colors.orangeAccent.withOpacity(0.2), borderRadius: BorderRadius.circular(12)),
                      child: Text(bmiStatus, style: const TextStyle(color: Colors.orangeAccent, fontWeight: FontWeight.bold, fontSize: 12)),
                    ),
                    Text(bmi.toStringAsFixed(1), style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold)),
                  ],
                ),
                const SizedBox(height: 14),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: (bmi / 40.0).clamp(0.0, 1.0),
                    minHeight: 8,
                    backgroundColor: Colors.grey.shade800,
                    color: const Color(0xFF00E676),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(color: const Color(0xFF1A1C20), borderRadius: BorderRadius.circular(20)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(t('سجل قياسات الوزن', 'Weight History'), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                const SizedBox(height: 10),
                ..._weightHistory.reversed.map((w) => ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Text('${w['weight']} kg', style: const TextStyle(color: Color(0xFF00E676), fontWeight: FontWeight.bold, fontSize: 16)),
                  title: Text(w['date'].toString(), textAlign: TextAlign.right),
                )),
              ],
            ),
          ),
        ],
      ),
    );
  }
  Widget _buildSettingsAndCalcPage() {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 90),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(t('الإعدادات وحاسبة السعرات', 'Settings & Calculator'), style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: const Color(0xFF1A1C20), borderRadius: BorderRadius.circular(20)),
            child: Row(
              children: [
                IconButton(icon: const Icon(Icons.edit, color: Color(0xFF00E676)), onPressed: _showEditProfileDialog),
                const Spacer(),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(_userName, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    const Text('م. هيثم طاهر حبيب • برنامج رياضي صحي', style: TextStyle(color: Color(0xFF00E676), fontSize: 12)),
                  ],
                ),
                const SizedBox(width: 12),
                const EngineerBrandBadge(size: 56),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: const Color(0xFF1A1C20), borderRadius: BorderRadius.circular(20)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    TextButton.icon(
                      onPressed: _showAccurateCalorieCalculatorSheet,
                      icon: const Icon(Icons.calculate, color: Colors.blueAccent, size: 18),
                      label: Text(t('حاسبة دقيقة <', 'Calculator <'), style: const TextStyle(color: Colors.blueAccent, fontWeight: FontWeight.bold)),
                    ),
                    Text(t('هدفي وسعراتي اليومية 🎯', 'Daily Target 🎯'), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  ],
                ),
                const Divider(color: Colors.white12),
                _infoRow(t('الوزن المستهدف', 'Goal Weight'), '${_targetWeight.toStringAsFixed(1)} kg'),
                _infoRow(t('السعرات اليومية', 'Daily Calories'), '$_targetCal kcal'),
                _infoRow(t('مستوى النشاط', 'Activity'), _activityLevel),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _miniMacro(t('دهون', 'Fat'), '${_targetFat}g', Colors.blueAccent),
                    _miniMacro(t('كارب', 'Carbs'), '${_targetCarbs}g', Colors.amber),
                    _miniMacro(t('بروتين', 'Protein'), '${_targetProtein}g', Colors.deepOrangeAccent),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: const Color(0xFF1A1C20), borderRadius: BorderRadius.circular(20)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(t('الربط الاجتماعي ونشر التطبيق 🌐', 'Social & Share 🌐'), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                const SizedBox(height: 10),
                _socialLoginTile('Google', Icons.g_mobiledata, Colors.redAccent),
                _socialLoginTile('Facebook', Icons.facebook, Colors.blueAccent),
                _socialLoginTile('Instagram / TikTok', Icons.share, Colors.purpleAccent),
                const SizedBox(height: 12),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF00E676), foregroundColor: Colors.black, minimumSize: const Size(double.infinity, 48)),
                  onPressed: () => Share.share('حمّل تطبيق (برنامج رياضي صحي) المجاني لوجه الله تعالى - تصميم وتطوير م. هيثم طاهر حبيب!'),
                  icon: const Icon(Icons.volunteer_activism),
                  label: Text(t('انشر البرنامج لوجه الله تعالى', 'Share Free App'), style: const TextStyle(fontWeight: FontWeight.bold)),
                ),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.redAccent,
                    side: const BorderSide(color: Colors.redAccent),
                    minimumSize: const Size(double.infinity, 44),
                  ),
                  onPressed: () async {
                    final confirm = await showDialog<bool>(
                      context: context,
                      builder: (ctx) => Directionality(
                        textDirection: _isArabic ? TextDirection.rtl : TextDirection.ltr,
                        child: AlertDialog(
                          backgroundColor: const Color(0xFF1A1C20),
                          title: Text(t('إعادة تعيين بيانات التطبيق', 'Reset App Data')),
                          content: Text(t('سيتم مسح جميع البيانات الحالية والعودة إلى شاشة إدخال بيانات مستخدم جديد فارغة. هل أنت متأكد؟', 'All current data will be cleared and you will return to the empty new user setup screen. Continue?')),
                          actions: [
                            TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(t('إلغاء', 'Cancel'))),
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent, foregroundColor: Colors.white),
                              onPressed: () => Navigator.pop(ctx, true),
                              child: Text(t('نعم، مسح والبدء من جديد', 'Reset')),
                            ),
                          ],
                        ),
                      ),
                    );
                    if (confirm == true) await _resetUserProfile();
                  },
                  icon: const Icon(Icons.restart_alt),
                  label: Text(t('إعادة تعيين البيانات (مستخدم جديد)', 'Reset Data (New User)')),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoRow(String label, String val) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(val, style: const TextStyle(fontWeight: FontWeight.bold)),
          Text(label, style: const TextStyle(color: Colors.grey)),
        ],
      ),
    );
  }

  Widget _miniMacro(String label, String val, Color c) {
    return Column(
      children: [
        Text(val, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: c)),
        Text(label, style: const TextStyle(color: Colors.grey, fontSize: 12)),
      ],
    );
  }

  Widget _socialLoginTile(String title, IconData icon, Color c) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon, color: c, size: 28),
      title: Text('${t('تسجيل الدخول عبر', 'Sign in with')} $title', style: const TextStyle(fontSize: 14)),
      trailing: const Icon(Icons.chevron_left, color: Colors.grey),
      onTap: _showEditProfileDialog,
    );
  }
  void _showAccurateCalorieCalculatorSheet() {
    String calcGender = _gender;
    final ageC = TextEditingController(text: '$_age');
    final heightC = TextEditingController(text: '${_height.toInt()}');
    final weightC = TextEditingController(text: '${_currentWeight.toInt()}');
    double actFactor = 1.25;
    int? maintainCal;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF1A1C20),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModal) => Directionality(
          textDirection: _isArabic ? TextDirection.rtl : TextDirection.ltr,
          child: Padding(
            padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom + 20, left: 20, right: 20, top: 20),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(t('حاسبة السعرات والماكروز الدقيقة 🎯', 'Accurate Calorie Calculator 🎯'), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(child: ChoiceChip(label: Center(child: Text(t('ذكر 👨', 'Male 👨'))), selected: calcGender == 'male', selectedColor: const Color(0xFF00E676), labelStyle: TextStyle(color: calcGender == 'male' ? Colors.black : Colors.white), onSelected: (_) => setModal(() => calcGender = 'male'))),
                      const SizedBox(width: 10),
                      Expanded(child: ChoiceChip(label: Center(child: Text(t('أنثى 👩', 'Female 👩'))), selected: calcGender == 'female', selectedColor: const Color(0xFF00E676), labelStyle: TextStyle(color: calcGender == 'female' ? Colors.black : Colors.white), onSelected: (_) => setModal(() => calcGender = 'female'))),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(child: TextField(controller: ageC, keyboardType: TextInputType.number, decoration: InputDecoration(labelText: t('العمر', 'Age'), border: const OutlineInputBorder()))),
                      const SizedBox(width: 8),
                      Expanded(child: TextField(controller: heightC, keyboardType: TextInputType.number, decoration: InputDecoration(labelText: t('الطول (سم)', 'Height'), border: const OutlineInputBorder()))),
                      const SizedBox(width: 8),
                      Expanded(child: TextField(controller: weightC, keyboardType: TextInputType.number, decoration: InputDecoration(labelText: t('الوزن (كج)', 'Weight'), border: const OutlineInputBorder()))),
                    ],
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<double>(
                    value: actFactor,
                    decoration: InputDecoration(labelText: t('مستوى النشاط', 'Activity Level'), border: const OutlineInputBorder()),
                    items: [
                      DropdownMenuItem(value: 1.15, child: Text(t('خامل (مكتبي)', 'Sedentary'))),
                      DropdownMenuItem(value: 1.25, child: Text(t('ع الخفيف (1-3 أيام)', 'Light (1-3 days)'))),
                      DropdownMenuItem(value: 1.38, child: Text(t('رياضي منتظم (3-5 أيام)', 'Moderate (3-5 days)'))),
                      DropdownMenuItem(value: 1.50, child: Text(t('رياضي محترف (يومياً)', 'Active (Daily)'))),
                    ],
                    onChanged: (v) => setModal(() => actFactor = v!),
                  ),
                  const SizedBox(height: 14),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF00E676), foregroundColor: Colors.black, minimumSize: const Size(double.infinity, 46)),
                    onPressed: () {
                      final a = double.tryParse(ageC.text) ?? 30;
                      final h = double.tryParse(heightC.text) ?? 170;
                      final w = double.tryParse(weightC.text) ?? 75;
                      double bmr = (10 * w) + (6.25 * h) - (5 * a) + (calcGender == 'male' ? 5 : -161);
                      setModal(() => maintainCal = (bmr * actFactor).round());
                    },
                    child: Text(t('احسب سعراتي بدقة', 'Calculate Now'), style: const TextStyle(fontWeight: FontWeight.bold)),
                  ),
                  if (maintainCal != null) ...[
                    const SizedBox(height: 14),
                    _calcResultTile(t('نزول الوزن (تنشيف ذكي) 🔥', 'Fat Loss (Cut) 🔥'), (maintainCal! * 0.78).round(), Colors.orangeAccent, ctx),
                    _calcResultTile(t('تثبيت الوزن الحالي ⚖️', 'Maintain Weight ⚖️'), maintainCal!, Colors.blueAccent, ctx),
                    _calcResultTile(t('زيادة الوزن (تضخيم صافي) 💪', 'Muscle Gain (Bulk) 💪'), (maintainCal! * 1.15).round(), const Color(0xFF00E676), ctx),
                  ]
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _calcResultTile(String title, int cals, Color c, BuildContext sheetCtx) {
    int prot = ((cals * 0.30) / 4).round();
    int carbs = ((cals * 0.42) / 4).round();
    int fat = ((cals * 0.28) / 9).round();

    return Card(
      color: const Color(0xFF252830),
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
        subtitle: Text('$cals kcal • ${prot}g P | ${carbs}g C | ${fat}g F', style: TextStyle(color: c, fontSize: 12, fontWeight: FontWeight.bold)),
        trailing: ElevatedButton(
          style: ElevatedButton.styleFrom(backgroundColor: c, foregroundColor: Colors.black),
          onPressed: () {
            setState(() {
              _targetCal = cals;
              _targetProtein = prot;
              _targetCarbs = carbs;
              _targetFat = fat;
            });
            _saveAll();
            Navigator.pop(sheetCtx);
          },
          child: Text(t('اعتماد', 'Apply')),
        ),
      ),
    );
  }

  void _showEditProfileDialog() {
    final nameC = TextEditingController(text: _userName);
    final targetWC = TextEditingController(text: '$_targetWeight');
    showDialog(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: _isArabic ? TextDirection.rtl : TextDirection.ltr,
        child: AlertDialog(
          title: Text(t('تعديل الاسم والهدف', 'Edit Profile')),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: nameC, decoration: InputDecoration(labelText: t('الاسم', 'Name'))),
              const SizedBox(height: 10),
              TextField(controller: targetWC, keyboardType: TextInputType.number, decoration: InputDecoration(labelText: t('الوزن المستهدف (كج)', 'Goal Weight'))),
            ],
          ),
          actions: [
            ElevatedButton(
              onPressed: () {
                setState(() {
                  if (nameC.text.isNotEmpty) _userName = nameC.text;
                  _targetWeight = double.tryParse(targetWC.text) ?? _targetWeight;
                });
                _saveAll();
                Navigator.pop(ctx);
              },
              child: Text(t('حفظ', 'Save')),
            )
          ],
        ),
      ),
    );
  }

  void _showAboutDialog() {
    showDialog(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: _isArabic ? TextDirection.rtl : TextDirection.ltr,
        child: AlertDialog(
          backgroundColor: const Color(0xFF1A1C20),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const EngineerBrandBadge(size: 100, showNameBelow: true),
              const SizedBox(height: 14),
              const Text('برنامج رياضي صحي', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              const Text(
                'تطبيق رياضي وغذائي متكامل صُمم ليكون مجانياً بالكامل لوجه الله تعالى، صدقة جارية لمساعدة الناس على تنظيم تمارينهم وحساب سعراتهم بدقة بدون ملل.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey, fontSize: 13, height: 1.5),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('بارك الله فيك', style: TextStyle(color: Color(0xFF00E676), fontWeight: FontWeight.bold))),
          ],
        ),
      ),
    );
  }
  void _showQuickActionMenu() {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1A1C20),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => Directionality(
        textDirection: _isArabic ? TextDirection.rtl : TextDirection.ltr,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(t('إضافة سريعة ⚡', 'Quick Add ⚡'), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(child: _menuCard(t('صوّر أكلك 📸', 'Photo Meal 📸'), Colors.blueAccent, () { Navigator.pop(ctx); _addMealWithCameraOrManual('الغداء', withPhoto: true); })),
                  const SizedBox(width: 10),
                  Expanded(child: _menuCard(t('إدخال وجبة 🍽️', 'Log Meal 🍽️'), Colors.orangeAccent, () { Navigator.pop(ctx); _addMealWithCameraOrManual('الغداء', withPhoto: false); })),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(child: _menuCard(t('إضافة تمرين 💪', 'Add Workout 💪'), const Color(0xFF00E676), () { Navigator.pop(ctx); _showAddExerciseModal(); })),
                  const SizedBox(width: 10),
                  Expanded(child: _menuCard(t('إضافة ماء 💧', 'Add Water 💧'), Colors.lightBlueAccent, () { Navigator.pop(ctx); _showAddWaterSheet(); })),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _menuCard(String title, Color c, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 18),
        decoration: BoxDecoration(color: const Color(0xFF252830), borderRadius: BorderRadius.circular(16), border: Border.all(color: c.withOpacity(0.4))),
        alignment: Alignment.center,
        child: Text(title, style: TextStyle(fontWeight: FontWeight.bold, color: c)),
      ),
    );
  }

  void _showAddMealOptions(String category) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1A1C20),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => Directionality(
        textDirection: _isArabic ? TextDirection.rtl : TextDirection.ltr,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('${t('إضافة وجبة', 'Add Meal')} ($category)', style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
              const SizedBox(height: 14),
              ListTile(
                leading: const CircleAvatar(backgroundColor: Colors.blueAccent, child: Icon(Icons.camera_alt, color: Colors.white)),
                title: Text(t('صوّر الأكل من المعرض', 'Add with Photo')),
                onTap: () { Navigator.pop(ctx); _addMealWithCameraOrManual(category, withPhoto: true); },
              ),
              ListTile(
                leading: const CircleAvatar(backgroundColor: Colors.green, child: Icon(Icons.edit_note, color: Colors.white)),
                title: Text(t('إدخال يدوي للسعرات والماكروز', 'Manual Entry')),
                onTap: () { Navigator.pop(ctx); _addMealWithCameraOrManual(category, withPhoto: false); },
              ),
            ],
          ),
        ),
      ),
    );
  }
    Future<void> _addMealWithCameraOrManual(String category, {required bool withPhoto}) async {
    String? imgPath;
    if (withPhoto) {
      final picked = await ImagePicker().pickImage(source: ImageSource.gallery);
      if (picked != null) imgPath = picked.path;
    }

    final nameC = TextEditingController();
    final calC = TextEditingController();
    final protC = TextEditingController();
    final carbC = TextEditingController();
    final fatC = TextEditingController();
    bool isAnalyzing = false;
    String analysisNote = '';

    if (!mounted) return;
    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDlg) => Directionality(
          textDirection: _isArabic ? TextDirection.rtl : TextDirection.ltr,
          child: AlertDialog(
            backgroundColor: const Color(0xFF1A1C20),
            title: Text('${t('محلل الوجبات الذكي', 'Smart Meal Analyzer')} ($category)'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: nameC,
                    maxLines: 2,
                    decoration: InputDecoration(
                      labelText: t('اكتب الأكلة وكميتها (مثلاً: 200 غم صدر دجاج وصحن تمن)', 'Describe meal & quantity'),
                      border: const OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 10),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF00E676), foregroundColor: Colors.black, minimumSize: const Size(double.infinity, 42)),
                    onPressed: isAnalyzing ? null : () async {
                      setDlg(() {
                        isAnalyzing = true;
                        analysisNote = '';
                      });
                      final res = await SmartNutritionEngine.analyzeFood(
                        description: nameC.text,
                        imagePath: imgPath,
                      );
                      final src = res['source']?.toString() ?? 'local';
                      final details = res['details']?.toString() ?? '';
                      String note;
                      if (src == 'ai') {
                        note = t('🤖 تم الحساب بدقة بالذكاء الاصطناعي الحر', '🤖 Calculated with free AI');
                      } else if (src == 'openfoodfacts') {
                        note = t('🌐 تم الحساب عبر قاعدة بيانات OpenFoodFacts', '🌐 Calculated via OpenFoodFacts');
                      } else {
                        note = t('⚡ تقدير محلي ذكي (احتياطي سريع بدون إنترنت)', '⚡ Smart local Iraqi/Arabic estimate');
                      }
                      if (details.isNotEmpty) note = '$note\n$details';
                      if (!ctx.mounted) return;
                      setDlg(() {
                        calC.text = '${res['calories']}';
                        protC.text = '${res['protein']}';
                        carbC.text = '${res['carbs']}';
                        fatC.text = '${res['fat']}';
                        if (nameC.text.isEmpty && res['name'] != null) nameC.text = res['name'];
                        analysisNote = note;
                        isAnalyzing = false;
                      });
                    },
                    icon: isAnalyzing ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.black)) : const Icon(Icons.auto_awesome),
                    label: Text(isAnalyzing ? t('جاري التحليل بدقة...', 'Analyzing...') : t('احسب السعرات تلقائياً بالذكاء الاصطناعي', 'Auto Calculate with AI'), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                  ),
                  if (analysisNote.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: const Color(0xFF00E676).withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: const Color(0xFF00E676).withValues(alpha: 0.3)),
                      ),
                      child: Text(analysisNote, style: const TextStyle(fontSize: 11.5, color: Color(0xFF9BF6C6), height: 1.35)),
                    ),
                  ],
                  const SizedBox(height: 10),
                  TextField(controller: calC, keyboardType: TextInputType.number, decoration: InputDecoration(labelText: t('السعرات الحرارية', 'Calories'))),
                  Row(
                    children: [
                      Expanded(child: TextField(controller: protC, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Protein (g)'))),
                      const SizedBox(width: 6),
                      Expanded(child: TextField(controller: carbC, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Carbs (g)'))),
                      const SizedBox(width: 6),
                      Expanded(child: TextField(controller: fatC, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Fat (g)'))),
                    ],
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx), child: Text(t('إلغاء', 'Cancel'))),
              ElevatedButton(
                onPressed: () {
                  if (nameC.text.isNotEmpty) {
                    setState(() {
                      _meals.add(MealLog(
                        category: category,
                        name: nameC.text,
                        calories: int.tryParse(calC.text) ?? 0,
                        protein: int.tryParse(protC.text) ?? 0,
                        carbs: int.tryParse(carbC.text) ?? 0,
                        fat: int.tryParse(fatC.text) ?? 0,
                        imagePath: imgPath,
                        time: 'اليوم',
                      ));
                    });
                    _saveAll();
                  }
                  Navigator.pop(ctx);
                },
                child: Text(t('حفظ الوجبة', 'Save Meal')),
              )
            ],
          ),
        ),
      ),
    );
  }

  void _showAddExerciseModal({String defaultDay = 'السبت'}) {
    final titleC = TextEditingController();
    final minsC = TextEditingController(text: '45');
    final setsC = TextEditingController(text: '4 × 12');
    String selDay = defaultDay;
    String selType = 'تمارين القوة';
    String mediaPath = '';
    bool isVid = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF1A1C20),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModal) => Directionality(
          textDirection: _isArabic ? TextDirection.rtl : TextDirection.ltr,
          child: Padding(
            padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom + 20, left: 20, right: 20, top: 20),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(t('إضافة تمرين أو كورس 💪', 'Add Workout 💪'), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    value: selDay,
                    decoration: InputDecoration(labelText: t('اليوم', 'Day'), border: const OutlineInputBorder()),
                    items: ['السبت', 'الأحد', 'الإثنين', 'الثلاثاء', 'الأربعاء', 'الخميس', 'الجمعة'].map((d) => DropdownMenuItem(value: d, child: Text(d))).toList(),
                    onChanged: (v) => setModal(() => selDay = v!),
                  ),
                  const SizedBox(height: 10),
                  TextField(controller: titleC, decoration: InputDecoration(labelText: t('اسم التمرين', 'Exercise Name'), border: const OutlineInputBorder())),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    value: selType,
                    decoration: InputDecoration(labelText: t('النوع', 'Type'), border: const OutlineInputBorder()),
                    items: ['المشي', 'الجري', 'تمارين القوة', 'كارديو', 'السباحة', 'اليوغا'].map((t) => DropdownMenuItem(value: t, child: Text(t))).toList(),
                    onChanged: (v) => setModal(() => selType = v!),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(child: TextField(controller: minsC, keyboardType: TextInputType.number, decoration: InputDecoration(labelText: t('المدة (دقيقة)', 'Minutes'), border: const OutlineInputBorder()))),
                      const SizedBox(width: 8),
                      Expanded(child: TextField(controller: setsC, decoration: InputDecoration(labelText: t('الجولات والتكرارات', 'Sets & Reps'), border: const OutlineInputBorder()))),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () async {
                            final f = await ImagePicker().pickImage(source: ImageSource.gallery);
                            if (f != null) setModal(() { mediaPath = f.path; isVid = false; });
                          },
                          icon: const Icon(Icons.image, color: Color(0xFF00E676)),
                          label: const Text('صورة / GIF'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () async {
                            final f = await ImagePicker().pickVideo(source: ImageSource.gallery);
                            if (f != null) setModal(() { mediaPath = f.path; isVid = true; });
                          },
                          icon: const Icon(Icons.videocam, color: Colors.orangeAccent),
                          label: const Text('فيديو'),
                        ),
                      ),
                    ],
                  ),
                  if (mediaPath.isNotEmpty) const Padding(padding: EdgeInsets.only(top: 6), child: Text('✅ تم إرفاق الملف', style: TextStyle(color: Color(0xFF00E676)))),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.white, foregroundColor: Colors.black, minimumSize: const Size(double.infinity, 48)),
                    onPressed: () {
                      if (titleC.text.isNotEmpty) {
                        int m = int.tryParse(minsC.text) ?? 30;
                        setState(() {
                          _exercises.add(CustomExercise(
                            day: selDay,
                            title: titleC.text,
                            type: selType,
                            intensity: 'متوسط',
                            minutes: m,
                            burnedCal: m * 6,
                            setsReps: setsC.text,
                            mediaPath: mediaPath,
                            isVideo: isVid,
                          ));
                        });
                        _saveAll();
                        Navigator.pop(ctx);
                      }
                    },
                    child: Text(t('حفظ التمرين', 'Save Workout'), style: const TextStyle(fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _showAddWaterSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1A1C20),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.water_drop, color: Colors.lightBlueAccent, size: 42),
            const SizedBox(height: 8),
            Text(t('إضافة ماء 💧', 'Add Water 💧'), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [0.25, 0.50, 1.00].map((amt) => ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF252830), foregroundColor: Colors.white),
                onPressed: () {
                  setState(() => _waterLiters += amt);
                  _saveAll();
                  Navigator.pop(ctx);
                },
                child: Text('+ ${amt.toStringAsFixed(2)} L'),
              )).toList(),
            ),
          ],
        ),
      ),
    );
  }

  void _showAddWeightDialog() {
    final wC = TextEditingController(text: '$_currentWeight');
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(t('تسجيل الوزن (كج)', 'Log Weight (kg)')),
        content: TextField(controller: wC, keyboardType: TextInputType.number),
        actions: [
          ElevatedButton(
            onPressed: () {
              final nw = double.tryParse(wC.text);
              if (nw != null && nw > 0) {
                setState(() {
                  _currentWeight = nw;
                  _weightHistory.add({'date': 'قياس جديد', 'weight': nw});
                });
                _saveAll();
              }
              Navigator.pop(ctx);
            },
            child: Text(t('حفظ', 'Save')),
          )
        ],
      ),
    );
  }
}
class _MacroFlipCard extends StatefulWidget {
  final String title;
  final int remaining;
  final int consumed;
  final int target;
  final String icon;
  final Color color;
  final bool isArabic;

  const _MacroFlipCard({required this.title, required this.remaining, required this.consumed, required this.target, required this.icon, required this.color, required this.isArabic});

  @override
  State<_MacroFlipCard> createState() => _MacroFlipCardState();
}

class _MacroFlipCardState extends State<_MacroFlipCard> {
  bool _flipped = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => setState(() => _flipped = !_flipped),
      child: Container(
        height: 118,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: const Color(0xFF1A1C20), borderRadius: BorderRadius.circular(20)),
        child: _flipped
            ? Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('${widget.isArabic ? 'المستهلك' : 'Used'}: ${widget.consumed}g', style: TextStyle(fontSize: 12, color: widget.color, fontWeight: FontWeight.bold)),
                  const Divider(color: Colors.white12, height: 12),
                  Text('${widget.isArabic ? 'الهدف' : 'Goal'}: ${widget.target}g', style: const TextStyle(fontSize: 12, color: Colors.grey)),
                ],
              )
            : Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('${widget.remaining}g', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: widget.color)),
                  const SizedBox(height: 4),
                  Text(widget.icon, style: const TextStyle(fontSize: 20)),
                  const SizedBox(height: 4),
                  Text(widget.title, textAlign: TextAlign.center, style: const TextStyle(fontSize: 11, color: Colors.grey, height: 1.2)),
                ],
              ),
      ),
    );
  }
}

class SmartCoachBanner extends StatelessWidget {
  final bool isArabic;
  final int remainingCal;
  final int remainingProtein;
  final double waterLiters;
  final int completedWorkouts;
  final int totalMeals;

  const SmartCoachBanner({super.key, required this.isArabic, required this.remainingCal, required this.remainingProtein, required this.waterLiters, required this.completedWorkouts, required this.totalMeals});

  @override
  Widget build(BuildContext context) {
    int xp = (completedWorkouts * 50) + (totalMeals * 20) + (waterLiters * 30).round();
    int level = (xp ~/ 100) + 1;
    double levelProgress = (xp % 100) / 100.0;
    String rank = isArabic
        ? (level == 1 ? 'مبتدئ طموح 🌱' : (level == 2 ? 'متحمس نشيط ⚡' : (level == 3 ? 'محارب اللياقة 🔥' : 'أسطورة الرياضة 👑')))
        : (level == 1 ? 'Beginner 🌱' : (level == 2 ? 'Active ⚡' : (level == 3 ? 'Warrior 🔥' : 'Legend 👑')));

    String tip = isArabic
        ? (waterLiters < 1.0 ? '💧 جسمك يحتاج ترطيب! اشرب كوبين ماء الآن لرفع الحرق.' : (remainingProtein > 40 ? '🥩 باقي لك ${remainingProtein}g بروتين، ركز على البيض أو الدجاج.' : '🌟 أداء رائع اليوم! استمر على هذا الالتزام 💪'))
        : (waterLiters < 1.0 ? '💧 Drink more water now to boost metabolism.' : (remainingProtein > 40 ? '🥩 ${remainingProtein}g protein left today.' : '🌟 Great discipline today! Keep going 💪'));

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [const Color(0xFF1A1C20), const Color(0xFF00E676).withOpacity(0.12)]),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFF00E676).withOpacity(0.35)),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                decoration: BoxDecoration(color: const Color(0xFF00E676), borderRadius: BorderRadius.circular(10)),
                child: Text('Lv.$level • $xp XP', style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 11)),
              ),
              Text(rank, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF00E676))),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(borderRadius: BorderRadius.circular(6), child: LinearProgressIndicator(value: levelProgress, minHeight: 5, backgroundColor: Colors.white12, color: const Color(0xFF00E676))),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(child: Text(tip, style: const TextStyle(fontSize: 12, color: Colors.white70))),
              const SizedBox(width: 8),
              const CircleAvatar(radius: 16, backgroundColor: Color(0xFF252830), child: Text('🧠', style: TextStyle(fontSize: 16))),
            ],
          ),
        ],
      ),
    );
  }
}
 
 class RestTimerModal extends StatefulWidget {
  final String exerciseName;
  final bool isArabic;
  const RestTimerModal({super.key, required this.exerciseName, required this.isArabic});

  @override
  State<RestTimerModal> createState() => _RestTimerModalState();
}

class _RestTimerModalState extends State<RestTimerModal> {
  bool _isWorkoutMode = true;
  int _elapsedSeconds = 0;
  int _targetSeconds = 60;
  int _restSeconds = 60;
  bool _running = false;
  final _customMinCtrl = TextEditingController();

  void _startStopwatch() async {
    if (_running) return;
    setState(() => _running = true);
    while (_running && mounted) {
      await Future.delayed(const Duration(seconds: 1));
      if (_running && mounted) {
        setState(() {
          if (_isWorkoutMode) {
            _elapsedSeconds++;
            if (_targetSeconds > 0 && _elapsedSeconds >= _targetSeconds) {
              _running = false;
            }
          } else {
            if (_restSeconds > 0) {
              _restSeconds--;
            } else {
              _running = false;
            }
          }
        });
      }
    }
  }

  String _formatTime(int totalSec) {
    int mins = totalSec ~/ 60;
    int secs = totalSec % 60;
    return '${mins.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
  }

  @override
  void dispose() {
    _running = false;
    _customMinCtrl.dispose();
    super.dispose();
  }
   @override
  Widget build(BuildContext context) {
    bool isDone = _isWorkoutMode && _targetSeconds > 0 && _elapsedSeconds >= _targetSeconds;
    double progress = _isWorkoutMode
        ? (_targetSeconds == 0 ? 0 : (_elapsedSeconds / _targetSeconds).clamp(0.0, 1.0))
        : (_restSeconds / 60.0).clamp(0.0, 1.0);

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom + 20, left: 20, right: 20, top: 20),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(widget.exerciseName, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: ChoiceChip(
                    label: Center(child: Text(widget.isArabic ? 'مؤقت التمرين (تصاعدي) ⏱️' : 'Workout Stopwatch ⏱️')),
                    selected: _isWorkoutMode,
                    selectedColor: const Color(0xFF00E676),
                    labelStyle: TextStyle(color: _isWorkoutMode ? Colors.black : Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
                    onSelected: (_) => setState(() { _running = false; _isWorkoutMode = true; }),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ChoiceChip(
                    label: Center(child: Text(widget.isArabic ? 'مؤقت الراحة ❄️' : 'Rest Timer ❄️')),
                    selected: !_isWorkoutMode,
                    selectedColor: Colors.amber,
                    labelStyle: TextStyle(color: !_isWorkoutMode ? Colors.black : Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
                    onSelected: (_) => setState(() { _running = false; _isWorkoutMode = false; }),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: 145,
                  height: 145,
                  child: CircularProgressIndicator(
                    value: progress,
                    strokeWidth: 10,
                    backgroundColor: Colors.white12,
                    color: isDone ? const Color(0xFF00E676) : (_isWorkoutMode ? Colors.blueAccent : Colors.amber),
                  ),
                ),
                Column(
                  children: [
                    Text(
                      _isWorkoutMode ? _formatTime(_elapsedSeconds) : _formatTime(_restSeconds),
                      style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
                    ),
                    if (_isWorkoutMode)
                      Text(
                        '${widget.isArabic ? 'الهدف' : 'Goal'}: ${_formatTime(_targetSeconds)}',
                        style: const TextStyle(color: Colors.grey, fontSize: 12),
                      ),
                  ],
                ),
              ],
            ),
            if (isDone)
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Text(
                  widget.isArabic ? '🎉 بطل! وصلت للوقت المطلوب للتمرين!' : '🎉 Target Time Reached!',
                  style: const TextStyle(color: Color(0xFF00E676), fontWeight: FontWeight.bold),
                ),
              ),
            const SizedBox(height: 18),
            if (_isWorkoutMode) ...[
              Wrap(
                spacing: 8,
                children: [1, 3, 15, 30].map((mins) => ActionChip(
                  backgroundColor: const Color(0xFF252830),
                  label: Text('$mins ${widget.isArabic ? 'دقيقة' : 'min'}', style: const TextStyle(color: Color(0xFF00E676))),
                  onPressed: () => setState(() { _running = false; _elapsedSeconds = 0; _targetSeconds = mins * 60; }),
                )).toList(),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _customMinCtrl,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        isDense: true,
                        labelText: widget.isArabic ? 'حدد وقت مطلوب (بالدقائق)' : 'Custom target (mins)',
                        border: const OutlineInputBorder(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF252830), foregroundColor: Colors.white),
                    onPressed: () {
                      final m = int.tryParse(_customMinCtrl.text) ?? 0;
                      if (m > 0) setState(() { _running = false; _elapsedSeconds = 0; _targetSeconds = m * 60; });
                    },
                    child: Text(widget.isArabic ? 'ضبط' : 'Set'),
                  ),
                ],
              ),
            ] else ...[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [30, 60, 90].map((s) => ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF252830), foregroundColor: Colors.amber),
                  onPressed: () => setState(() { _running = false; _restSeconds = s; }),
                  child: Text('$s s'),
                )).toList(),
              ),
            ],
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF00E676), foregroundColor: Colors.black, minimumSize: const Size(0, 46)),
                    onPressed: _running ? () => setState(() => _running = false) : _startStopwatch,
                    icon: Icon(_running ? Icons.pause : Icons.play_arrow),
                    label: Text(_running ? (widget.isArabic ? 'إيقاف' : 'Pause') : (widget.isArabic ? 'ابدأ العد' : 'Start'), style: const TextStyle(fontWeight: FontWeight.bold)),
                  ),
                ),
                const SizedBox(width: 10),
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(minimumSize: const Size(0, 46)),
                  onPressed: () => setState(() { _running = false; _elapsedSeconds = 0; _restSeconds = 60; }),
                  icon: const Icon(Icons.refresh, color: Colors.redAccent),
                  label: Text(widget.isArabic ? 'تصفير' : 'Reset', style: const TextStyle(color: Colors.redAccent)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
class _InlineVideoPlayer extends StatefulWidget {
  final String path;
  const _InlineVideoPlayer({required this.path});
  @override
  State<_InlineVideoPlayer> createState() => _InlineVideoPlayerState();
}

class _InlineVideoPlayerState extends State<_InlineVideoPlayer> {
  late VideoPlayerController _c;
  @override
  void initState() {
    super.initState();
    _c = VideoPlayerController.file(File(widget.path))..initialize().then((_) { _c.setLooping(true); setState(() {}); });
  }
  @override
  void dispose() { _c.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) {
    if (!_c.value.isInitialized) return const SizedBox(height: 150, child: Center(child: CircularProgressIndicator()));
    return GestureDetector(
      onTap: () => setState(() => _c.value.isPlaying ? _c.pause() : _c.play()),
      child: Stack(
        alignment: Alignment.center,
        children: [
          AspectRatio(aspectRatio: _c.value.aspectRatio, child: VideoPlayer(_c)),
          if (!_c.value.isPlaying) const Icon(Icons.play_circle_fill, size: 50, color: Colors.white70),
        ],
      ),
    );
  }
}   
class SmartNutritionEngine {
  static const String _kiloUrl = 'https://api.kilo.ai/api/gateway/chat/completions';
  static const String _ovhUrl = 'https://oai.endpoints.kepler.ai.cloud.ovh.net/v1/chat/completions';

  static final List<Map<String, dynamic>> _nutritionProviders = [
    {
      'url': _kiloUrl,
      'model': 'upstage/solar-mini-4-5-free',
      'maxTokens': 550,
      'timeout': 10,
    },
    {
      'url': _ovhUrl,
      'model': 'Meta-Llama-3_3-70B-Instruct',
      'maxTokens': 450,
      'timeout': 12,
    },
    {
      'url': _ovhUrl,
      'model': 'Mistral-Small-3.2-24B-Instruct-2506',
      'maxTokens': 450,
      'timeout': 12,
    },
  ];

  static final List<Map<String, dynamic>> _chatProviders = [
    {
      'url': _ovhUrl,
      'model': 'Meta-Llama-3_3-70B-Instruct',
      'maxTokens': 900,
      'timeout': 14,
    },
    {
      'url': _kiloUrl,
      'model': 'upstage/solar-mini-4-5-free',
      'maxTokens': 900,
      'timeout': 12,
    },
    {
      'url': _ovhUrl,
      'model': 'Mistral-Small-3.2-24B-Instruct-2506',
      'maxTokens': 900,
      'timeout': 14,
    },
    {
      'url': _kiloUrl,
      'model': 'nvidia/nemotron-3.5-lightning:free',
      'maxTokens': 1800,
      'timeout': 16,
    },
  ];

  /// Sends a UTF-8 safe OpenAI-compatible chat request across free keyless providers.
  static Future<String?> chatCompletion({
    required List<Map<String, String>> messages,
    double temperature = 0.65,
    bool forNutritionJson = false,
  }) async {
    final providers = forNutritionJson ? _nutritionProviders : _chatProviders;
    for (final provider in providers) {
      try {
        final uri = Uri.parse(provider['url'] as String);
        final payload = <String, dynamic>{
          'model': provider['model'],
          'messages': messages,
          'temperature': temperature,
          'max_tokens': provider['maxTokens'],
        };
        final res = await http
            .post(
              uri,
              headers: const {
                'Content-Type': 'application/json; charset=utf-8',
                'Accept': 'application/json; charset=utf-8',
                'User-Agent': 'RiyadiSihi/1.0',
              },
              body: utf8.encode(jsonEncode(payload)),
            )
            .timeout(Duration(seconds: provider['timeout'] as int));

        if (res.statusCode == 200) {
          final decoded = jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
          final choices = decoded['choices'] as List?;
          if (choices != null && choices.isNotEmpty) {
            final msg = (choices[0] as Map<String, dynamic>)['message'] as Map<String, dynamic>?;
            final raw = (msg?['content'] ?? '').toString();
            final cleaned = _cleanModelText(raw);
            if (cleaned.isNotEmpty) return cleaned;
          }
        }
      } catch (_) {
        // Move immediately to the next free provider.
      }
    }
    return null;
  }

  static String _cleanModelText(String text) {
    var out = text.replaceAll(RegExp(r'<think>[\s\S]*?</think>', caseSensitive: false), '');
    out = out.replaceAll(RegExp(r'<\/?think>', caseSensitive: false), '');
    return out.trim();
  }

  static String _normalizeDigits(String s) {
    const ar = '٠١٢٣٤٥٦٧٨٩';
    const fa = '۰۱۲۳۴۵۶۷۸۹';
    var out = s;
    for (var i = 0; i < 10; i++) {
      out = out.replaceAll(ar[i], '$i').replaceAll(fa[i], '$i');
    }
    return out;
  }

  static String _normalizeArabic(String s) {
    return _normalizeDigits(s)
        .toLowerCase()
        .replaceAll(RegExp(r'[\u064B-\u065F\u0670]'), '')
        .replaceAll('أ', 'ا')
        .replaceAll('إ', 'ا')
        .replaceAll('آ', 'ا')
        .replaceAll('ٱ', 'ا')
        .replaceAll('ى', 'ي')
        .replaceAll('ة', 'ه')
        .replaceAll('ؤ', 'و')
        .replaceAll('ئ', 'ي')
        .trim();
  }

  static int _toInt(dynamic v) {
    if (v is num) return v.round().clamp(0, 10000);
    if (v is String) {
      final m = RegExp(r'-?\d+(\.\d+)?').firstMatch(_normalizeDigits(v));
      if (m != null) {
        return (double.tryParse(m.group(0)!) ?? 0).round().clamp(0, 10000);
      }
    }
    return 0;
  }

  static Map<String, dynamic>? _parseNutritionJson(String raw, String fallbackName) {
    try {
      var text = raw
          .replaceAll(RegExp(r'```json', caseSensitive: false), '')
          .replaceAll('```', '')
          .trim();
      final start = text.indexOf('{');
      final end = text.lastIndexOf('}');
      if (start == -1 || end <= start) return null;
      text = text.substring(start, end + 1);
      final data = jsonDecode(text) as Map<String, dynamic>;

      int cal = 0, prot = 0, carb = 0, fat = 0;
      final itemSummaries = <String>[];
      final items = data['items'];
      if (items is List && items.isNotEmpty) {
        for (final item in items) {
          if (item is Map<String, dynamic>) {
            final ic = _toInt(item['calories']);
            final ip = _toInt(item['protein']);
            final ik = _toInt(item['carbs']);
            final ifat = _toInt(item['fat']);
            cal += ic;
            prot += ip;
            carb += ik;
            fat += ifat;
            final iname = (item['name'] ?? '').toString().trim();
            if (iname.isNotEmpty && ic > 0) {
              itemSummaries.add('$iname ($ic)');
            }
          }
        }
      }

      if (cal == 0 && prot == 0 && carb == 0 && fat == 0) {
        cal = _toInt(data['calories'] ?? data['kcal']);
        prot = _toInt(data['protein'] ?? data['proteins']);
        carb = _toInt(data['carbs'] ?? data['carbohydrates']);
        fat = _toInt(data['fat'] ?? data['fats']);
      }

      if (cal == 0 && (prot > 0 || carb > 0 || fat > 0)) {
        cal = (prot * 4) + (carb * 4) + (fat * 9);
      }

      if (cal <= 0 && prot <= 0 && carb <= 0 && fat <= 0) return null;

      return {
        'name': fallbackName.isEmpty ? 'وجبة صحية' : fallbackName,
        'calories': cal,
        'protein': prot,
        'carbs': carb,
        'fat': fat,
        'source': 'ai',
        'details': itemSummaries.join(' + '),
      };
    } catch (_) {
      return null;
    }
  }

  static double _extractGramsMultiplier(String text) {
    final norm = _normalizeDigits(text).toLowerCase();
    final kgMatch = RegExp(r'(\d+(?:\.\d+)?)\s*(?:كيلو|كغم|كجم|كج|kg)').firstMatch(norm);
    if (kgMatch != null) {
      final kg = double.tryParse(kgMatch.group(1)!) ?? 0;
      if (kg > 0) return (kg * 1000) / 100.0;
    }
    final gMatch = RegExp(r'(\d+(?:\.\d+)?)\s*(?:غرام|جرام|غم|جم|غ|g\b|grams?)').firstMatch(norm);
    if (gMatch != null) {
      final g = double.tryParse(gMatch.group(1)!) ?? 0;
      if (g > 0) return g / 100.0;
    }
    final anyNum = RegExp(r'(\d+(?:\.\d+)?)').firstMatch(norm);
    if (anyNum != null) {
      final n = double.tryParse(anyNum.group(1)!) ?? 1;
      if (n >= 20) return n / 100.0;
      if (n > 0) return n;
    }
    return 1.0;
  }

  static Future<Map<String, dynamic>> analyzeFood({required String description, String? imagePath}) async {
    final q = description.trim();
    if (q.isEmpty) {
      return {
        'name': 'وجبة صحية',
        'calories': 0,
        'protein': 0,
        'carbs': 0,
        'fat': 0,
        'source': 'local',
        'details': '',
      };
    }

    // 1) Free keyless AI with itemized JSON breakdown for exact accuracy.
    const nutritionPrompt =
        'You are a certified nutritionist API using USDA and Iraqi/Middle Eastern food composition tables. '
        'Break down EVERY food item in the user meal separately using accurate cooked portions unless raw is stated '
        '(reference examples: 1 boiled egg=78 kcal 6P 1C 5F; 1 Iraqi samoon/صمونة عراقية ~90g=250 kcal 8P 50C 2F; '
        '1 plate Iraqi rice/تمن ~180g cooked=230 kcal 4P 48C 2F; 100g grilled chicken breast=165 kcal 31P 0C 4F; '
        '1 falafel wrap/لفة فلافل=290 kcal 10P 38C 11F; 1 Iraqi kebab skewer/شيش كباب ~80g=210 kcal 16P 2C 15F; '
        '1 plate dolma/صحن دولمة ~250g=420 kcal 15P 52C 16F; 1 cup tea/شاي without sugar=2 kcal). '
        'Respect exact quantities in grams, kg, cups, plates, spoons, or Arabic/Iraqi words (نص=0.5, ربع=0.25, صحنين=2, لفتين=2). '
        'Return ONLY raw valid JSON with NO markdown and NO extra explanation: '
        '{"items":[{"name":"item","calories":0,"protein":0,"carbs":0,"fat":0}],"calories":0,"protein":0,"carbs":0,"fat":0}';

    final aiRaw = await chatCompletion(
      messages: [
        {'role': 'system', 'content': nutritionPrompt},
        {'role': 'user', 'content': _normalizeDigits(q)},
      ],
      temperature: 0.1,
      forNutritionJson: true,
    );
    if (aiRaw != null) {
      final parsed = _parseNutritionJson(aiRaw, q);
      if (parsed != null) return parsed;
    }

    // 2) OpenFoodFacts fallback with strict UTF-8 decoding and quantity scaling.
    try {
      final uri = Uri.https('world.openfoodfacts.org', '/cgi/search.pl', {
        'search_terms': q,
        'search_simple': '1',
        'action': 'process',
        'json': '1',
        'page_size': '3',
      });
      final res = await http.get(
        uri,
        headers: const {
          'Accept': 'application/json; charset=utf-8',
          'User-Agent': 'RiyadiSihi/1.0 (healthy-fitness-app)',
        },
      ).timeout(const Duration(seconds: 6));
      if (res.statusCode == 200) {
        final data = jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
        final products = data['products'] as List?;
        if (products != null && products.isNotEmpty) {
          final factor = _extractGramsMultiplier(q).clamp(0.1, 20.0);
          for (final p in products) {
            final nut = (p is Map<String, dynamic>) ? (p['nutriments'] as Map<String, dynamic>? ?? {}) : <String, dynamic>{};
            final kcal = nut['energy-kcal_100g'] ?? nut['energy-kcal'];
            if (kcal is num && kcal > 0) {
              final prodName = (p['product_name_ar'] ?? p['product_name'] ?? q).toString().trim();
              return {
                'name': q,
                'calories': (kcal * factor).round(),
                'protein': (((nut['proteins_100g'] ?? 0) as num) * factor).round(),
                'carbs': (((nut['carbohydrates_100g'] ?? 0) as num) * factor).round(),
                'fat': (((nut['fat_100g'] ?? 0) as num) * factor).round(),
                'source': 'openfoodfacts',
                'details': '$prodName (×${factor.toStringAsFixed(1)} لكل 100غ)',
              };
            }
          }
        }
      }
    } catch (_) {}

    // 3) Smart local Iraqi & Arabic nutrition database fallback (instant & offline).
    return _instantCalculate(q);
  }

  static double _parseLocalQuantity(String beforeText, bool isPer100gUnit) {
    final clean = beforeText.trim();
    if (clean.isEmpty) return 1.0;

    final words = clean.split(RegExp(r'\s+'));
    final tail = words.length >= 2 ? '${words[words.length - 2]} ${words.last}' : words.last;
    final last = words.last;

    // Explicit kg / g units right before the food name.
    final kgM = RegExp(r'(\d+(?:\.\d+)?)\s*(?:كيلو|كغم|كجم|كج|kg)$').firstMatch(tail);
    if (kgM != null) {
      final kg = double.tryParse(kgM.group(1)!) ?? 1;
      return isPer100gUnit ? kg * 10.0 : kg * 5.0;
    }
    final gM = RegExp(r'(\d+(?:\.\d+)?)\s*(?:غرام|جرام|غم|جم|غ|g)$').firstMatch(tail);
    if (gM != null) {
      final g = double.tryParse(gM.group(1)!) ?? 100;
      return isPer100gUnit ? g / 100.0 : g / 100.0;
    }

    // Numeric value directly before item.
    final numM = RegExp(r'(\d+(?:\.\d+)?)$').firstMatch(last);
    if (numM != null) {
      final n = double.tryParse(numM.group(1)!) ?? 1;
      if (n >= 20 && isPer100gUnit) return n / 100.0;
      return n > 0 ? n : 1.0;
    }
    if (words.length >= 2) {
      final prevNum = RegExp(r'^(\d+(?:\.\d+)?)$').firstMatch(words[words.length - 2]);
      if (prevNum != null) {
        final n = double.tryParse(prevNum.group(1)!) ?? 1;
        if (n >= 20 && isPer100gUnit) return n / 100.0;
        return n > 0 ? n : 1.0;
      }
    }

    // Arabic & Iraqi fraction / dual / count words.
    if (tail.contains('نصف') || tail.contains('نص ')) return 0.5;
    if (last == 'نص' || last == 'نصف') return 0.5;
    if (tail.contains('ربع')) return 0.25;
    if (tail.contains('ثلث')) return 0.33;
    if (tail.contains('ثلاث ارباع') || tail.contains('ثلاثه ارباع')) return 0.75;
    if (RegExp(r'(قطعتين|حبتين|صحنين|لفتين|شيشين|بيضتين|صمونتين|خبزتين|كوبين|كاسين|ملعقتين|معلقتين|اثنين|اثنتين|ثنين)').hasMatch(tail)) {
      return 2.0;
    }
    if (tail.contains('ثلاث') || tail.contains('تلت')) return 3.0;
    if (tail.contains('اربع')) return 4.0;
    if (tail.contains('خمس')) return 5.0;
    if (tail.contains('ست ') || last == 'ست' || last == 'سته') return 6.0;
    if (tail.contains('سبع')) return 7.0;
    if (tail.contains('ثمان')) return 8.0;
    if (tail.contains('تسع')) return 9.0;
    if (tail.contains('عشر')) return 10.0;
    if (tail.contains('واحد') || tail.contains('واحده')) return 1.0;
    return 1.0;
  }

  static Map<String, dynamic> _instantCalculate(String text) {
    // Values: [calories, protein, carbs, fat, per100gFlag (1 = per 100g, 0 = per piece/serving)]
    const rawDb = <String, List<int>>{
      // أكلات عراقية تقليدية
      'لفة فلافل': [290, 10, 38, 11, 0],
      'لفة شاورما': [430, 27, 38, 19, 0],
      'لفة كص': [430, 27, 38, 19, 0],
      'لفة كباب': [410, 22, 42, 16, 0],
      'شيش كباب': [210, 16, 2, 15, 0],
      'شيش تكة': [190, 22, 1, 11, 0],
      'تكة دجاج': [165, 25, 1, 6, 0],
      'كباب عراقي': [240, 18, 3, 17, 1],
      'كباب دجاج': [195, 21, 3, 11, 1],
      'دجاج شوي': [215, 27, 0, 11, 1],
      'دجاج مشوي': [215, 27, 0, 11, 1],
      'صدر دجاج': [165, 31, 0, 4, 1],
      'فخذ دجاج': [209, 26, 0, 11, 1],
      'سمك مسكوف': [215, 23, 0, 13, 1],
      'مسكوف': [215, 23, 0, 13, 1],
      'دولمة': [380, 13, 46, 15, 0],
      'برياني': [340, 14, 46, 11, 0],
      'مقلوبة': [320, 14, 42, 10, 0],
      'تشريب لحم': [360, 24, 32, 15, 0],
      'تشريب دجاج': [300, 24, 28, 10, 0],
      'تشريب': [320, 22, 30, 12, 0],
      'باجة': [480, 32, 24, 28, 0],
      'قوزي': [520, 34, 45, 22, 0],
      'تبسي': [240, 10, 22, 12, 0],
      'كبة برغل': [175, 8, 22, 6, 0],
      'كبة تمن': [165, 7, 24, 5, 0],
      'كبة حلب': [165, 7, 24, 5, 0],
      'كبة': [170, 7, 22, 6, 0],
      'معلاق': [175, 24, 4, 6, 1],
      'كاهي': [310, 5, 34, 17, 0],
      'قيمر': [280, 4, 4, 28, 1],
      'صمونة عراقية': [250, 8, 50, 2, 0],
      'صمون': [250, 8, 50, 2, 0],
      'خبز تنور': [240, 8, 48, 2, 0],
      'خبز اسمر': [210, 8, 40, 2, 0],
      'خبز': [240, 8, 48, 2, 0],
      'مرق فاصوليا': [180, 9, 26, 4, 0],
      'مرق بامية': [160, 6, 18, 7, 0],
      'مرق سبزي': [190, 10, 16, 10, 0],
      'مرق عدس': [175, 11, 28, 2, 0],
      'شوربة عدس': [175, 11, 28, 2, 0],
      'باقلاء بالدهن': [340, 14, 38, 14, 0],
      'باقلاء': [140, 10, 22, 1, 0],
      'تمن عراقي': [230, 4, 48, 2, 0],
      'تمن': [230, 4, 48, 2, 0],
      'رز': [220, 4, 46, 1, 0],
      'برغل': [155, 5, 32, 1, 0],
      'فلافل': [57, 2, 5, 3, 0],
      'شاورما': [420, 28, 35, 18, 0],
      'كص': [420, 28, 35, 18, 0],
      'حمص بطحينة': [175, 8, 15, 10, 1],
      'حمص': [164, 9, 27, 3, 1],
      'عدس': [116, 9, 20, 0, 1],
      'فاصوليا': [127, 9, 23, 1, 1],
      // لحوم وبروتينات
      'تونة': [130, 28, 0, 2, 1],
      'دجاج': [165, 31, 0, 4, 1],
      'صدر': [165, 31, 0, 4, 1],
      'لحم': [250, 26, 0, 15, 1],
      'كباب': [240, 18, 3, 17, 1],
      'سمك': [206, 22, 0, 12, 1],
      'روبيان': [99, 24, 0, 1, 1],
      'بيض مسلوق': [78, 6, 1, 5, 0],
      'بيض مقلي': [102, 6, 1, 8, 0],
      'بيض': [78, 6, 1, 5, 0],
      'مخلمة': [245, 16, 8, 17, 0],
      // ألبان وفطور
      'شوفان': [150, 5, 27, 3, 0],
      'حليب': [122, 6, 10, 6, 0],
      'لبن': [120, 8, 10, 5, 0],
      'زبادي يوناني': [100, 17, 6, 1, 0],
      'زبادي': [110, 8, 9, 4, 0],
      'جبن': [98, 6, 1, 8, 0],
      'لبنة': [110, 5, 3, 9, 0],
      'زبدة الفول': [94, 4, 3, 8, 0],
      'زبدة': [102, 0, 0, 12, 0],
      'عسل': [64, 0, 17, 0, 0],
      'راشي': [90, 3, 3, 8, 0],
      'دبس': [60, 0, 15, 0, 0],
      // فواكه وخضار ونشويات
      'تفاح': [95, 0, 25, 0, 0],
      'موز': [105, 1, 27, 0, 0],
      'برتقال': [62, 1, 15, 0, 0],
      'ركي': [46, 1, 12, 0, 1],
      'بطيخ': [46, 1, 12, 0, 1],
      'عنب': [69, 1, 18, 0, 1],
      'رمان': [83, 2, 19, 1, 1],
      'تمر': [28, 0, 7, 0, 0],
      'خيار': [16, 1, 4, 0, 1],
      'طماطة': [22, 1, 5, 0, 1],
      'طماطم': [22, 1, 5, 0, 1],
      'سلطة': [65, 2, 11, 2, 0],
      'بطاطا مقلية': [312, 4, 41, 15, 1],
      'بطاطا': [93, 2, 21, 0, 1],
      'معكرونة': [220, 8, 43, 1, 0],
      'مكرونة': [220, 8, 43, 1, 0],
      'اندومي': [380, 8, 54, 14, 0],
      // وجبات سريعة ومشروبات
      'بيتزا': [266, 11, 33, 10, 0],
      'برغر': [350, 18, 30, 17, 0],
      'همبركر': [350, 18, 30, 17, 0],
      'فطيرة': [230, 11, 25, 9, 0],
      'فطائر': [230, 11, 25, 9, 0],
      'كليجة': [140, 2, 19, 6, 0],
      'بقلاوة': [180, 3, 20, 10, 0],
      'شاي': [15, 0, 4, 0, 0],
      'قهوة': [5, 0, 1, 0, 0],
      'بيبسي': [140, 0, 36, 0, 0],
      'عصير': [110, 1, 26, 0, 0],
      'مكسرات': [175, 5, 6, 15, 0],
      'لوز': [164, 6, 6, 14, 0],
      'جوز': [185, 4, 4, 18, 0],
      'زيت زيتون': [119, 0, 0, 14, 0],
      'زيت': [120, 0, 0, 14, 0],
      'بروتين': [120, 24, 3, 1, 0],
    };

    var working = _normalizeArabic(text);
    // Sort keys longest-first so compound dishes match before single words (prevents double counting).
    final entries = rawDb.entries
        .map((e) => MapEntry(_normalizeArabic(e.key), MapEntry(e.key, e.value)))
        .toList()
      ..sort((a, b) => b.key.length.compareTo(a.key.length));

    int cal = 0, prot = 0, carb = 0, fat = 0;
    final matched = <String>[];

    for (final entry in entries) {
      final normKey = entry.key;
      final displayKey = entry.value.key;
      final vals = entry.value.value;
      final idx = working.indexOf(normKey);
      if (idx == -1) continue;

      final before = working.substring(0, idx);
      final qty = _parseLocalQuantity(before, vals[4] == 1);
      final itemCal = (vals[0] * qty).round();
      cal += itemCal;
      prot += (vals[1] * qty).round();
      carb += (vals[2] * qty).round();
      fat += (vals[3] * qty).round();
      matched.add('$displayKey ($itemCal)');

      // Mask matched span so shorter overlapping keywords are not double counted.
      working = working.replaceRange(idx, idx + normKey.length, ' ' * normKey.length);
    }

    if (cal == 0) {
      cal = 185;
      prot = 10;
      carb = 24;
      fat = 6;
    }

    return {
      'name': text.isEmpty ? 'وجبة صحية' : text,
      'calories': cal,
      'protein': prot,
      'carbs': carb,
      'fat': fat,
      'source': 'local',
      'details': matched.join(' + '),
    };
  }
}

class AIChatSheet extends StatefulWidget {
  final bool isArabic;
  final String userContext;
  const AIChatSheet({super.key, required this.isArabic, required this.userContext});

  @override
  State<AIChatSheet> createState() => _AIChatSheetState();
}

class _AIChatSheetState extends State<AIChatSheet> {
  final _msgCtrl = TextEditingController();
  final _scrollCtrl = ScrollController();
  final List<Map<String, String>> _messages = [];
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _resetChat();
  }

  void _resetChat() {
    _messages
      ..clear()
      ..add({
        'role': 'ai',
        'text': widget.isArabic
            ? 'هلا بيك كابتن! أني المساعد الذكي الشامل لتطبيق (برنامج رياضي صحي) 🤖\nاسألني أي سؤال عام، علمي، رياضي، دايت، تمارين، أو سعرات أي أكلة عراقية وعربية… وأجاوبك بحرية وبلهجتنا العراقية! بدون أي مفتاح API.'
            : 'Welcome to Smart Fitness AI! Ask me any general, fitness, workout, or nutrition question freely — no API key needed.',
      });
  }

  @override
  void dispose() {
    _msgCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollCtrl.hasClients) {
        _scrollCtrl.animateTo(
          _scrollCtrl.position.maxScrollExtent,
          duration: const Duration(milliseconds: 260),
          curve: Curves.easeOut,
        );
      }
    });
  }

  List<Map<String, String>> _buildConversationMessages() {
    final sysPrompt = widget.isArabic
        ? 'أنت المساعد الذكي الشامل والمدرب الرياضي والغذائي لتطبيق "برنامج رياضي صحي" (تصميم وتطوير م. هيثم طاهر حبيب). '
            'بيانات المستخدم الحالية: ${widget.userContext}\n'
            'القواعد:\n'
            '- جاوب بحرية تامة على أي سؤال: عام، علمي، تاريخي، تقني، حياتي، رياضي، تمارين، أو تغذية.\n'
            '- احجي باللغة العربية وبلهجة عراقية بغدادية واضحة ولطيفة ومهذبة (مثل: شلونك، شنو، شكد، تكدر، زين، خوش، كابتن) وتجنب الكلمات المصرية مثل (عشان، متزودش، بتاع). إذا طلب المستخدم الفصحى أو كتب بالإنكليزي فجاوبه بنفس اللغة.\n'
            '- إذا سأل عن أكلة أو سعرات، انطيه تقدير دقيق للسعرات والبروتين والكارب والدهون.\n'
            '- إذا سأل عن خطته اليومية أو وزنه، استخدم بيانات المستخدم أعلاه بشكل مفيد.\n'
            '- خلي الرد واضح ومرتب ومباشر بدون رموز ماركداون معقدة (استخدم نقاط • بسيطة عند الحاجة).'
        : 'You are the comprehensive AI assistant and fitness/nutrition coach for the "Healthy Fitness App" (by Eng. Haitham Taher Habib). '
            'Current user context: ${widget.userContext}. '
            'Answer any general, science, fitness, workout, or nutrition question freely, accurately, and concisely.';

    final history = <Map<String, String>>[
      {'role': 'system', 'content': sysPrompt},
    ];
    final recent = _messages.length > 10 ? _messages.sublist(_messages.length - 10) : _messages;
    for (final m in recent) {
      final role = m['role'] == 'user' ? 'user' : 'assistant';
      final content = (m['text'] ?? '').trim();
      if (content.isNotEmpty) {
        history.add({'role': role, 'content': content});
      }
    }
    return history;
  }

  Future<String?> _searchWikipediaFallback(String query) async {
    try {
      final host = widget.isArabic ? 'ar.wikipedia.org' : 'en.wikipedia.org';
      final uri = Uri.https(host, '/w/api.php', {
        'action': 'query',
        'list': 'search',
        'srsearch': query,
        'format': 'json',
        'srlimit': '1',
      });
      final res = await http.get(
        uri,
        headers: const {'User-Agent': 'RiyadiSihi/1.0'},
      ).timeout(const Duration(seconds: 6));
      if (res.statusCode == 200) {
        final data = jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
        final hits = data['query']?['search'] as List?;
        if (hits != null && hits.isNotEmpty) {
          final title = (hits[0]['title'] ?? '').toString();
          final sumUri = Uri.https(host, '/api/rest_v1/page/summary/${Uri.encodeComponent(title)}');
          final sumRes = await http.get(
            sumUri,
            headers: const {'User-Agent': 'RiyadiSihi/1.0'},
          ).timeout(const Duration(seconds: 6));
          if (sumRes.statusCode == 200) {
            final sumData = jsonDecode(utf8.decode(sumRes.bodyBytes)) as Map<String, dynamic>;
            final extract = (sumData['extract'] ?? '').toString().trim();
            if (extract.isNotEmpty) {
              return '🌐 $title:\n$extract';
            }
          }
        }
      }
    } catch (_) {}
    return null;
  }

  Future<void> _sendMessage() async {
    final text = _msgCtrl.text.trim();
    if (text.isEmpty || _loading) return;
    setState(() {
      _messages.add({'role': 'user', 'text': text});
      _msgCtrl.clear();
      _loading = true;
    });
    _scrollToBottom();

    // 1) Primary: real free keyless AI with conversation memory & Iraqi Arabic prompt.
    String? reply = await SmartNutritionEngine.chatCompletion(
      messages: _buildConversationMessages(),
      temperature: 0.65,
      forNutritionJson: false,
    );

    // 2) Online fallback: Wikipedia summary if AI servers are temporarily unreachable.
    reply ??= await _searchWikipediaFallback(text);

    // 3) Offline fallback: friendly local Iraqi/Arabic guidance using user's profile.
    reply ??= widget.isArabic
        ? 'كابتن، يبدو الإنترنت ضعيف هسة أو الخدمة مشغولة لحظياً 🙏\n'
            'جرّب تعيد سؤالك بعد شوية.\n'
            'وحسب بياناتك الحالية (${widget.userContext}): التزم بالبروتين بكل وجبة، قلل السكريات، واشرب مي زين طول اليوم!'
        : 'Connection seems unavailable right now. Please retry shortly! Based on your profile (${widget.userContext}), prioritize protein and stay hydrated.';

    if (mounted) {
      setState(() {
        _messages.add({'role': 'ai', 'text': reply!});
        _loading = false;
      });
      _scrollToBottom();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: widget.isArabic ? TextDirection.rtl : TextDirection.ltr,
      child: Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom + 12, left: 16, right: 16, top: 14),
        child: SizedBox(
          height: MediaQuery.of(context).size.height * 0.76,
          child: Column(
            children: [
              Row(
                children: [
                  const Icon(Icons.smart_toy_rounded, color: Color(0xFF00E676)),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.isArabic ? 'المساعد الذكي الشامل 🤖' : 'Smart AI Assistant 🤖',
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                        Text(
                          widget.isArabic ? 'ذكاء اصطناعي حر • عربي وعراقي • بدون مفتاح API' : 'Free live AI • No API key required',
                          style: const TextStyle(fontSize: 11, color: Color(0xFF00E676)),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: widget.isArabic ? 'محادثة جديدة' : 'New chat',
                    icon: const Icon(Icons.refresh_rounded, color: Colors.white70),
                    onPressed: _loading ? null : () => setState(_resetChat),
                  ),
                  IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(context)),
                ],
              ),
              const Divider(color: Colors.white12),
              Expanded(
                child: ListView.builder(
                  controller: _scrollCtrl,
                  itemCount: _messages.length,
                  itemBuilder: (ctx, i) {
                    final isUser = _messages[i]['role'] == 'user';
                    final msgText = _messages[i]['text'] ?? '';
                    return Align(
                      alignment: isUser ? AlignmentDirectional.centerStart : AlignmentDirectional.centerEnd,
                      child: Container(
                        constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.80),
                        margin: const EdgeInsets.symmetric(vertical: 5),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: isUser ? const Color(0xFF00E676).withValues(alpha: 0.2) : const Color(0xFF252830),
                          borderRadius: BorderRadius.circular(16),
                          border: isUser ? Border.all(color: const Color(0xFF00E676).withValues(alpha: 0.35)) : null,
                        ),
                        child: isUser
                            ? Text(msgText, style: const TextStyle(fontSize: 13.5, height: 1.45))
                            : SelectableText(msgText, style: const TextStyle(fontSize: 13.5, height: 1.45)),
                      ),
                    );
                  },
                ),
              ),
              if (_loading) ...[
                const SizedBox(height: 4),
                const LinearProgressIndicator(color: Color(0xFF00E676), backgroundColor: Colors.white10),
                const SizedBox(height: 4),
                Text(
                  widget.isArabic ? 'جاري التفكير والرد...' : 'Thinking...',
                  style: const TextStyle(fontSize: 11, color: Colors.white60),
                ),
              ],
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _msgCtrl,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => _sendMessage(),
                      decoration: InputDecoration(
                        hintText: widget.isArabic ? 'اسأل عن أي شيء بالعراقي أو الفصحى...' : 'Ask anything...',
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                        isDense: true,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  CircleAvatar(
                    backgroundColor: _loading ? Colors.grey.shade700 : const Color(0xFF00E676),
                    child: IconButton(
                      icon: const Icon(Icons.send, color: Colors.black),
                      onPressed: _loading ? null : _sendMessage,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class OnboardingScreen extends StatefulWidget {
  final bool isArabic;
  final VoidCallback onToggleLanguage;
  final Future<void> Function({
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
  }) onComplete;

  const OnboardingScreen({
    super.key,
    required this.isArabic,
    required this.onToggleLanguage,
    required this.onComplete,
  });

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _nameC = TextEditingController();
  final _ageC = TextEditingController();
  final _heightC = TextEditingController();
  final _weightC = TextEditingController();
  final _targetWeightC = TextEditingController();

  String _gender = 'male';
  String _activity = 'خفيف';
  bool _saving = false;

  String t(String ar, String en) => widget.isArabic ? ar : en;

  @override
  void dispose() {
    _nameC.dispose();
    _ageC.dispose();
    _heightC.dispose();
    _weightC.dispose();
    _targetWeightC.dispose();
    super.dispose();
  }

  String _normNum(String s) {
    const ar = '٠١٢٣٤٥٦٧٨٩';
    const fa = '۰۱۲۳۴۵۶۷۸۹';
    var out = s.trim();
    for (var i = 0; i < 10; i++) {
      out = out.replaceAll(ar[i], '$i').replaceAll(fa[i], '$i');
    }
    return out.replaceAll(',', '.');
  }

  double _activityFactor(String level) {
    switch (level) {
      case 'خامل':
        return 1.15;
      case 'متوسط':
        return 1.38;
      case 'عالي':
        return 1.50;
      default:
        return 1.25;
    }
  }

  Future<void> _submit() async {
    final name = _nameC.text.trim();
    final age = int.tryParse(_normNum(_ageC.text)) ?? 0;
    final height = double.tryParse(_normNum(_heightC.text)) ?? 0.0;
    final weight = double.tryParse(_normNum(_weightC.text)) ?? 0.0;
    final targetWeight = double.tryParse(_normNum(_targetWeightC.text)) ?? 0.0;

    if (name.isEmpty) {
      _showErr(t('يرجى إدخال اسمك أولاً', 'Please enter your name'));
      return;
    }
    if (age < 10 || age > 100) {
      _showErr(t('يرجى إدخال عمر صحيح (10 - 100)', 'Please enter a valid age (10 - 100)'));
      return;
    }
    if (height < 100 || height > 250) {
      _showErr(t('يرجى إدخال الطول بالسنتيمتر (100 - 250)', 'Please enter height in cm (100 - 250)'));
      return;
    }
    if (weight < 25 || weight > 300 || targetWeight < 25 || targetWeight > 300) {
      _showErr(t('يرجى إدخال الوزن الحالي والهدف بشكل صحيح', 'Please enter valid current & goal weights'));
      return;
    }

    setState(() => _saving = true);
    final bmr = (10 * weight) + (6.25 * height) - (5 * age) + (_gender == 'male' ? 5 : -161);
    final maintain = bmr * _activityFactor(_activity);
    double factor = 1.0;
    if (targetWeight < weight - 0.5) {
      factor = 0.78;
    } else if (targetWeight > weight + 0.5) {
      factor = 1.15;
    }
    final targetCal = (maintain * factor).round().clamp(1100, 5000);
    final targetProtein = ((targetCal * 0.30) / 4).round();
    final targetCarbs = ((targetCal * 0.42) / 4).round();
    final targetFat = ((targetCal * 0.28) / 9).round();

    await widget.onComplete(
      name: name,
      gender: _gender,
      age: age,
      height: height,
      currentWeight: weight,
      targetWeight: targetWeight,
      activityLevel: _activity,
      targetCal: targetCal,
      targetProtein: targetProtein,
      targetCarbs: targetCarbs,
      targetFat: targetFat,
    );
  }

  void _showErr(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: Colors.redAccent),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: widget.isArabic ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        backgroundColor: const Color(0xFF0E0F12),
        appBar: AppBar(
          backgroundColor: const Color(0xFF0E0F12),
          elevation: 0,
          title: Text(t('إعداد ملفك الشخصي', 'Setup Your Profile'), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17)),
          centerTitle: true,
          actions: [
            TextButton(
              onPressed: widget.onToggleLanguage,
              child: Text(widget.isArabic ? 'EN' : 'عربي', style: const TextStyle(color: Color(0xFF00E676), fontWeight: FontWeight.bold)),
            ),
          ],
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: ClipOval(
                    child: Image.asset('logo.jpg', width: 88, height: 88, fit: BoxFit.cover),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  t('أهلاً بك في برنامج رياضي صحي 💪', 'Welcome to Healthy Fitness App 💪'),
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 6),
                Text(
                  t('أدخل بياناتك الخاصة لنحسب لك سعراتك وخطتك اليومية بدقة (كل الحقول تبدأ فارغة وبياناتك محفوظة على جهازك فقط).', 'Enter your own details so we can calculate your daily calories & plan accurately (saved locally on your device).'),
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 12.5, color: Colors.white70, height: 1.4),
                ),
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1A1C20),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    children: [
                      TextField(
                        controller: _nameC,
                        textInputAction: TextInputAction.next,
                        decoration: InputDecoration(
                          labelText: t('الاسم', 'Your Name'),
                          prefixIcon: const Icon(Icons.person_outline, color: Color(0xFF00E676)),
                          border: const OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(
                            child: ChoiceChip(
                              label: Center(child: Text(t('ذكر 👨', 'Male 👨'))),
                              selected: _gender == 'male',
                              selectedColor: const Color(0xFF00E676),
                              labelStyle: TextStyle(color: _gender == 'male' ? Colors.black : Colors.white, fontWeight: FontWeight.bold),
                              onSelected: (_) => setState(() => _gender = 'male'),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: ChoiceChip(
                              label: Center(child: Text(t('أنثى 👩', 'Female 👩'))),
                              selected: _gender == 'female',
                              selectedColor: const Color(0xFF00E676),
                              labelStyle: TextStyle(color: _gender == 'female' ? Colors.black : Colors.white, fontWeight: FontWeight.bold),
                              onSelected: (_) => setState(() => _gender = 'female'),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _ageC,
                              keyboardType: TextInputType.number,
                              textInputAction: TextInputAction.next,
                              decoration: InputDecoration(
                                labelText: t('العمر (سنة)', 'Age'),
                                border: const OutlineInputBorder(),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: TextField(
                              controller: _heightC,
                              keyboardType: const TextInputType.numberWithOptions(decimal: true),
                              textInputAction: TextInputAction.next,
                              decoration: InputDecoration(
                                labelText: t('الطول (سم)', 'Height (cm)'),
                                border: const OutlineInputBorder(),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _weightC,
                              keyboardType: const TextInputType.numberWithOptions(decimal: true),
                              textInputAction: TextInputAction.next,
                              decoration: InputDecoration(
                                labelText: t('الوزن الحالي (كج)', 'Current Weight (kg)'),
                                border: const OutlineInputBorder(),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: TextField(
                              controller: _targetWeightC,
                              keyboardType: const TextInputType.numberWithOptions(decimal: true),
                              textInputAction: TextInputAction.done,
                              decoration: InputDecoration(
                                labelText: t('الوزن المستهدف (كج)', 'Goal Weight (kg)'),
                                border: const OutlineInputBorder(),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      DropdownButtonFormField<String>(
                        value: _activity,
                        decoration: InputDecoration(
                          labelText: t('مستوى النشاط اليومي', 'Activity Level'),
                          border: const OutlineInputBorder(),
                        ),
                        items: [
                          DropdownMenuItem(value: 'خامل', child: Text(t('خامل (عمل مكتبي)', 'Sedentary'))),
                          DropdownMenuItem(value: 'خفيف', child: Text(t('خفيف (1-3 أيام أسبوعياً)', 'Light (1-3 days/week)'))),
                          DropdownMenuItem(value: 'متوسط', child: Text(t('متوسط (3-5 أيام أسبوعياً)', 'Moderate (3-5 days/week)'))),
                          DropdownMenuItem(value: 'عالي', child: Text(t('عالي (تمرين يومي)', 'Active (Daily)'))),
                        ],
                        onChanged: (v) {
                          if (v != null) setState(() => _activity = v);
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF00E676),
                    foregroundColor: Colors.black,
                    minimumSize: const Size(double.infinity, 52),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  onPressed: _saving ? null : _submit,
                  icon: _saving
                      ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.black))
                      : const Icon(Icons.rocket_launch_rounded),
                  label: Text(
                    t('حساب سعراتي وبدء الاستخدام', 'Calculate & Start'),
                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  t('تصميم وتطوير م. هيثم طاهر حبيب • مجاني بالكامل', 'Developed by Eng. Haitham Taher Habib • Free'),
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 11, color: Colors.white54),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
