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
  int _tabIndex = 0;
  int _selectedDayIndex = 3;
  String _userName = 'هيثم';
  String _gender = 'male';
  int _age = 34;
  double _height = 175.0;
  double _currentWeight = 90.0;
  double _targetWeight = 80.0;
  String _activityLevel = 'خفيف';
  String _dietType = 'عادي اكل كل شي';

  int _targetCal = 1600;
  int _targetProtein = 140;
  int _targetCarbs = 140;
  int _targetFat = 53;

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
    setState(() {
      _isArabic = p.getBool('isArabic') ?? true;
      _userName = p.getString('userName') ?? 'هيثم';
      _gender = p.getString('gender') ?? 'male';
      _age = p.getInt('age') ?? 34;
      _height = p.getDouble('height') ?? 175.0;
      _currentWeight = p.getDouble('currentWeight') ?? 90.0;
      _targetWeight = p.getDouble('targetWeight') ?? 80.0;
      _activityLevel = p.getString('activityLevel') ?? 'خفيف';
      _dietType = p.getString('dietType') ?? 'عادي اكل كل شي';
      _targetCal = p.getInt('targetCal') ?? 1600;
      _targetProtein = p.getInt('targetProtein') ?? 140;
      _targetCarbs = p.getInt('targetCarbs') ?? 140;
      _targetFat = p.getInt('targetFat') ?? 53;
      _waterLiters = p.getDouble('waterLiters') ?? 0.0;
      _streakDays = p.getInt('streakDays') ?? 1;
      _addBurnedToGoal = p.getBool('addBurnedToGoal') ?? false;

      final mStr = p.getString('meals_v2');
      if (mStr != null) _meals = (jsonDecode(mStr) as List).map((e) => MealLog.fromJson(e)).toList();

      final eStr = p.getString('exercises_v2');
      if (eStr != null) _exercises = (jsonDecode(eStr) as List).map((e) => CustomExercise.fromJson(e)).toList();

      final wStr = p.getString('weights_v2');
      if (wStr != null) _weightHistory = List<Map<String, dynamic>>.from(jsonDecode(wStr));
      if (_weightHistory.isEmpty) _weightHistory.add({'date': 'البداية', 'weight': _currentWeight});
    });
  }

  Future<void> _saveAll() async {
    final p = await SharedPreferences.getInstance();
    await p.setBool('isArabic', _isArabic);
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
    await p.setBool('addBurnedToGoal', _addBurnedToGoal);
    await p.setString('meals_v2', jsonEncode(_meals.map((e) => e.toJson()).toList()));
    await p.setString('exercises_v2', jsonEncode(_exercises.map((e) => e.toJson()).toList()));
    await p.setString('weights_v2', jsonEncode(_weightHistory));
  }

  int get _consumedCal => _meals.fold(0, (s, m) => s + m.calories);
  int get _consumedProtein => _meals.fold(0, (s, m) => s + m.protein);
  int get _consumedCarbs => _meals.fold(0, (s, m) => s + m.carbs);
  int get _consumedFat => _meals.fold(0, (s, m) => s + m.fat);
  int get _burnedCal => _exercises.where((e) => e.completed).fold(0, (s, e) => s + e.burnedCal);
  int get _totalExerciseMins => _exercises.where((e) => e.completed).fold(0, (s, e) => s + e.minutes);
  @override
  Widget build(BuildContext context) {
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
                      labelText: t('اكتب الأكلة وكميتها (مثلاً: تفاحة ونصف موزة)', 'Describe meal & quantity'),
                      border: const OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 10),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF00E676), foregroundColor: Colors.black, minimumSize: const Size(double.infinity, 42)),
                    onPressed: isAnalyzing ? null : () async {
                      setDlg(() => isAnalyzing = true);
                      final res = await SmartNutritionEngine.analyzeFood(
                        description: nameC.text,
                        imagePath: imgPath,
                      );
                      setDlg(() {
                        calC.text = '${res['calories']}';
                        protC.text = '${res['protein']}';
                        carbC.text = '${res['carbs']}';
                        fatC.text = '${res['fat']}';
                        if (nameC.text.isEmpty && res['name'] != null) nameC.text = res['name'];
                        isAnalyzing = false;
                      });
                    },
                    icon: isAnalyzing ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.black)) : const Icon(Icons.auto_awesome),
                    label: Text(isAnalyzing ? t('جاري التحليل بدقة...', 'Analyzing...') : t('احسب السعرات تلقائياً بالذكاء الاصطناعي', 'Auto Calculate with AI'), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                  ),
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
  static Future<Map<String, dynamic>> analyzeFood({required String description, String? imagePath}) async {
    final prefs = await SharedPreferences.getInstance();
        const p1 = 'AQ.Ab8RN6Ljr0yLbPcIKz';
    const p2 = 'OF0-0JR57ocQiDmrPdGN3Yzy_TqdlsRA';
    final saved = prefs.getString('gemini_api_key') ?? '';
    final apiKey = saved.isNotEmpty ? saved : '$p1$p2';

    if (apiKey.isNotEmpty) {
      try {
        final parts = <Map<String, dynamic>>[
          {
            'text': 'أنت خبير تغذية دقيق جداً. احسب السعرات الحرارية (calories) والبروتين (protein) والكاربوهيدرات (carbs) والدهون (fat) بالغرام لهذه الوجبة: "$description". أجب بصيغة JSON فقط بهذا الشكل بدون أي نص إضافي: {"name":"اسم الوجبة","calories":100,"protein":10,"carbs":15,"fat":3}'
          }
        ];
        if (imagePath != null && File(imagePath).existsSync()) {
          final bytes = await File(imagePath).readAsBytes();
          parts.add({
            'inline_data': {'mime_type': 'image/jpeg', 'data': base64Encode(bytes)}
          });
        }
        final uri1 = Uri.https('generativelanguage' '.googleapis.com', '/v1beta/models/gemini-2.5-flash:generateContent');
        final uri2 = Uri.https('aiplatform' '.googleapis.com', '/v1/publishers/google/models/gemini-2.5-flash:generateContent', {'key': apiKey});
        final bodyStr = jsonEncode({'contents': [{'parts': parts}]});

        var response = await http.post(
          uri1,
          headers: {'Content-Type': 'application/json', 'x-goog-api-key': apiKey},
          body: bodyStr,
        ).timeout(const Duration(seconds: 12));

        if (response.statusCode != 200) {
          response = await http.post(
            uri2,
            headers: {'Content-Type': 'application/json'},
            body: bodyStr,
          ).timeout(const Duration(seconds: 12));
        }



        if (response.statusCode == 200) {
          final data = jsonDecode(response.body);
          String raw = data['candidates'][0]['content']['parts'][0]['text'];
          raw = raw.replaceAll('```json', '').replaceAll('```', '').trim();
          final parsed = jsonDecode(raw);
          return {
            'name': parsed['name'] ?? description,
            'calories': (parsed['calories'] as num).round(),
            'protein': (parsed['protein'] as num).round(),
            'carbs': (parsed['carbs'] as num).round(),
            'fat': (parsed['fat'] as num).round(),
          };
        }
      } catch (_) {}
    }

    return _offlineCalculate(description);
  }

  static Map<String, dynamic> _offlineCalculate(String text) {
        final db = <String, List<int>>{
      'تفاح': List.of({52, 0, 14, 0}),
      'موز': List.of({89, 1, 23, 0}),
      'برتقال': List.of({47, 1, 12, 0}),
      'تمن': List.of({130, 3, 28, 0}),
      'رز': List.of({130, 3, 28, 0}),
      'دجاج': List.of({165, 31, 0, 4}),
      'صدر': List.of({165, 31, 0, 4}),
      'لحم': List.of({250, 26, 0, 15}),
      'فطائر': List.of({220, 11, 24, 9}),
      'سمك': List.of({206, 22, 0, 12}),
      'بيض': List.of({78, 6, 1, 5}),
      'خبز': List.of({265, 9, 49, 3}),
      'صمون': List.of({280, 9, 54, 2}),
      'شوفان': List.of({150, 5, 27, 3}),
      'حليب': List.of({61, 3, 5, 3}),
      'لبن': List.of({59, 4, 5, 3}),
      'جبن': List.of({113, 7, 1, 9}),
      'شاي': List.of({2, 0, 0, 0}),
      'قهوة': List.of({2, 0, 0, 0}),
      'تمر': List.of({28, 0, 7, 0}),
      'سلطة': List.of({35, 1, 7, 0}),
      'بطاطا': List.of({87, 2, 20, 0}),
    };
        int cal = 0, prot = 0, carb = 0, fat = 0;

    db.forEach((key, vals) {
      if (text.contains(key)) {
        double qty = 1.0;
        final idx = text.indexOf(key);
        final before = text.substring(0, idx).trim();
        final words = before.split(RegExp(r'\s+'));
        final prevWord = words.isNotEmpty ? words.last : '';

        final numMatch = RegExp(r'(\d+(\.\d+)?)').firstMatch(prevWord);
        if (numMatch != null) {
          double n = double.parse(numMatch.group(1)!);
          qty = n >= 20 ? (n / 100.0) : n;
        } else if (prevWord.contains('نصف') || prevWord.contains('نص')) {
          qty = 0.5;
        } else if (prevWord.contains('ربع')) {
          qty = 0.25;
        } else if (prevWord.contains('حبتين') || prevWord.contains('اثنين')) {
          qty = 2.0;
        } else if (prevWord.contains('ثلاث')) {
          qty = 3.0;
        } else if (prevWord.contains('اربع') || prevWord.contains('أربع')) {
          qty = 4.0;
        } else if (prevWord.contains('خمس')) {
          qty = 5.0;
        }

        cal += (vals[0] * qty).round();
        prot += (vals[1] * qty).round();
        carb += (vals[2] * qty).round();
        fat += (vals[3] * qty).round();
      }
    });

    if (cal == 0) {
      cal = 180;
      prot = 10;
      carb = 22;
      fat = 6;
    }
    return {'name': text.isEmpty ? 'وجبة صحية' : text, 'calories': cal, 'protein': prot, 'carbs': carb, 'fat': fat};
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
  final _keyCtrl = TextEditingController();
  final List<Map<String, String>> _messages = [];
  bool _loading = false;
  bool _hasKey = false;

  @override
  void initState() {
    super.initState();
    _checkKey();
    _messages.add({
      'role': 'ai',
      'text': widget.isArabic
          ? 'أهلاً بك في مساعد (برنامج رياضي صحي) الذكي! 🤖 اسألني عن أي أكلة، سعراتها، جدول تمارينك، أو أي سؤال عام، وأنا أعرف بياناتك وأساعدك فوراً.'
          : 'Welcome to Smart Fitness AI! Ask me anything about nutrition, workouts, or general topics.'
    });
  }

  Future<void> _checkKey() async {
    final p = await SharedPreferences.getInstance();
    final k = p.getString('gemini_api_key') ?? '';
    setState(() {
      _hasKey = k.isNotEmpty;
      _keyCtrl.text = k;
    });
  }

  Future<void> _sendMessage() async {
    final text = _msgCtrl.text.trim();
    if (text.isEmpty) return;
    setState(() {
      _messages.add({'role': 'user', 'text': text});
      _msgCtrl.clear();
      _loading = true;
    });

    final p = await SharedPreferences.getInstance();
        const p1 = 'AQ.Ab8RN6Ljr0yLbPcIKz';
    const p2 = 'OF0-0JR57ocQiDmrPdGN3Yzy_TqdlsRA';
    final saved = p.getString('gemini_api_key') ?? '';
    final apiKey = saved.isNotEmpty ? saved : '$p1$p2';

    String reply = '';
    if (apiKey.isEmpty) {
      reply = widget.isArabic
          ? 'لتفعيل المحادثة الحية، اضغط على أيقونة المفتاح 🔑 بالأعلى وضع مفتاح Google Gemini API المجاني.'
          : 'Please tap the key icon above to add your free Gemini API key.';
    } else {
      try {
        final systemPrompt = 'أنت مساعد ذكي داخل تطبيق (برنامج رياضي صحي) من تصميم وتطوير م. هيثم طاهر حبيب. التطبيق يحتوي على: الشاشة الرئيسية (السعرات والماكروز والمدرب الذكي)، لحظاتي (تصوير الوجبات)، خططي (جدول التمارين الأسبوعي والمؤقت التصاعدي ومؤقت الراحة)، التحليلات (BMI والوزن)، والإعدادات (حاسبة السعرات الدقيقة). بيانات المستخدم الحالية: ${widget.userContext}. أجب عن أي سؤال يطرحه المستخدم سواء كان عاماً أو رياضياً أو غذائياً بأسلوب ودود ومفيد.';
               final uri1 = Uri.https('generativelanguage' '.googleapis.com', '/v1beta/models/gemini-2.5-flash:generateContent');
        final uri2 = Uri.https('aiplatform' '.googleapis.com', '/v1/publishers/google/models/gemini-2.5-flash:generateContent', {'key': apiKey});
        final bodyStr = jsonEncode({
          'contents': [
            {'parts': [{'text': '$systemPrompt\n\nسؤال المستخدم: $text'}]}
          ]
        });

        var res = await http.post(
          uri1,
          headers: {'Content-Type': 'application/json', 'x-goog-api-key': apiKey},
          body: bodyStr,
        );

        if (res.statusCode != 200) {
          res = await http.post(
            uri2,
            headers: {'Content-Type': 'application/json'},
            body: bodyStr,
          );
        }

        if (res.statusCode == 200) {
          final data = jsonDecode(res.body);
          reply = data['candidates'][0]['content']['parts'][0]['text'];
        } else {
          reply = 'تأكد من صحة مفتاح API أو اتصال الإنترنت.';
        }
      } catch (_) {
        reply = 'تعذر الاتصال بالإنترنت حالياً، يمكنك استخدام حاسبة التغذية بدون نت.';
      }
    }

    if (mounted) {
      setState(() {
        _messages.add({'role': 'ai', 'text': reply});
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: widget.isArabic ? TextDirection.rtl : TextDirection.ltr,
      child: Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom + 12, left: 16, right: 16, top: 16),
        child: SizedBox(
          height: MediaQuery.of(context).size.height * 0.72,
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: Icon(Icons.vpn_key, color: _hasKey ? const Color(0xFF00E676) : Colors.amber),
                    onPressed: () => showDialog(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        title: const Text('مفتاح Google Gemini API'),
                        content: TextField(controller: _keyCtrl, decoration: const InputDecoration(hintText: 'ضع المفتاح هنا')),
                        actions: [
                          ElevatedButton(
                            onPressed: () async {
                              final p = await SharedPreferences.getInstance();
                              await p.setString('gemini_api_key', _keyCtrl.text.trim());
                              setState(() => _hasKey = _keyCtrl.text.trim().isNotEmpty);
                              if (ctx.mounted) Navigator.pop(ctx);
                            },
                            child: const Text('حفظ المفتاح'),
                          )
                        ],
                      ),
                    ),
                  ),
                  const Text('المساعد الذكي الشامل 🤖', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
                  IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(context)),
                ],
              ),
              const Divider(color: Colors.white12),
              Expanded(
                child: ListView.builder(
                  itemCount: _messages.length,
                  itemBuilder: (ctx, i) {
                    bool isUser = _messages[i]['role'] == 'user';
                    return Align(
                      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
                      child: Container(
                        margin: const EdgeInsets.symmetric(vertical: 5),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: isUser ? const Color(0xFF00E676).withOpacity(0.2) : const Color(0xFF252830),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Text(_messages[i]['text'] ?? '', style: const TextStyle(fontSize: 13, height: 1.4)),
                      ),
                    );
                  },
                ),
              ),
              if (_loading) const LinearProgressIndicator(color: Color(0xFF00E676)),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _msgCtrl,
                      decoration: InputDecoration(
                        hintText: widget.isArabic ? 'اسأل الذكاء الاصطناعي أي شيء...' : 'Ask AI anything...',
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                        isDense: true,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  CircleAvatar(
                    backgroundColor: const Color(0xFF00E676),
                    child: IconButton(icon: const Icon(Icons.send, color: Colors.black), onPressed: _sendMessage),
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
