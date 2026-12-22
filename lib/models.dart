import 'package:flutter/material.dart';

class MealLog {
  String id;
  String category;
  String name;
  int calories;
  int protein;
  int carbs;
  int fat;
  String? imagePath;
  String time;
  String dateKey; // yyyy-MM-dd
  String? breakdown;

  MealLog({
    String? id,
    required this.category,
    required this.name,
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fat,
    this.imagePath,
    required this.time,
    String? dateKey,
    this.breakdown,
  })  : id = id ?? DateTime.now().microsecondsSinceEpoch.toString(),
        dateKey = dateKey ?? todayKey();

  Map<String, dynamic> toJson() => {
        'id': id,
        'category': category,
        'name': name,
        'calories': calories,
        'protein': protein,
        'carbs': carbs,
        'fat': fat,
        'imagePath': imagePath,
        'time': time,
        'dateKey': dateKey,
        'breakdown': breakdown,
      };

  factory MealLog.fromJson(Map<String, dynamic> j) => MealLog(
        id: j['id']?.toString(),
        category: j['category'] ?? 'وجبة',
        name: j['name'] ?? '',
        calories: (j['calories'] as num?)?.toInt() ?? 0,
        protein: (j['protein'] as num?)?.toInt() ?? 0,
        carbs: (j['carbs'] as num?)?.toInt() ?? 0,
        fat: (j['fat'] as num?)?.toInt() ?? 0,
        imagePath: j['imagePath'],
        time: j['time'] ?? '',
        dateKey: j['dateKey'] ?? todayKey(),
        breakdown: j['breakdown'],
      );
}

class CustomExercise {
  String id;
  String day;
  String title;
  String type;
  String intensity;
  int minutes;
  int burnedCal;
  String setsReps;
  String notes;
  String mediaPath;
  bool isVideo;
  bool isNetworkMedia;
  bool completed;
  String dateKey; // yyyy-MM-dd
  bool isCustomCourse;

  CustomExercise({
    String? id,
    required this.day,
    required this.title,
    required this.type,
    required this.intensity,
    required this.minutes,
    required this.burnedCal,
    required this.setsReps,
    this.notes = '',
    required this.mediaPath,
    required this.isVideo,
    this.isNetworkMedia = false,
    this.completed = false,
    String? dateKey,
    this.isCustomCourse = false,
  })  : id = id ?? DateTime.now().microsecondsSinceEpoch.toString(),
        dateKey = dateKey ?? todayKey();

  Map<String, dynamic> toJson() => {
        'id': id,
        'day': day,
        'title': title,
        'type': type,
        'intensity': intensity,
        'minutes': minutes,
        'burnedCal': burnedCal,
        'setsReps': setsReps,
        'notes': notes,
        'mediaPath': mediaPath,
        'isVideo': isVideo,
        'isNetworkMedia': isNetworkMedia,
        'completed': completed,
        'dateKey': dateKey,
        'isCustomCourse': isCustomCourse,
      };

  factory CustomExercise.fromJson(Map<String, dynamic> j) => CustomExercise(
        id: j['id']?.toString(),
        day: j['day'] ?? arabicDayName(DateTime.now().weekday),
        title: j['title'] ?? '',
        type: j['type'] ?? 'تمارين القوة',
        intensity: j['intensity'] ?? 'متوسط',
        minutes: (j['minutes'] as num?)?.toInt() ?? 30,
        burnedCal: (j['burnedCal'] as num?)?.toInt() ?? 150,
        setsReps: j['setsReps'] ?? '',
        notes: j['notes'] ?? '',
        mediaPath: j['mediaPath'] ?? '',
        isVideo: j['isVideo'] ?? false,
        isNetworkMedia: j['isNetworkMedia'] ??
            ((j['mediaPath'] ?? '').toString().startsWith('http')),
        completed: j['completed'] ?? false,
        dateKey: j['dateKey'] ?? todayKey(),
        isCustomCourse: j['isCustomCourse'] ?? false,
      );
}

class RecipeItem {
  final String id;
  final String titleAr;
  final String titleEn;
  final String category; // فطور، غداء، عشاء، سناك، عالي البروتين، قليل الكربوهيدرات، بالقلاية الهوائية
  final int calories;
  final int protein;
  final int carbs;
  final int fat;
  final String prepTime;
  final String ingredientsAr;
  final String stepsAr;

  const RecipeItem({
    required this.id,
    required this.titleAr,
    required this.titleEn,
    required this.category,
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fat,
    required this.prepTime,
    required this.ingredientsAr,
    required this.stepsAr,
  });
}

class ChatMessage {
  final String role; // 'user' | 'assistant'
  final String text;
  final String time;

  const ChatMessage({
    required this.role,
    required this.text,
    required this.time,
  });

  Map<String, dynamic> toJson() => {'role': role, 'text': text, 'time': time};

  factory ChatMessage.fromJson(Map<String, dynamic> j) => ChatMessage(
        role: j['role'] ?? 'assistant',
        text: j['text'] ?? '',
        time: j['time'] ?? '',
      );
}

class AppColors {
  static const Color primary = Color(0xFF00C896);
  static const Color primaryBright = Color(0xFF00E676);
  static const Color secondary = Color(0xFF3B82F6);
  static const Color accent = Color(0xFFFFB300);
  static const Color danger = Color(0xFFFF5252);
  static const Color purple = Color(0xFF8B5CF6);
  static const Color pink = Color(0xFFEC4899);

  static const Color darkBg = Color(0xFF0B0E14);
  static const Color darkSurface = Color(0xFF151923);
  static const Color darkCard = Color(0xFF1C2230);

  static const Color lightBg = Color(0xFFF3F6FA);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightCard = Color(0xFFFFFFFF);
}

String todayKey([DateTime? dt]) {
  final d = dt ?? DateTime.now();
  return '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
}

String formatTimeNow([DateTime? dt]) {
  final d = dt ?? DateTime.now();
  final h = d.hour > 12 ? d.hour - 12 : (d.hour == 0 ? 12 : d.hour);
  final m = d.minute.toString().padLeft(2, '0');
  final period = d.hour >= 12 ? 'م' : 'ص';
  return '$h:$m $period';
}

String arabicDayName(int weekday) {
  switch (weekday) {
    case DateTime.saturday:
      return 'السبت';
    case DateTime.sunday:
      return 'الأحد';
    case DateTime.monday:
      return 'الاثنين';
    case DateTime.tuesday:
      return 'الثلاثاء';
    case DateTime.wednesday:
      return 'الأربعاء';
    case DateTime.thursday:
      return 'الخميس';
    case DateTime.friday:
      return 'الجمعة';
    default:
      return 'اليوم';
  }
}

String englishDayShort(int weekday) {
  switch (weekday) {
    case DateTime.saturday:
      return 'Sat';
    case DateTime.sunday:
      return 'Sun';
    case DateTime.monday:
      return 'Mon';
    case DateTime.tuesday:
      return 'Tue';
    case DateTime.wednesday:
      return 'Wed';
    case DateTime.thursday:
      return 'Thu';
    case DateTime.friday:
      return 'Fri';
    default:
      return 'Day';
  }
}

String arabicMonthName(int month) {
  const months = [
    'يناير',
    'فبراير',
    'مارس',
    'أبريل',
    'مايو',
    'يونيو',
    'يوليو',
    'أغسطس',
    'سبتمبر',
    'أكتوبر',
    'نوفمبر',
    'ديسمبر',
  ];
  return months[(month - 1).clamp(0, 11)];
}

String formatArabicDate(DateTime d) =>
    '${arabicDayName(d.weekday)}، ${d.day} ${arabicMonthName(d.month)} ${d.year}';

/// Returns the 7 days of the current week ending today or centered on real device calendar.
/// Ordered from Saturday -> Friday (Arabic week convention) containing today.
List<DateTime> currentWeekDays() {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  // Dart weekday: Mon=1 .. Sat=6, Sun=7. Distance back to Saturday:
  final offsetToSat = (today.weekday % 7 + 1) % 7;
  // Wait: verify Sat(6)->0, Sun(7)->1, Mon(1)->2, Tue(2)->3, Wed(3)->4, Thu(4)->5, Fri(5)->6
  final satOffset = today.weekday == DateTime.saturday
      ? 0
      : today.weekday == DateTime.sunday
          ? 1
          : today.weekday + 1;
  final start = today.subtract(Duration(days: satOffset == offsetToSat ? satOffset : satOffset));
  return List.generate(7, (i) => start.add(Duration(days: i)));
}

const List<String> allWeekDaysAr = [
  'السبت',
  'الأحد',
  'الاثنين',
  'الثلاثاء',
  'الأربعاء',
  'الخميس',
  'الجمعة',
];

Map<String, int> calculateScientificGoals({
  required String gender,
  required int age,
  required double heightCm,
  required double weightKg,
  required double targetWeightKg,
  required String activityLevel,
}) {
  final safeAge = age > 0 ? age : 25;
  final safeH = heightCm > 0 ? heightCm : 170.0;
  final safeW = weightKg > 0 ? weightKg : 75.0;
  final bmr = gender == 'female'
      ? (10 * safeW) + (6.25 * safeH) - (5 * safeAge) - 161
      : (10 * safeW) + (6.25 * safeH) - (5 * safeAge) + 5;

  double factor = 1.375;
  if (activityLevel.contains('خامل')) factor = 1.2;
  if (activityLevel.contains('متوسط')) factor = 1.55;
  if (activityLevel.contains('عالي') || activityLevel.contains('رياضي')) factor = 1.725;

  int tdee = (bmr * factor).round();
  if (targetWeightKg > 0 && targetWeightKg < safeW - 0.5) {
    tdee -= 450;
  } else if (targetWeightKg > safeW + 0.5) {
    tdee += 350;
  }
  if (tdee < 1200) tdee = 1200;

  final protein = ((tdee * 0.30) / 4).round();
  final carbs = ((tdee * 0.40) / 4).round();
  final fat = ((tdee * 0.30) / 9).round();

  return {
    'calories': tdee,
    'protein': protein,
    'carbs': carbs,
    'fat': fat,
  };
}

int estimateBurnedCalories({
  required String type,
  required String intensity,
  required int minutes,
  required double weightKg,
}) {
  final w = weightKg > 30 ? weightKg : 75.0;
  double met = 5.0;
  switch (type) {
    case 'المشي':
      met = 3.5;
      break;
    case 'الجري':
      met = 9.0;
      break;
    case 'تمارين القوة':
      met = 6.0;
      break;
    case 'السباحة':
      met = 8.0;
      break;
    case 'اليوغا':
      met = 3.0;
      break;
    case 'الرقص':
      met = 5.5;
      break;
    default:
      met = 5.0;
  }
  if (intensity == 'خفيف') met *= 0.8;
  if (intensity == 'شديد') met *= 1.3;
  return ((met * w * minutes) / 60).round().clamp(10, 2500);
}

const List<RecipeItem> builtInRecipes = [
  RecipeItem(
    id: 'r1',
    titleAr: 'فطور الشوفان بالبروتين والموز',
    titleEn: 'Protein Oatmeal with Banana',
    category: 'فطور',
    calories: 380,
    protein: 28,
    carbs: 48,
    fat: 8,
    prepTime: '10 د',
    ingredientsAr: '50غ شوفان، سكوب واي بروتين، نصف موزة، 200مل حليب قليل الدسم، رشة قرفة.',
    stepsAr: 'اطبخ الشوفان مع الحليب لمدة 5 دقائق، ارفعه عن النار وأضف البروتين والموز والقرفة.',
  ),
  RecipeItem(
    id: 'r2',
    titleAr: 'عجة بياض البيض مع السبانخ',
    titleEn: 'Egg White Spinach Omelette',
    category: 'فطور',
    calories: 240,
    protein: 26,
    carbs: 6,
    fat: 10,
    prepTime: '8 د',
    ingredientsAr: '4 بياض بيض + بيضة كاملة، كوب سبانخ، طماطم مقطعة، ملعقة صغيرة زيت زيتون.',
    stepsAr: 'اخفق البيض مع البهارات واطبخه على نار هادئة مع السبانخ والطماطم.',
  ),
  RecipeItem(
    id: 'r3',
    titleAr: 'صدر دجاج مشوي مع رز بني وسلطة',
    titleEn: 'Grilled Chicken with Brown Rice',
    category: 'غداء',
    calories: 520,
    protein: 46,
    carbs: 52,
    fat: 12,
    prepTime: '25 د',
    ingredientsAr: '180غ صدر دجاج، كوب رز بني مطبوخ، خيار، طماطم، ليمون، زيت زيتون.',
    stepsAr: 'تبّل الدجاج بالثوم والليمون واشوه حتى ينضج، وقدمه مع الرز والسلطة.',
  ),
  RecipeItem(
    id: 'r4',
    titleAr: 'مسكوف صحي خفيف بالفرن',
    titleEn: 'Healthy Baked Iraqi Fish',
    category: 'غداء',
    calories: 440,
    protein: 39,
    carbs: 14,
    fat: 24,
    prepTime: '35 د',
    ingredientsAr: '220غ سمك نهري، ليمون، كمون، ملح خفيف، بصل وطماطم مشوية.',
    stepsAr: 'تبّل السمك واشوه بالفرن على حرارة 200° مع الخضار المشوية.',
  ),
  RecipeItem(
    id: 'r5',
    titleAr: 'سلطة التونة اليونانية',
    titleEn: 'Greek Tuna Salad',
    category: 'عشاء',
    calories: 310,
    protein: 34,
    carbs: 12,
    fat: 13,
    prepTime: '7 د',
    ingredientsAr: 'علبة تونة بالماء، خس، خيار، زيتون، جبن فيتا لايت، عصير ليمون.',
    stepsAr: 'صفِّ التونة وامزجها مع الخضار والليمون وقدمها باردة.',
  ),
  RecipeItem(
    id: 'r6',
    titleAr: 'لبن يوناني مع التوت والجوز',
    titleEn: 'Greek Yogurt Berries Snack',
    category: 'سناك',
    calories: 210,
    protein: 18,
    carbs: 16,
    fat: 8,
    prepTime: '3 د',
    ingredientsAr: '170غ لبن يوناني، نصف كوب توت، 4 حبات جوز، ملعقة عسل صغيرة.',
    stepsAr: 'ضع المكونات في وعاء واستمتع بوجبة خفيفة مشبعة.',
  ),
  RecipeItem(
    id: 'r7',
    titleAr: 'كفتة لحم عجل عالية البروتين',
    titleEn: 'High-Protein Lean Beef Kofta',
    category: 'عالي البروتين',
    calories: 390,
    protein: 42,
    carbs: 5,
    fat: 22,
    prepTime: '20 د',
    ingredientsAr: '200غ لحم عجل مفروم قليل الدهن، بقدونس، بصل مفروم، فلفل أسود، كمون.',
    stepsAr: 'شكّل الكفتة واشوها في الفرن أو القلاية الهوائية لمدة 15 دقيقة.',
  ),
  RecipeItem(
    id: 'r8',
    titleAr: 'زهرة مشوية بالكركم (كيتو/لو كارب)',
    titleEn: 'Low-Carb Roasted Cauliflower',
    category: 'قليل الكربوهيدرات',
    calories: 190,
    protein: 7,
    carbs: 11,
    fat: 14,
    prepTime: '20 د',
    ingredientsAr: 'كوبان زهرة، ملعقة زيت زيتون، كركم، بابريكا، ثوم بودرة.',
    stepsAr: 'قلّب الزهرة مع الزيت والبهارات واشوها حتى تتحمر.',
  ),
  RecipeItem(
    id: 'r9',
    titleAr: 'أصابع دجاج مقرمشة بالقلاية الهوائية',
    titleEn: 'Air Fryer Crispy Chicken Strips',
    category: 'بالقلاية الهوائية',
    calories: 340,
    protein: 40,
    carbs: 18,
    fat: 10,
    prepTime: '15 د',
    ingredientsAr: '180غ شرائح صدر دجاج، بقسماط قمح كامل، بابريكا، رشة بخاخ زيت.',
    stepsAr: 'غطِّ الدجاج بالبقسماط وضعه في القلاية الهوائية على 190° لمدة 12 دقيقة.',
  ),
  RecipeItem(
    id: 'r10',
    titleAr: 'بطاطا حلوة ودجز بالقلاية الهوائية',
    titleEn: 'Air Fryer Sweet Potato Wedges',
    category: 'بالقلاية الهوائية',
    calories: 220,
    protein: 4,
    carbs: 42,
    fat: 4,
    prepTime: '18 د',
    ingredientsAr: '200غ بطاطا حلوة، رشة زيت زيتون، روزماري، ملح خفيف.',
    stepsAr: 'قطّع البطاطا أصابع واشوها في القلاية الهوائية على 200° لمدة 15 دقيقة.',
  ),
];

const List<Map<String, String>> fitCourseDays = [
  {
    'day': 'السبت',
    'title': 'صدر وترايسبس',
    'exercises': 'بنش برس 4×10 • تفتيح مائل 3×12 • ضغط دمبل 3×10 • ترايسبس حبل 3×15',
    'duration': '45 دقيقة',
  },
  {
    'day': 'الأحد',
    'title': 'ظهر وبايسبس',
    'exercises': 'سحب عالي 4×10 • تجديف بار 4×10 • تجديف دمبل 3×12 • بايسبس بار 3×12',
    'duration': '45 دقيقة',
  },
  {
    'day': 'الاثنين',
    'title': 'كارديو ومعدة (HIIT)',
    'exercises': 'جري متقطع 20 د • بلانك 3×60 ثانية • رفع أرجل 3×15 • كرنش 3×20',
    'duration': '35 دقيقة',
  },
  {
    'day': 'الثلاثاء',
    'title': 'أرجل وبطات',
    'exercises': 'سكوات 4×10 • لانجز 3×12 • ليق برس 4×12 • سمانة واقف 4×15',
    'duration': '50 دقيقة',
  },
  {
    'day': 'الأربعاء',
    'title': 'أكتاف وبطن',
    'exercises': 'ضغط أكتاف 4×10 • رفرفة جانبي 4×15 • رفرفة خلفي 3×15 • بلانك جانبي 3×45ث',
    'duration': '40 دقيقة',
  },
  {
    'day': 'الخميس',
    'title': 'جسم كامل ولياقة وظيفية',
    'exercises': 'ضغط 3×15 • عقلة 3×8 • قفز حبل 5×2 د • بيربي 3×12',
    'duration': '40 دقيقة',
  },
  {
    'day': 'الجمعة',
    'title': 'راحة واستشفاء نشط',
    'exercises': 'مشي هادئ 25 دقيقة + إطالة خفيفة للجسم كامل ويوغا للاسترخاء',
    'duration': '25 دقيقة',
  },
];
