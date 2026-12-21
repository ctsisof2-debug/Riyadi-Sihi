import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:video_player/video_player.dart';
import 'package:share_plus/share_plus.dart';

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

// الشعار الدائري الذي يجمع صورتك واسمك م. هيثم طاهر حبيب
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
  String category; // الفطور، الغداء، العشاء، سناكات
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
  String day; // السبت، الأحد... أو عام
  String title;
  String type; // المشي، الجري، تمارين القوة، كارديو، السباحة، اليوغا
  String intensity; // خفيف، متوسط، شديد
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
  int _tabIndex = 0;
  int _selectedDayIndex = 3; // اليوم الحالي في شريط الأسبوع
  String _userName = 'هيثم';
  String _gender = 'male';
  int _age = 34;
  double _height = 175.0;
  double _currentWeight = 90.0;
  double _targetWeight = 80.0;
  String _activityLevel = 'خفيف';
  String _dietType = 'عادي اكل كل شي';

  // الأهداف اليومية الدقيقة
  int _targetCal = 1600;
  int _targetProtein = 140;
  int _targetCarbs = 140;
  int _targetFat = 53;

  // الاستهلاك اليومي
  double _waterLiters = 0.0;
  int _streakDays = 1;
  bool _addBurnedToGoal = false;
  List<MealLog> _meals = [];
  List<CustomExercise> _exercises = [];
  List<Map<String, dynamic>> _weightHistory = [];

  @override
  void initState() {
    super.initState();
    _loadAll();
  }

  Future<void> _loadAll() async {
    final p = await SharedPreferences.getInstance();
    setState(() {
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

    return Scaffold(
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
        title: const Text('برنامج رياضي صحي', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.info_outline, color: Color(0xFF00E676)),
            tooltip: 'حول التطبيق',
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
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home_filled), label: 'الرئيسية'),
          BottomNavigationBarItem(icon: Icon(Icons.camera_alt_outlined), label: 'لحظاتي'),
          BottomNavigationBarItem(icon: Icon(Icons.calendar_month_outlined), label: 'خططي'),
          BottomNavigationBarItem(icon: Icon(Icons.bar_chart_rounded), label: 'التحليلات'),
          BottomNavigationBarItem(icon: Icon(Icons.settings_outlined), label: 'الإعدادات'),
        ],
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

    final days = ['السبت', 'الأحد', 'الإثنين', 'اليوم', 'الأربعاء', 'الخميس', 'الجمعة'];
    final nums = ['18', '19', '20', '21', '22', '23', '24'];

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 90),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // شريط أيام الأسبوع التفاعلي مثل الفيديو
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

          // بطاقة السعرات المتبقية الكبيرة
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
                    const Text('السعرات المتبقية', style: TextStyle(color: Colors.grey, fontSize: 14)),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // البطاقات الثلاث التفاعلية: البروتين المتبقي / الكارب المتبقي / الدهون المتبقية
          Row(
            children: [
              Expanded(child: _MacroFlipCard(title: 'البروتين\nالمتبقي', remaining: remProtein, consumed: _consumedProtein, target: _targetProtein, icon: '🥚', color: const Color(0xFFFF7043))),
              const SizedBox(width: 10),
              Expanded(child: _MacroFlipCard(title: 'الكارب\nالمتبقي', remaining: remCarbs, consumed: _consumedCarbs, target: _targetCarbs, icon: '🌾', color: const Color(0xFFFFCA28))),
              const SizedBox(width: 10),
              Expanded(child: _MacroFlipCard(title: 'الدهون\nالمتبقية', remaining: remFat, consumed: _consumedFat, target: _targetFat, icon: '🧈', color: const Color(0xFF42A5F5))),
            ],
          ),
          const SizedBox(height: 14),
          // أزرار الوصول السريع الثلاثة (الوجبات - التمارين - الصحة)
          Row(
            children: [
              Expanded(child: _quickNavBox('الوجبات', 'طعامك اليومي', Icons.restaurant_menu, Colors.blueAccent, () => _showAddMealOptions('الفطور'))),
              const SizedBox(width: 8),
              Expanded(child: _quickNavBox('التمارين', 'نشاط رياضي', Icons.fitness_center, Colors.amber, () => setState(() => _tabIndex = 2))),
              const SizedBox(width: 8),
              Expanded(child: _quickNavBox('الصحة', 'بياناتك الحيوية', Icons.monitor_heart, Colors.pinkAccent, () => setState(() => _tabIndex = 3))),
            ],
          ),
          const SizedBox(height: 20),

          // قسم الوجبات المسجلة
          const Text('الوجبات المسجلة', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          _mealCategoryTile('الفطور', '☀️'),
          _mealCategoryTile('الغداء', '🍽️'),
          _mealCategoryTile('العشاء', '🍱'),
          _mealCategoryTile('سناكات', '🍪'),
          const SizedBox(height: 20),

          // قسم التمارين المسجلة
          const Text('التمارين المسجلة', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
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
                          const Text('إجمالي اليوم', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                          Text('$_burnedCal سعرة • $_totalExerciseMins دقيقة تمرين', style: const TextStyle(color: Colors.grey, fontSize: 13)),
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
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text('السعرات المحروقة', style: TextStyle(fontWeight: FontWeight.bold)),
                          Text('نضيف السعرات اللي حرقتها لهدفك اليومي', style: TextStyle(color: Colors.grey, fontSize: 11)),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // قسم البيانات الحيوية (شرب الماء + الوزن)
          const Text('البيانات الحيوية', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: const Color(0xFF1A1C20), borderRadius: BorderRadius.circular(18)),
            child: Row(
              children: [
                ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.blueAccent, foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                  onPressed: _showAddWaterSheet,
                  child: const Text('إضافة ماء'),
                ),
                const Spacer(),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text('${_waterLiters.toStringAsFixed(2)} لتر', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                    const Text('الماء المستهلك', style: TextStyle(color: Colors.grey, fontSize: 12)),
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
                  label: const Text('تسجيل'),
                ),
                const Spacer(),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text('${_currentWeight.toStringAsFixed(1)} كج', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                    Text('الهدف: ${_targetWeight.toStringAsFixed(1)} كج', style: const TextStyle(color: Color(0xFF00E676), fontSize: 12)),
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

  Widget _mealCategoryTile(String cat, String emoji) {
    final catMeals = _meals.where((m) => m.category == cat).toList();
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
          onPressed: () => _showAddMealOptions(cat),
        ),
        title: Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(cat, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                Text('$cals سعرة • $prot بروتين | $carb كارب | $fat دهون', style: const TextStyle(color: Colors.grey, fontSize: 11)),
              ],
            ),
            const SizedBox(width: 10),
            Text(emoji, style: const TextStyle(fontSize: 26)),
          ],
        ),
        children: catMeals.map((m) => ListTile(
          title: Text(m.name),
          subtitle: Text('${m.calories} سعرة (${m.protein}p / ${m.carbs}c / ${m.fat}f)'),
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
                label: const Text('إضافة تمرين / كورس', style: TextStyle(fontWeight: FontWeight.bold)),
              ),
              const Text('جدول تماريني وكورساتي', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: const Color(0xFF1A1C20), borderRadius: BorderRadius.circular(16)),
            child: const Row(
              children: [
                Text('💡', style: TextStyle(fontSize: 22)),
                SizedBox(width: 10),
                Expanded(child: Text('أضف تمارينك لكل يوم (مشي، كارديو، قوة) وارفع صور أو فيديوهات توضيحية للحركة بدون الحاجة للإنترنت.', style: TextStyle(color: Colors.grey, fontSize: 12))),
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
                      child: Text(dayEx.isEmpty ? 'يوم راحة 😴' : '${dayEx.length} تمارين 💪', style: TextStyle(fontSize: 12, color: dayEx.isEmpty ? Colors.grey : const Color(0xFF00E676), fontWeight: FontWeight.bold)),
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
                        label: Text('أضف تمرين ليوم $dayName', style: const TextStyle(color: Color(0xFF00E676))),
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
                        subtitle: Text('${ex.type} • ${ex.intensity} • ${ex.minutes} دقيقة • ${ex.setsReps} (${ex.burnedCal} سعرة)', style: const TextStyle(fontSize: 12, color: Color(0xFF00E676))),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                          onPressed: () {
                            setState(() => _exercises.remove(ex));
                            _saveAll();
                          },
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
          const Text('لحظاتي ويومياتي الغذائية 📸', style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold)),
          const SizedBox(height: 6),
          const Text('صوّر وجباتك واحفظ ذكريات التزامك الصحي', style: TextStyle(color: Colors.grey, fontSize: 13)),
          const SizedBox(height: 16),
          Expanded(
            child: photoMeals.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.camera_alt_outlined, size: 64, color: Colors.grey),
                        const SizedBox(height: 12),
                        const Text('لا توجد صور وجبات مسجلة بعد', style: TextStyle(color: Colors.grey)),
                        const SizedBox(height: 12),
                        ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF00E676), foregroundColor: Colors.black),
                          onPressed: () => _showAddMealOptions('الغداء'),
                          icon: const Icon(Icons.camera_alt),
                          label: const Text('صوّر وجبتك الآن'),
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
                                  Text('${m.calories} سعرة • ${m.protein}g بروتين • ${m.carbs}g كارب • ${m.fat}g دهون', style: const TextStyle(color: Color(0xFF00E676), fontSize: 12)),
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
    String bmiStatus = bmi < 18.5 ? 'نقص في الوزن' : (bmi < 25 ? 'وزن مثالي وصحي ✅' : (bmi < 30 ? 'زيادة معتدلة في الوزن' : 'سمنة - تحتاج خطة تنشيف'));

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 90),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          const Text('التحليلات ومؤشرات التقدم 📊', style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(color: const Color(0xFF1A1C20), borderRadius: BorderRadius.circular(20)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                const Text('مؤشر كتلة الجسم (BMI)', style: TextStyle(color: Colors.grey, fontSize: 13)),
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
                const Text('سجل قياسات الوزن', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                const SizedBox(height: 10),
                ..._weightHistory.reversed.map((w) => ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Text('${w['weight']} كج', style: const TextStyle(color: Color(0xFF00E676), fontWeight: FontWeight.bold, fontSize: 16)),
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
          const Text('الإعدادات وحاسبة السعرات', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 14),

          // بطاقة الملف الشخصي والتوقيع الدائري
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: const Color(0xFF1A1C20), borderRadius: BorderRadius.circular(20)),
            child: Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.edit, color: Color(0xFF00E676)),
                  onPressed: _showEditProfileDialog,
                ),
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

          // بطاقة خطتك وهدفك وحاسبة السعرات الدقيقة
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
                      label: const Text('حاسبة دقيقة <', style: TextStyle(color: Colors.blueAccent, fontWeight: FontWeight.bold)),
                    ),
                    const Text('هدفي وسعراتي اليومية 🎯', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  ],
                ),
                const Divider(color: Colors.white12),
                _infoRow('الوزن المستهدف', '${_targetWeight.toStringAsFixed(1)} كج'),
                _infoRow('السعرات اليومية', '$_targetCal سعرة'),
                _infoRow('مستوى النشاط', _activityLevel),
                _infoRow('نظام الأكل', _dietType),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _miniMacro('دهون', '${_targetFat}g', Colors.blueAccent),
                    _miniMacro('كارب', '${_targetCarbs}g', Colors.amber),
                    _miniMacro('بروتين', '${_targetProtein}g', Colors.deepOrangeAccent),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // بطاقة بياناتي
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: const Color(0xFF1A1C20), borderRadius: BorderRadius.circular(20)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    TextButton(
                      onPressed: _showEditProfileDialog,
                      child: const Text('تعديل <', style: TextStyle(color: Colors.blueAccent)),
                    ),
                    const Text('بياناتي الجسدية', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  ],
                ),
                const Divider(color: Colors.white12),
                _infoRow('الجنس', _gender == 'male' ? 'ذكر 👨' : 'أنثى 👩'),
                _infoRow('العمر', '$_age سنة'),
                _infoRow('الطول', '${_height.toStringAsFixed(0)} سم'),
                _infoRow('الوزن الحالي', '${_currentWeight.toStringAsFixed(1)} كج'),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // تسجيل الدخول الاجتماعي ومشاركة التطبيق للأجر
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: const Color(0xFF1A1C20), borderRadius: BorderRadius.circular(20)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                const Text('الربط الاجتماعي ونشر التطبيق 🌐', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                const SizedBox(height: 10),
                _socialLoginTile('تسجيل الدخول عبر Google', Icons.g_mobiledata, Colors.redAccent),
                _socialLoginTile('تسجيل الدخول عبر Facebook', Icons.facebook, Colors.blueAccent),
                _socialLoginTile('مشاركة عبر Instagram / TikTok', Icons.share, Colors.purpleAccent),
                const SizedBox(height: 12),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF00E676), foregroundColor: Colors.black, minimumSize: const Size(double.infinity, 48)),
                  onPressed: () => Share.share('حمّل تطبيق (برنامج رياضي صحي) المجاني لوجه الله تعالى - تصميم وتطوير م. هيثم طاهر حبيب!'),
                  icon: const Icon(Icons.volunteer_activism),
                  label: const Text('انشر البرنامج لوجه الله تعالى', style: TextStyle(fontWeight: FontWeight.bold)),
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
      title: Text(title, textAlign: TextAlign.right, style: const TextStyle(fontSize: 14)),
      trailing: const Icon(Icons.chevron_left, color: Colors.grey),
      onTap: () {
        _showEditProfileDialog();
      },
    );
  }
  // حاسبة السعرات الدقيقة (تعتمد معادلة Mifflin المعدلة + عجز ذكي ومنطقي للذكر والأنثى)
  void _showAccurateCalorieCalculatorSheet() {
    String calcGender = _gender;
    final ageC = TextEditingController(text: '$_age');
    final heightC = TextEditingController(text: '${_height.toInt()}');
    final weightC = TextEditingController(text: '${_currentWeight.toInt()}');
    double actFactor = 1.25; // معامل نشاط واقعي غير مبالغ فيه
    int? maintainCal;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF1A1C20),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModal) => Directionality(
          textDirection: TextDirection.rtl,
          child: Padding(
            padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom + 20, left: 20, right: 20, top: 20),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('حاسبة السعرات والماكروز الدقيقة 🎯', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(child: ChoiceChip(label: const Center(child: Text('ذكر 👨')), selected: calcGender == 'male', selectedColor: const Color(0xFF00E676), labelStyle: TextStyle(color: calcGender == 'male' ? Colors.black : Colors.white), onSelected: (_) => setModal(() => calcGender = 'male'))),
                      const SizedBox(width: 10),
                      Expanded(child: ChoiceChip(label: const Center(child: Text('أنثى 👩')), selected: calcGender == 'female', selectedColor: const Color(0xFF00E676), labelStyle: TextStyle(color: calcGender == 'female' ? Colors.black : Colors.white), onSelected: (_) => setModal(() => calcGender = 'female'))),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(child: TextField(controller: ageC, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'العمر', border: OutlineInputBorder()))),
                      const SizedBox(width: 8),
                      Expanded(child: TextField(controller: heightC, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'الطول (سم)', border: OutlineInputBorder()))),
                      const SizedBox(width: 8),
                      Expanded(child: TextField(controller: weightC, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'الوزن (كج)', border: OutlineInputBorder()))),
                    ],
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<double>(
                    value: actFactor,
                    decoration: const InputDecoration(labelText: 'مستوى النشاط الحقيقي', border: OutlineInputBorder()),
                    items: const [
                      DropdownMenuItem(value: 1.15, child: Text('بيني وبينك ما أتمرن (مكتبي)')),
                      DropdownMenuItem(value: 1.25, child: Text('ع الخفيف (1-3 أيام بالأسبوع)')),
                      DropdownMenuItem(value: 1.38, child: Text('رياضي منتظم (3-5 أيام)')),
                      DropdownMenuItem(value: 1.50, child: Text('رياضي محترف (يومياً)')),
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
                      // معادلة دقيقة ومنطقية جداً
                      double bmr = (10 * w) + (6.25 * h) - (5 * a) + (calcGender == 'male' ? 5 : -161);
                      setModal(() => maintainCal = (bmr * actFactor).round());
                    },
                    child: const Text('احسب سعراتي بدقة', style: TextStyle(fontWeight: FontWeight.bold)),
                  ),
                  if (maintainCal != null) ...[
                    const SizedBox(height: 14),
                    _calcResultTile('نزول الوزن (تنشيف ذكي) 🔥', (maintainCal! * 0.78).round(), Colors.orangeAccent, ctx),
                    _calcResultTile('تثبيت الوزن الحالي ⚖️', maintainCal!, Colors.blueAccent, ctx),
                    _calcResultTile('زيادة الوزن (تضخيم صافي) 💪', (maintainCal! * 1.15).round(), const Color(0xFF00E676), ctx),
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
        subtitle: Text('$cals سعرة • ${prot}g بروتين | ${carbs}g كارب | ${fat}g دهون', style: TextStyle(color: c, fontSize: 12, fontWeight: FontWeight.bold)),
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
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('تم اعتماد خطة $cals سعرة بنجاح!')));
          },
          child: const Text('اعتماد'),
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
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: const Text('تعديل الاسم والهدف'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: nameC, decoration: const InputDecoration(labelText: 'الاسم')),
              const SizedBox(height: 10),
              TextField(controller: targetWC, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'الوزن المستهدف (كج)')),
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
              child: const Text('حفظ'),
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
        textDirection: TextDirection.rtl,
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
        textDirection: TextDirection.rtl,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('إضافة سريعة ⚡', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(child: _menuCard('صوّر أكلك 📸', Colors.blueAccent, () { Navigator.pop(ctx); _addMealWithCameraOrManual('الغداء', withPhoto: true); })),
                  const SizedBox(width: 10),
                  Expanded(child: _menuCard('إدخال وجبة 🍽️', Colors.orangeAccent, () { Navigator.pop(ctx); _addMealWithCameraOrManual('الغداء', withPhoto: false); })),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(child: _menuCard('إضافة تمرين 💪', const Color(0xFF00E676), () { Navigator.pop(ctx); _showAddExerciseModal(); })),
                  const SizedBox(width: 10),
                  Expanded(child: _menuCard('إضافة ماء 💧', Colors.lightBlueAccent, () { Navigator.pop(ctx); _showAddWaterSheet(); })),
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
        textDirection: TextDirection.rtl,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('كيف تبي تضيف أكل ($category)؟', style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
              const SizedBox(height: 14),
              ListTile(
                leading: const CircleAvatar(backgroundColor: Colors.blueAccent, child: Icon(Icons.camera_alt, color: Colors.white)),
                title: const Text('صوّر الأكل من الكاميرا أو المعرض'),
                subtitle: const Text('احفظ صورة وجبتك في لحظاتي'),
                onTap: () { Navigator.pop(ctx); _addMealWithCameraOrManual(category, withPhoto: true); },
              ),
              ListTile(
                leading: const CircleAvatar(backgroundColor: Colors.green, child: Icon(Icons.edit_note, color: Colors.white)),
                title: const Text('إدخال يدوي للسعرات والماكروز'),
                subtitle: const Text('اكتب اسم الوجبة والسعرات والبروتين والكارب والدهون'),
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
    final protC = TextEditingController(text: '25');
    final carbC = TextEditingController(text: '40');
    final fatC = TextEditingController(text: '10');

    if (!mounted) return;
    showDialog(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: Text('تسجيل وجبة ($category)'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(controller: nameC, decoration: const InputDecoration(labelText: 'اسم الوجبة (مثلاً: صدر دجاج وأرز)')),
                TextField(controller: calC, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'السعرات الحرارية')),
                Row(
                  children: [
                    Expanded(child: TextField(controller: protC, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'بروتين (g)'))),
                    const SizedBox(width: 6),
                    Expanded(child: TextField(controller: carbC, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'كارب (g)'))),
                    const SizedBox(width: 6),
                    Expanded(child: TextField(controller: fatC, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'دهون (g)'))),
                  ],
                )
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
            ElevatedButton(
              onPressed: () {
                if (nameC.text.isNotEmpty) {
                  setState(() {
                    _meals.add(MealLog(
                      category: category,
                      name: nameC.text,
                      calories: int.tryParse(calC.text) ?? 300,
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
              child: const Text('حفظ الوجبة'),
            )
          ],
        ),
      ),
    );
  }
  void _showAddExerciseModal({String defaultDay = 'السبت'}) {
    final titleC = TextEditingController();
    final minsC = TextEditingController(text: '45');
    final setsC = TextEditingController(text: '4 جولات × 12 تكرار');
    String selDay = defaultDay;
    String selType = 'تمارين القوة';
    String selIntensity = 'متوسط';
    String mediaPath = '';
    bool isVid = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF1A1C20),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModal) => Directionality(
          textDirection: TextDirection.rtl,
          child: Padding(
            padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom + 20, left: 20, right: 20, top: 20),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('إضافة تمرين أو كورس للجدول 💪', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    value: selDay,
                    decoration: const InputDecoration(labelText: 'اليوم في الجدول', border: OutlineInputBorder()),
                    items: ['السبت', 'الأحد', 'الإثنين', 'الثلاثاء', 'الأربعاء', 'الخميس', 'الجمعة'].map((d) => DropdownMenuItem(value: d, child: Text(d))).toList(),
                    onChanged: (v) => setModal(() => selDay = v!),
                  ),
                  const SizedBox(height: 10),
                  TextField(controller: titleC, decoration: const InputDecoration(labelText: 'اسم التمرين (مثلاً: المشي السريع / صدر مستوي)', border: OutlineInputBorder())),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    value: selType,
                    decoration: const InputDecoration(labelText: 'نوع التمرين', border: OutlineInputBorder()),
                    items: ['المشي', 'الجري', 'تمارين القوة', 'كارديو', 'السباحة', 'اليوغا'].map((t) => DropdownMenuItem(value: t, child: Text(t))).toList(),
                    onChanged: (v) => setModal(() => selType = v!),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(child: TextField(controller: minsC, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'المدة (دقيقة)', border: OutlineInputBorder()))),
                      const SizedBox(width: 8),
                      Expanded(child: TextField(controller: setsC, decoration: const InputDecoration(labelText: 'الجولات والتكرارات', border: OutlineInputBorder()))),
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
                          label: const Text('صورة / متحركة GIF'),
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
                          label: const Text('فيديو الحركة'),
                        ),
                      ),
                    ],
                  ),
                  if (mediaPath.isNotEmpty) const Padding(padding: EdgeInsets.only(top: 6), child: Text('✅ تم إرفاق ملف التمرين بنجاح', style: TextStyle(color: Color(0xFF00E676)))),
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
                            intensity: selIntensity,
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
                    child: const Text('حفظ التمرين', style: TextStyle(fontWeight: FontWeight.bold)),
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
            const Text('إضافة ماء 💧', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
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
                child: Text('+ ${amt.toStringAsFixed(2)} لتر'),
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
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: const Text('تسجيل الوزن الحالي (كج)'),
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
              child: const Text('حفظ'),
            )
          ],
        ),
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

  const _MacroFlipCard({required this.title, required this.remaining, required this.consumed, required this.target, required this.icon, required this.color});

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
                  Text('المستهلك: ${widget.consumed}g', style: TextStyle(fontSize: 12, color: widget.color, fontWeight: FontWeight.bold)),
                  const Divider(color: Colors.white12, height: 12),
                  Text('الهدف: ${widget.target}g', style: const TextStyle(fontSize: 12, color: Colors.grey)),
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
