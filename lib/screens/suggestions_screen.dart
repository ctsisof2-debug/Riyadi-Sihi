import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../ai_service.dart';
import '../models.dart';

class SuggestionsScreen extends StatefulWidget {
  final double currentWeight;
  final double targetWeight;
  final int targetCal;
  final void Function(MealLog meal) onAddMeal;
  final void Function(String title, String setsReps, int restSeconds)? onAddExerciseToCourse;

  const SuggestionsScreen({
    super.key,
    required this.currentWeight,
    required this.targetWeight,
    required this.targetCal,
    required this.onAddMeal,
    this.onAddExerciseToCourse,
  });

  @override
  State<SuggestionsScreen> createState() => _SuggestionsScreenState();
}

class _SuggestionsScreenState extends State<SuggestionsScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabCtrl;

  // Tab 1: Smart Nutrition with Free Search
  final TextEditingController _searchCtrl = TextEditingController();
  String _selectedGoal = 'تنشيف / خسارة وزن';
  bool _generatingPlan = false;
  String _aiNutritionResult = '';
  int _planSeed = 0;

  // Tab 2: Custom Meal Plan (جدولي الغذائي الخاص)
  List<Map<String, dynamic>> _customMeals = [];

  // Tab 3: 12-Month Exercise Encyclopedia
  int _selectedMonth = 1; // 1..12
  String _selectedSpecialty = 'بناء الأجسام';
  bool _loadingDb = false;
  List<Map<String, dynamic>> _remoteExercises = [];
  Map<String, List<Map<String, dynamic>>> _userMonthExercises = {};

  static const List<String> _goals = [
    'تنشيف / خسارة وزن',
    'تضخيم وبناء عضل',
    'ثبات ومحافظة',
  ];

  static const List<String> _specialties = [
    'بناء الأجسام',
    'الفتنس',
    'الهت HIIT',
    'الكروس فيت',
    'نحت البطن والسكس باك',
    'اللياقة العامة',
  ];

  String get _levelForMonth {
    if (_selectedMonth <= 3) return 'مبتدئ';
    if (_selectedMonth <= 7) return 'متوسط';
    return 'محترف';
  }

  String get _monthKey => '${_selectedSpecialty}_m$_selectedMonth';

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 3, vsync: this);
    _loadLocalData();
    _fetchFreeExerciseDb();
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadLocalData() async {
    final p = await SharedPreferences.getInstance();
    final cmStr = p.getString('custom_meal_plan_v1');
    if (cmStr != null && cmStr.isNotEmpty) {
      try {
        _customMeals = List<Map<String, dynamic>>.from(jsonDecode(cmStr));
      } catch (_) {}
    }
    final ueStr = p.getString('user_month_exercises_v1');
    if (ueStr != null && ueStr.isNotEmpty) {
      try {
        final map = Map<String, dynamic>.from(jsonDecode(ueStr));
        _userMonthExercises = map.map(
          (k, v) => MapEntry(k, List<Map<String, dynamic>>.from(v as List)),
        );
      } catch (_) {}
    }
    if (mounted) setState(() {});
  }

  Future<void> _saveCustomMeals() async {
    final p = await SharedPreferences.getInstance();
    await p.setString('custom_meal_plan_v1', jsonEncode(_customMeals));
  }

  Future<void> _saveUserMonthExercises() async {
    final p = await SharedPreferences.getInstance();
    await p.setString(
      'user_month_exercises_v1',
      jsonEncode(_userMonthExercises),
    );
  }

  Future<void> _fetchFreeExerciseDb() async {
    setState(() => _loadingDb = true);
    try {
      final uri = Uri.parse(
        'https://raw.githubusercontent.com/yuhonas/free-exercise-db/main/dist/exercises.json',
      );
      final res = await http.get(uri).timeout(const Duration(seconds: 10));
      if (res.statusCode == 200) {
        final decoded = jsonDecode(utf8.decode(res.bodyBytes)) as List;
        if (mounted) {
          setState(() {
            _remoteExercises = decoded
                .take(120)
                .map((e) => Map<String, dynamic>.from(e as Map))
                .toList();
          });
        }
      }
    } catch (_) {
      // Offline fallback curated list is always available.
    } finally {
      if (mounted) setState(() => _loadingDb = false);
    }
  }

  Future<void> _generateSmartNutritionPlan() async {
    final query = _searchCtrl.text.trim();
    _planSeed++;
    setState(() => _generatingPlan = true);
    try {
      final prompt =
          'اقترح خطة غذائية يومية متنوعة وغير مكررة (خيار رقم $_planSeed) بالعربية تناسب هدف "$_selectedGoal"'
          '${query.isNotEmpty ? ' وتعتمد على بحث المستخدم: "$query"' : ''}. '
          'الوزن الحالي: ${widget.currentWeight} كغ، الهدف: ${widget.targetWeight} كغ، السعرات المستهدفة: ${widget.targetCal}. '
          'أضف: 1) وجبات متنوعة (فطور/غداء/عشاء/سناك) مع السعرات والبروتين، '
          '2) مقارن البدائل الصحية الذكي (بدائل أقل سعرات وأعلى فائدة)، '
          '3) إرشادات طبية وعلمية دقيقة.';
      final res = await AiService.askCoach(
        prompt: prompt,
        contextSummary: 'بحث حر في التغذية الذكية',
      );
      if (mounted) {
        setState(() => _aiNutritionResult = res);
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _aiNutritionResult = _fallbackDiversePlan(query);
        });
      }
    } finally {
      if (mounted) setState(() => _generatingPlan = false);
    }
  }

  String _fallbackDiversePlan(String query) {
    final variants = [
      '• فطور: شوفان بالحليب الخالي الدسم + موزة + بذور شيا (~380 سعرة | 18غ بروتين)\n'
          '• غداء: صدر دجاج مشوي بالأعشاب + كينوا أو أرز بسمتي + سلطة خضراء (~520 سعرة | 45غ بروتين)\n'
          '• سناك: زبادي يوناني مع حفنة لوز نيء (~210 سعرة | 17غ بروتين)\n'
          '• عشاء: تونة مصفاة مع خضار مشوية وخبز أسمر (~360 سعرة | 34غ بروتين)',
      '• فطور: 3 بيض أومليت بالسبانخ والطماطم + توست أسمر (~390 سعرة | 25غ بروتين)\n'
          '• غداء: سمك سلمون أو فيليه مشوي + بطاطا حلوة مشوية + بروكلي (~540 سعرة | 42غ بروتين)\n'
          '• سناك: تفاحة مع ملعقة زبدة فول سوداني طبيعية (~195 سعرة | 6غ بروتين)\n'
          '• عشاء: جبن قريش مع خيار وزيت زيتون خفيف (~280 سعرة | 28غ بروتين)',
      '• فطور: سموذي بروتين بالتوت والشوفان وحليب اللوز (~360 سعرة | 28غ بروتين)\n'
          '• غداء: لحم بقري قليل الدهن مشوي + برغل + سلطة جرجير (~560 سعرة | 44غ بروتين)\n'
          '• سناك: حمص مسلوق متبل بالليمون والكمون (~180 سعرة | 10غ بروتين)\n'
          '• عشاء: ديك رومي مشوي مع شوربة عدس خفيفة (~340 سعرة | 35غ بروتين)',
    ];
    final chosen = variants[_planSeed % variants.length];
    return 'خطة مقترحة لهدف ($_selectedGoal)${query.isNotEmpty ? ' بناءً على "$query"' : ''}:\n\n'
        '$chosen\n\n'
        '🔄 مقارن البدائل الصحية:\n'
        '• الأرز الأبيض → برغل أو كينوا (ألياف أعلى وامتصاص أبطأ).\n'
        '• العصائر المحلاة → فاكهة كاملة أو ماء بالنعناع والليمون.\n'
        '• القلي بالزيت → الشوي أو القلاية الهوائية لتوفير 180–250 سعرة.\n\n'
        '🩺 إرشاد علمي: احرص على شرب 35 مل ماء لكل كغ من وزنك وتوزيع البروتين على 3–4 وجبات يومياً.';
  }

  Future<void> _showAddCustomMealDialog() async {
    final nameCtrl = TextEditingController();
    final calCtrl = TextEditingController();
    final notesCtrl = TextEditingController();
    String category = 'الفطور';
    String imagePath = '';

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDlg) => Directionality(
          textDirection: TextDirection.rtl,
          child: AlertDialog(
            title: const Text('إضافة وجبة لجدولي الخاص'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DropdownButtonFormField<String>(
                    value: category,
                    decoration: const InputDecoration(labelText: 'التصنيف'),
                    items: const ['الفطور', 'الغداء', 'العشاء', 'سناك']
                        .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                        .toList(),
                    onChanged: (v) => setDlg(() => category = v ?? 'الفطور'),
                  ),
                  TextField(
                    controller: nameCtrl,
                    decoration: const InputDecoration(labelText: 'اسم الوجبة'),
                  ),
                  TextField(
                    controller: calCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'السعرات (اختياري)'),
                  ),
                  TextField(
                    controller: notesCtrl,
                    decoration: const InputDecoration(labelText: 'ملاحظات أو مكونات'),
                  ),
                  const SizedBox(height: 10),
                  OutlinedButton.icon(
                    onPressed: () async {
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
                          final dest = File(
                            '${dir.path}/meal_${DateTime.now().millisecondsSinceEpoch}.$ext',
                          );
                          await File(picked.path).copy(dest.path);
                          setDlg(() => imagePath = dest.path);
                        }
                      } catch (_) {}
                    },
                    icon: const Icon(Icons.add_a_photo_rounded),
                    label: Text(
                      imagePath.isEmpty ? 'إرفاق صورة للطبق' : 'تم إرفاق الصورة ✓',
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('إلغاء'),
              ),
              ElevatedButton(
                onPressed: () {
                  if (nameCtrl.text.trim().isEmpty) return;
                  setState(() {
                    _customMeals.add({
                      'id': DateTime.now().millisecondsSinceEpoch.toString(),
                      'category': category,
                      'name': nameCtrl.text.trim(),
                      'calories': int.tryParse(calCtrl.text.trim()) ?? 0,
                      'notes': notesCtrl.text.trim(),
                      'imagePath': imagePath,
                    });
                  });
                  _saveCustomMeals();
                  Navigator.pop(ctx);
                },
                child: const Text('حفظ'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _showAddCustomMonthExerciseDialog() async {
    final nameCtrl = TextEditingController();
    final benefitCtrl = TextEditingController();
    final howCtrl = TextEditingController();
    String imagePath = '';

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDlg) => Directionality(
          textDirection: TextDirection.rtl,
          child: AlertDialog(
            title: Text('إضافة تمرين - شهر $_selectedMonth'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: nameCtrl,
                    decoration: const InputDecoration(labelText: 'اسم التمرين'),
                  ),
                  TextField(
                    controller: benefitCtrl,
                    decoration: const InputDecoration(labelText: 'الفائدة / العضلة المستهدفة'),
                  ),
                  TextField(
                    controller: howCtrl,
                    decoration: const InputDecoration(labelText: 'طريقة الأداء'),
                  ),
                  const SizedBox(height: 10),
                  OutlinedButton.icon(
                    onPressed: () async {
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
                          final dest = File(
                            '${dir.path}/month_ex_${DateTime.now().millisecondsSinceEpoch}.$ext',
                          );
                          await File(picked.path).copy(dest.path);
                          setDlg(() => imagePath = dest.path);
                        }
                      } catch (_) {}
                    },
                    icon: const Icon(Icons.image_rounded),
                    label: Text(
                      imagePath.isEmpty ? 'إرفاق صورة للتمرين' : 'تم إرفاق الصورة ✓',
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('إلغاء'),
              ),
              ElevatedButton(
                onPressed: () {
                  if (nameCtrl.text.trim().isEmpty) return;
                  setState(() {
                    final list = _userMonthExercises.putIfAbsent(_monthKey, () => []);
                    list.add({
                      'name': nameCtrl.text.trim(),
                      'muscles': benefitCtrl.text.trim(),
                      'how': howCtrl.text.trim(),
                      'localImage': imagePath,
                    });
                  });
                  _saveUserMonthExercises();
                  Navigator.pop(ctx);
                },
                child: const Text('إضافة'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<Map<String, String>> _curatedExercises() {
    final level = _levelForMonth;
    final reps = level == 'مبتدئ'
        ? '3 × 12'
        : (level == 'متوسط' ? '4 × 10' : '5 × 8-12');
    final rest = level == 'مبتدئ' ? '60' : (level == 'متوسط' ? '75' : '90');

    final base = <String, List<Map<String, String>>>{
      'بناء الأجسام': [
        {
          'name': 'ضغط الصدر بالبار / الدمبل',
          'muscles': 'الصدر، الترايسبس، الأكتاف الأمامية',
          'how': 'استلقِ بثبات مع شد لوحي الكتف، انزل بالوزن ببطء لمنتصف الصدر ثم ادفع للأعلى بتحكم.',
          'image': 'https://raw.githubusercontent.com/yuhonas/free-exercise-db/main/exercises/Barbell_Bench_Press_-_Medium_Grip/0.jpg',
        },
        {
          'name': 'القرفصاء الحر (سكوات)',
          'muscles': 'الفخذ الأمامي والخلفي، المؤخرة، أسفل الظهر',
          'how': 'حافظ على استقامة الظهر، انزل بالورك للخلف والأسفل حتى توازي الفخذين مع الأرض ثم اصعد بقوة.',
          'image': 'https://raw.githubusercontent.com/yuhonas/free-exercise-db/main/exercises/Barbell_Full_Squat/0.jpg',
        },
        {
          'name': 'السحب العلوي للظهر',
          'muscles': 'الظهر العريض، البايسبس',
          'how': 'اجذب المقبض نحو أعلى الصدر مع تقريب لوحي الكتف وتجنب التأرجح بالجسم.',
          'image': 'https://raw.githubusercontent.com/yuhonas/free-exercise-db/main/exercises/Wide-Grip_Lat_Pulldown/0.jpg',
        },
      ],
      'الفتنس': [
        {
          'name': 'الطعن المتبادل (لانجز)',
          'muscles': 'الأرجل، التوازن، المؤخرة',
          'how': 'خذ خطوة واسعة للأمام واخفض الركبة الخلفية نحو الأرض مع الحفاظ على استقامة الجذع.',
          'image': 'https://raw.githubusercontent.com/yuhonas/free-exercise-db/main/exercises/Dumbbell_Lunges/0.jpg',
        },
        {
          'name': 'ضغط الأكتاف بالدمبل',
          'muscles': 'الأكتاف الأمامية والجانبية، الترايسبس',
          'how': 'ادفع الدمبلز للأعلى باستقامة فوق الرأس ثم انزل بهدوء لمستوى الأذنين.',
          'image': 'https://raw.githubusercontent.com/yuhonas/free-exercise-db/main/exercises/Dumbbell_Shoulder_Press/0.jpg',
        },
      ],
      'الهت HIIT': [
        {
          'name': 'قفز النجمة (جامبينغ جاكس)',
          'muscles': 'الجسم كامل، القلب واللياقة التنفسية',
          'how': 'نفذ الحركة بسرعة عالية لمدة 30 ثانية ثم استرح 15 ثانية وكرر.',
          'image': 'https://raw.githubusercontent.com/yuhonas/free-exercise-db/main/exercises/Jumping_Jacks/0.jpg',
        },
        {
          'name': 'متسلق الجبال (ماونتن كلايمبر)',
          'muscles': 'البطن، الأكتاف، اللياقة الهوائية',
          'how': 'من وضع الضغط، اسحب الركبتين بالتبادل بسرعة نحو الصدر مع تثبيت الحوض.',
          'image': 'https://raw.githubusercontent.com/yuhonas/free-exercise-db/main/exercises/Mountain_Climbers/0.jpg',
        },
      ],
      'الكروس فيت': [
        {
          'name': 'تأرجح الكيتلبيل',
          'muscles': 'أسفل الظهر، الوركين، الأكتاف، التحمل',
          'how': 'ادفع الوزن بقوة من الوركين مع شد الجذع والحفاظ على استقامة الظهر.',
          'image': 'https://raw.githubusercontent.com/yuhonas/free-exercise-db/main/exercises/One-Arm_Kettlebell_Swings/0.jpg',
        },
        {
          'name': 'تمرين البيربي',
          'muscles': 'الجسم كامل، القوة الانفجارية',
          'how': 'انزل لوضع الضغط، نفذ عدة ضغط واحدة، ثم اقفز للأعلى بيدين مرفوعتين.',
          'image': 'https://raw.githubusercontent.com/yuhonas/free-exercise-db/main/exercises/Burpee/0.jpg',
        },
      ],
      'نحت البطن والسكس باك': [
        {
          'name': 'تمرين الثبات (بلانك)',
          'muscles': 'البطن العميقة، أسفل الظهر، الجذع',
          'how': 'ارتكز على الساعدين وأصابع القدمين مع جعل الجسم خطاً مستقيماً وشد البطن.',
          'image': 'https://raw.githubusercontent.com/yuhonas/free-exercise-db/main/exercises/Plank/0.jpg',
        },
        {
          'name': 'طحن البطن (كرنش)',
          'muscles': 'البطن العلوية',
          'how': 'ارفع لوحي الكتف فقط عن الأرض بزفير هادئ وتجنب شد الرقبة باليدين.',
          'image': 'https://raw.githubusercontent.com/yuhonas/free-exercise-db/main/exercises/Crunches/0.jpg',
        },
      ],
      'اللياقة العامة': [
        {
          'name': 'تمرين الضغط الأرضي',
          'muscles': 'الصدر، الأكتاف، الترايسبس، الجذع',
          'how': 'اخفض صدرك نحو الأرض بمرفقين بزاوية 45 درجة ثم ادفع للأعلى بثبات.',
          'image': 'https://raw.githubusercontent.com/yuhonas/free-exercise-db/main/exercises/Pushups/0.jpg',
        },
        {
          'name': 'المشي السريع أو الهرولة',
          'muscles': 'الأرجل، القلب، التحمل العام',
          'how': 'حافظ على وتيرة تنفس منتظمة وإيقاع خطوات مستقر لمدة 20 إلى 30 دقيقة.',
          'image': 'https://raw.githubusercontent.com/yuhonas/free-exercise-db/main/exercises/Running_Treadmill/0.jpg',
        },
      ],
    };

    final list = (base[_selectedSpecialty] ?? base['بناء الأجسام']!)
        .map((e) => {...e, 'reps': reps, 'rest': rest})
        .toList();

    for (final rx in _remoteExercises.take(6)) {
      final rawName = (rx['name'] ?? '').toString();
      final imgs = (rx['images'] as List?) ?? const [];
      final imgUrl = imgs.isNotEmpty
          ? 'https://raw.githubusercontent.com/yuhonas/free-exercise-db/main/exercises/${imgs.first}'
          : '';
      if (rawName.isNotEmpty) {
        final primary = ((rx['primaryMuscles'] as List?) ?? const []).join('، ');
        list.add({
          'name': rawName,
          'muscles': primary.isEmpty ? _selectedSpecialty : primary,
          'how': 'تمرين من قاعدة البيانات العالمية ($_selectedSpecialty - الشهر $_selectedMonth). التزم بالأداء البطيء والتنفس المنتظم.',
          'image': imgUrl,
          'reps': reps,
          'rest': rest,
        });
      }
    }
    return list;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('اقتراحات'),
        bottom: TabBar(
          controller: _tabCtrl,
          indicatorColor: AppColors.primary,
          labelColor: AppColors.primary,
          tabs: const [
            Tab(text: 'التغذية الذكية'),
            Tab(text: 'جدولي الخاص'),
            Tab(text: 'موسوعة 12 شهر'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabCtrl,
        children: [
          _buildSmartNutritionTab(),
          _buildCustomMealPlanTab(),
          _buildEncyclopediaTab(),
        ],
      ),
    );
  }

  Widget _buildSmartNutritionTab() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 110),
      children: [
        TextField(
          controller: _searchCtrl,
          decoration: InputDecoration(
            hintText: 'ابحث بحرية عن أي أكلة، نظام غذائي، أو هدف...',
            prefixIcon: const Icon(Icons.search_rounded),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
            filled: true,
          ),
          onSubmitted: (_) => _generateSmartNutritionPlan(),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          children: _goals.map((g) {
            final selected = _selectedGoal == g;
            return ChoiceChip(
              label: Text(g, style: const TextStyle(fontSize: 12)),
              selected: selected,
              onSelected: (_) => setState(() => _selectedGoal = g),
            );
          }).toList(),
        ),
        const SizedBox(height: 10),
        ElevatedButton.icon(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 12),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          ),
          onPressed: _generatingPlan ? null : _generateSmartNutritionPlan,
          icon: _generatingPlan
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                )
              : const Icon(Icons.auto_awesome_rounded),
          label: Text(
            _generatingPlan ? 'جاري توليد خطة متنوعة...' : 'توليد خطة غذائية ذكية جديدة',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
        const SizedBox(height: 14),
        if (_aiNutritionResult.isNotEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: SelectableText(
                _aiNutritionResult,
                style: const TextStyle(fontSize: 13.5, height: 1.6),
              ),
            ),
          )
        else
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text('مقارن البدائل الصحية الذكي', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                  SizedBox(height: 6),
                  Text('• الخبز الأبيض → خبز الشوفان أو الأسمر الكامل (شبع أطول وسكر أكثر استقراراً).', style: TextStyle(fontSize: 12.5)),
                  Text('• المقليات → المشويات أو القلاية الهوائية (توفير 180–250 سعرة).', style: TextStyle(fontSize: 12.5)),
                  Text('• المشروبات الغازية → ماء فوار بالليمون أو شاي مثلج بدون سكر.', style: TextStyle(fontSize: 12.5)),
                  SizedBox(height: 8),
                  Text('🩺 اكتب في شريط البحث أعلاه واضغط توليد للحصول على خطة يومية مختلفة ومتكاملة.', style: TextStyle(fontSize: 12, color: Colors.grey)),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildCustomMealPlanTab() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 110),
      children: [
        ElevatedButton.icon(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 12),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          ),
          onPressed: _showAddCustomMealDialog,
          icon: const Icon(Icons.add_rounded),
          label: const Text('إضافة وجبة إلى جدولي الغذائي الخاص', style: TextStyle(fontWeight: FontWeight.bold)),
        ),
        const SizedBox(height: 12),
        if (_customMeals.isEmpty)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(18),
              child: Text(
                'جدولك الغذائي الخاص فارغ حالياً — اضغط الزر أعلاه لإضافة وجباتك مع صورة لكل طبق.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey),
              ),
            ),
          ),
        ..._customMeals.map((m) {
          final img = (m['imagePath'] ?? '').toString();
          final hasImg = img.isNotEmpty && File(img).existsSync();
          return Card(
            margin: const EdgeInsets.only(bottom: 10),
            child: ListTile(
              leading: hasImg
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: Image.file(File(img), width: 52, height: 52, fit: BoxFit.cover),
                    )
                  : const CircleAvatar(
                      backgroundColor: AppColors.primary,
                      child: Icon(Icons.restaurant_rounded, color: Colors.white),
                    ),
              title: Text(m['name'] ?? '', style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text('${m['category']} • ${m['calories']} سعرة${(m['notes'] ?? '').toString().isNotEmpty ? '\n${m['notes']}' : ''}'),
              trailing: IconButton(
                icon: const Icon(Icons.delete_outline_rounded, color: AppColors.danger),
                onPressed: () {
                  setState(() => _customMeals.removeWhere((x) => x['id'] == m['id']));
                  _saveCustomMeals();
                },
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildEncyclopediaTab() {
    final curated = _curatedExercises();
    final customList = _userMonthExercises[_monthKey] ?? [];

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 110),
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: _specialties.map((s) {
              final active = _selectedSpecialty == s;
              return Padding(
                padding: const EdgeInsets.only(left: 6),
                child: ChoiceChip(
                  label: Text(s, style: const TextStyle(fontSize: 11.5)),
                  selected: active,
                  onSelected: (_) => setState(() => _selectedSpecialty = s),
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: List.generate(12, (idx) {
              final m = idx + 1;
              final active = _selectedMonth == m;
              return Padding(
                padding: const EdgeInsets.only(left: 6),
                child: ChoiceChip(
                  label: Text('شهر $m', style: const TextStyle(fontSize: 11.5)),
                  selected: active,
                  onSelected: (_) => setState(() => _selectedMonth = m),
                ),
              );
            }),
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Text('المستوى: $_levelForMonth', style: const TextStyle(fontWeight: FontWeight.bold)),
            const Spacer(),
            TextButton.icon(
              onPressed: _showAddCustomMonthExerciseDialog,
              icon: const Icon(Icons.add_circle_outline_rounded, size: 18),
              label: const Text('إضافة تمريني لهذا الشهر'),
            ),
          ],
        ),
        if (_loadingDb)
          const Padding(
            padding: EdgeInsets.all(8),
            child: LinearProgressIndicator(),
          ),
        ...customList.map((e) {
          final img = (e['localImage'] ?? '').toString();
          final hasImg = img.isNotEmpty && File(img).existsSync();
          return Card(
            margin: const EdgeInsets.only(bottom: 10),
            child: ListTile(
              leading: hasImg
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: Image.file(File(img), width: 56, height: 56, fit: BoxFit.cover),
                    )
                  : const Icon(Icons.star_rounded, color: AppColors.accent),
              title: Text(e['name'] ?? '', style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text('${e['muscles']}\n${e['how']}'),
            ),
          );
        }),
        ...curated.map((e) => Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if ((e['image'] ?? '').isNotEmpty)
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: Image.network(
                          e['image']!,
                          width: 72,
                          height: 72,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => Container(
                            width: 72,
                            height: 72,
                            color: Colors.grey.withOpacity(0.2),
                            child: const Icon(Icons.fitness_center_rounded),
                          ),
                        ),
                      ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(e['name'] ?? '', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5)),
                          const SizedBox(height: 2),
                          Text('الفائدة: ${e['muscles']}', style: const TextStyle(fontSize: 11.5, color: AppColors.primary)),
                          const SizedBox(height: 2),
                          Text(e['how'] ?? '', style: const TextStyle(fontSize: 11.5, color: Colors.grey)),
                          const SizedBox(height: 4),
                          Text('${e['reps']} • راحة ${e['rest']} ث', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            )),
      ],
    );
  }
}
