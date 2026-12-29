import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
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

  // Tab 1: Exercise Encyclopedia
  int _selectedMonth = 1; // 1..12
  String _selectedSpecialty = 'بناء الأجسام';
  bool _loadingDb = false;
  List<Map<String, dynamic>> _remoteExercises = [];

  // Tab 2: Smart Nutrition by Country & Goal
  String _selectedGoal = 'تنشيف ونزول وزن';
  String _selectedCountry = 'العراق';

  static const List<String> _specialties = [
    'بناء الأجسام',
    'الفتنس',
    'الهت HIIT',
    'الكروس فيت',
    'نحت البطن والسكس باك',
    'اللياقة العامة',
  ];

  static const List<String> _countries = [
    'العراق',
    'السعودية',
    'الإمارات',
    'مصر',
    'الأردن',
    'الكويت',
    'الصين',
    'المغرب',
    'تركيا',
  ];

  static const List<String> _goals = [
    'تنشيف ونزول وزن',
    'تضخيم وبناء عضل',
    'ثبات ومحافظة',
  ];

  String get _levelForMonth {
    if (_selectedMonth <= 3) return 'مبتدئ';
    if (_selectedMonth <= 7) return 'متوسط';
    return 'محترف';
  }

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 2, vsync: this);
    _fetchFreeExerciseDb();
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    super.dispose();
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
      // Fallback curated list shown automatically below.
    } finally {
      if (mounted) setState(() => _loadingDb = false);
    }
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

    // Append matching items from Free Exercise DB when loaded online.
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
          'how': 'تمرين من قاعدة البيانات العالمية (${_selectedSpecialty} - الشهر $_selectedMonth). التزم بالأداء البطيء والتنفس المنتظم.',
          'image': imgUrl,
          'reps': reps,
          'rest': rest,
        });
      }
    }

    return list;
  }

  List<MealLog> _mealsForCountryAndGoal() {
    final w = widget.currentWeight.clamp(45.0, 160.0);
    final mult = _selectedGoal.contains('تضخيم')
        ? 1.25
        : (_selectedGoal.contains('تنشيف') ? 0.88 : 1.0);
    int scaleCal(int c) => (c * mult * (w / 80.0)).round().clamp(140, 950);
    int scaleMacro(int m) => (m * mult * (w / 80.0)).round().clamp(1, 140);

    final byCountry = <String, List<Map<String, dynamic>>>{
      'العراق': [
        {'cat': 'فطور', 'name': 'بيض مسلوق + صمون أسمر + خيار وطماطة', 'cal': 370, 'p': 24, 'c': 38, 'f': 13},
        {'cat': 'غداء', 'name': 'صدر دجاج مشوي 150 غم + 4 ملاعق تمن + زلاطة', 'cal': 430, 'p': 46, 'c': 36, 'f': 8},
        {'cat': 'عشاء', 'name': 'سمك مسكوف مشوي خفيف + خضار مشوية', 'cal': 390, 'p': 38, 'c': 10, 'f': 20},
        {'cat': 'سناك', 'name': 'لبن / روبة قليلة الدسم + 3 حبات تمر', 'cal': 190, 'p': 11, 'c': 28, 'f': 4},
      ],
      'السعودية': [
        {'cat': 'فطور', 'name': 'فول مطبوخ + بيضتين + خبز بر', 'cal': 390, 'p': 22, 'c': 44, 'f': 12},
        {'cat': 'غداء', 'name': 'كبسة صدر دجاج صحية بقليل زيت + سلطة', 'cal': 470, 'p': 42, 'c': 48, 'f': 10},
        {'cat': 'عشاء', 'name': 'شيش طاووق مشوي + تبولة', 'cal': 360, 'p': 38, 'c': 16, 'f': 14},
      ],
      'الإمارات': [
        {'cat': 'فطور', 'name': 'شوفان بالحليب + بذور الشيا + موز', 'cal': 360, 'p': 16, 'c': 52, 'f': 9},
        {'cat': 'غداء', 'name': 'مجبوس دجاج خفيف + سلطة جرجير', 'cal': 450, 'p': 40, 'c': 46, 'f': 10},
        {'cat': 'عشاء', 'name': 'سمك هامور مشوي + خضار سوتيه', 'cal': 380, 'p': 39, 'c': 12, 'f': 17},
      ],
      'مصر': [
        {'cat': 'فطور', 'name': 'فول بالليمون والكمون + بيضتين + رغيف بلدي', 'cal': 400, 'p': 23, 'c': 46, 'f': 12},
        {'cat': 'غداء', 'name': 'صدور فراخ مشوية + أرز مصري + سلطة بلدي', 'cal': 440, 'p': 44, 'c': 40, 'f': 9},
        {'cat': 'عشاء', 'name': 'جبنة قريش بزيت زيتون خفيف + طماطم وخيار', 'cal': 270, 'p': 26, 'c': 10, 'f': 13},
      ],
      'الأردن': [
        {'cat': 'فطور', 'name': 'لبنة قليلة الدسم + زعتر + بيض مسلوق + خبز أسمر', 'cal': 360, 'p': 21, 'c': 36, 'f': 14},
        {'cat': 'غداء', 'name': 'دجاج مشوي بالفرن + فريكة مطبوخة + سلطة', 'cal': 440, 'p': 43, 'c': 39, 'f': 10},
        {'cat': 'عشاء', 'name': 'تونة بالماء + حمص خفيف + خضار طازجة', 'cal': 320, 'p': 32, 'c': 20, 'f': 11},
      ],
      'الصين': [
        {'cat': 'فطور', 'name': 'عصيدة أرز (كونجي) مع بيض مسلوق وبصل أخضر', 'cal': 330, 'p': 18, 'c': 44, 'f': 8},
        {'cat': 'غداء', 'name': 'صدر دجاج مطهو بالبخار + أرز أبيض + بروكلي', 'cal': 420, 'p': 44, 'c': 42, 'f': 7},
        {'cat': 'عشاء', 'name': 'توفو مشوي مع خضار مقلية بزيت السمسم الخفيف', 'cal': 340, 'p': 26, 'c': 22, 'f': 15},
      ],
    };

    final selectedList = byCountry[_selectedCountry] ?? byCountry['العراق']!;
    return selectedList.map((m) {
      return MealLog(
        category: m['cat'] as String,
        name: m['name'] as String,
        calories: scaleCal(m['cal'] as int),
        protein: scaleMacro(m['p'] as int),
        carbs: scaleMacro(m['c'] as int),
        fat: scaleMacro(m['f'] as int),
        time: formatTimeNow(),
        breakdown: 'مقترح مخصص لدولة $_selectedCountry • هدف: $_selectedGoal',
      );
    }).toList();
  }

  void _showExerciseDetail(Map<String, String> ex) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if ((ex['image'] ?? '').isNotEmpty)
                ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Image.network(
                    ex['image']!,
                    height: 180,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      height: 120,
                      color: Colors.grey.withOpacity(0.15),
                      child: const Icon(Icons.fitness_center_rounded, size: 48, color: AppColors.primary),
                    ),
                  ),
                ),
              const SizedBox(height: 12),
              Text(ex['name'] ?? '', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 6),
              Text(
                'العضلات المستهدفة: ${ex['muscles']}',
                style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w600, fontSize: 13),
              ),
              const SizedBox(height: 8),
              Text(ex['how'] ?? '', style: const TextStyle(fontSize: 13.5, height: 1.5)),
              const SizedBox(height: 8),
              Text(
                'البرنامج المقترح (الشهر $_selectedMonth • $_levelForMonth): ${ex['reps']} • راحة ${ex['rest']} ثانية',
                style: const TextStyle(fontSize: 12, color: Colors.grey),
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                icon: const Icon(Icons.add_rounded),
                label: const Text('أضف إلى كورسي التدريبي'),
                onPressed: () {
                  widget.onAddExerciseToCourse?.call(
                    ex['name'] ?? 'تمرين',
                    ex['reps'] ?? '4 × 12',
                    int.tryParse(ex['rest'] ?? '60') ?? 60,
                  );
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('تمت إضافة "${ex['name']}" إلى كورسك التدريبي')),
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
    final exercises = _curatedExercises();
    final meals = _mealsForCountryAndGoal();

    return Scaffold(
      appBar: AppBar(
        title: const Text('اقتراحات ذكية'),
        bottom: TabBar(
          controller: _tabCtrl,
          indicatorColor: AppColors.primary,
          labelColor: AppColors.primary,
          tabs: const [
            Tab(icon: Icon(Icons.fitness_center_rounded), text: 'موسوعة التمارين'),
            Tab(icon: Icon(Icons.public_rounded), text: 'تغذية حسب البلد'),
          ],
        ),
      ),
      body: SafeArea(
        top: false,
        child: TabBarView(
          controller: _tabCtrl,
          children: [
            // TAB 1: Exercise Encyclopedia (Months 1..12)
            ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 120),
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'المسار التدريبي: الشهر \u200F$_selectedMonth\u200F ($_levelForMonth)',
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                            if (_loadingDb)
                              const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        SizedBox(
                          height: 36,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            itemCount: 12,
                            separatorBuilder: (_, __) => const SizedBox(width: 6),
                            itemBuilder: (_, i) {
                              final m = i + 1;
                              return ChoiceChip(
                                label: Text('ش$m'),
                                selected: _selectedMonth == m,
                                onSelected: (_) => setState(() => _selectedMonth = m),
                                visualDensity: VisualDensity.compact,
                              );
                            },
                          ),
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: _specialties.map((sp) {
                            return ChoiceChip(
                              label: Text(sp),
                              selected: _selectedSpecialty == sp,
                              onSelected: (_) => setState(() => _selectedSpecialty = sp),
                              visualDensity: VisualDensity.compact,
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                ...exercises.map((ex) => Card(
                      margin: const EdgeInsets.only(bottom: 10),
                      child: ListTile(
                        leading: ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: (ex['image'] ?? '').isNotEmpty
                              ? Image.network(
                                  ex['image']!,
                                  width: 56,
                                  height: 56,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, __, ___) => const Icon(
                                    Icons.fitness_center_rounded,
                                    color: AppColors.primary,
                                  ),
                                )
                              : const Icon(Icons.fitness_center_rounded, color: AppColors.primary),
                        ),
                        title: Text(ex['name'] ?? '', style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text('${ex['muscles']} • ${ex['reps']}'),
                        trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 15),
                        onTap: () => _showExerciseDetail(ex),
                      ),
                    )),
              ],
            ),

            // TAB 2: Smart Nutrition by Country & Goal
            ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 120),
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Text('اختر البلد والهدف لتوليد خطة وجبات محلية دقيقة:',
                            style: TextStyle(fontWeight: FontWeight.bold)),
                        const SizedBox(height: 10),
                        DropdownButtonFormField<String>(
                          value: _selectedCountry,
                          decoration: const InputDecoration(
                            labelText: 'البلد / الدولة',
                            border: OutlineInputBorder(),
                            isDense: true,
                          ),
                          items: _countries
                              .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                              .toList(),
                          onChanged: (v) => setState(() => _selectedCountry = v ?? 'العراق'),
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: _goals.map((g) {
                            return ChoiceChip(
                              label: Text(g),
                              selected: _selectedGoal == g,
                              onSelected: (_) => setState(() => _selectedGoal = g),
                              visualDensity: VisualDensity.compact,
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                ...meals.map((m) => Card(
                      margin: const EdgeInsets.only(bottom: 10),
                      child: ListTile(
                        title: Text(m.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5)),
                        subtitle: Text(
                          '${m.category} • \u200F${m.calories}\u200F سعرة (بروتين \u200F${m.protein}\u200Fغ • كارب \u200F${m.carbs}\u200Fغ • دهون \u200F${m.fat}\u200Fغ)',
                          style: const TextStyle(fontSize: 12),
                        ),
                        trailing: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: Colors.white,
                            visualDensity: VisualDensity.compact,
                          ),
                          onPressed: () {
                            widget.onAddMeal(m);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('تمت إضافة "${m.name}" إلى يومك')),
                            );
                          },
                          child: const Text('إضافة'),
                        ),
                      ),
                    )),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
