import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models.dart';

/// Traffic light quality badge for any meal (Green / Yellow / Red).
class MealQualityBadge extends StatelessWidget {
  final MealLog meal;

  const MealQualityBadge({super.key, required this.meal});

  @override
  Widget build(BuildContext context) {
    final cal = meal.calories <= 0 ? 1 : meal.calories;
    final proteinRatio = (meal.protein * 4) / cal;
    final Color color;
    final String label;
    if (proteinRatio >= 0.28 || (meal.protein >= 22 && meal.fat <= 18)) {
      color = const Color(0xFF10B981);
      label = 'ممتازة';
    } else if (proteinRatio >= 0.16 && meal.calories <= 750) {
      color = const Color(0xFFF59E0B);
      label = 'متوازنة';
    } else {
      color = const Color(0xFFEF4444);
      label = 'دسمة';
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: color.withOpacity(0.16),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withOpacity(0.5)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.bold, color: color),
          ),
        ],
      ),
    );
  }
}

/// Quick gram selection chips with RTL mark to keep numbers correctly ordered.
class QuickGramChips extends StatelessWidget {
  final int? selectedGrams;
  final ValueChanged<int> onSelect;
  final List<int> options;

  const QuickGramChips({
    super.key,
    this.selectedGrams,
    required this.onSelect,
    this.options = const [50, 100, 150, 200, 250],
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: options.map((g) {
        return ChoiceChip(
          label: Text('\u200F$g\u200F غرام'),
          selected: selectedGrams == g,
          onSelected: (_) => onSelect(g),
          visualDensity: VisualDensity.compact,
        );
      }).toList(),
    );
  }
}

/// Hand & spoon portion guide for restaurants & meals without a scale.
void showPortionGuideSheet(BuildContext context) {
  final items = const [
    (
      icon: Icons.rice_bowl_rounded,
      color: AppColors.accent,
      title: '4 ملاعق تمن / رز مطبوخ',
      detail: 'تعادل تقريباً \u200F100\u200F غرام (≈ 130 سعرة)',
    ),
    (
      icon: Icons.pan_tool_rounded,
      color: AppColors.danger,
      title: 'كف اليد لحم / دجاج / سمك',
      detail: 'تعادل تقريباً \u200F130\u200F غرام (≈ 28 غ بروتين)',
    ),
    (
      icon: Icons.sports_mma_rounded,
      color: AppColors.secondary,
      title: 'قبضة اليد (خضار / فاكهة / معكرونة)',
      detail: 'تعادل تقريباً \u200F100\u200F غرام',
    ),
    (
      icon: Icons.egg_rounded,
      color: AppColors.primary,
      title: 'إبهام اليد (زيت زيتون / زبدة / مكسرات)',
      detail: 'تعادل تقريباً \u200F15\u200F غرام (≈ 120 سعرة)',
    ),
  ];

  showModalBottomSheet(
    context: context,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (ctx) => SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'دليل القياس باليد والملعقة (بدون ميزان)',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16.5, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 14),
            ...items.map((it) => Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: it.color.withOpacity(0.15),
                      child: Icon(it.icon, color: it.color),
                    ),
                    title: Text(it.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5)),
                    subtitle: Text(it.detail, style: const TextStyle(fontSize: 12)),
                  ),
                )),
          ],
        ),
      ),
    ),
  );
}

/// Smart meal suggester ("شنو آكل حسب المتبقي؟").
void showSmartMealSuggesterSheet(
  BuildContext context, {
  required int remainingCal,
  required int remainingProtein,
  required void Function(MealLog meal) onAddMeal,
}) {
  final pool = [
    MealLog(
      category: 'غداء',
      name: 'صدر دجاج مشوي \u200F150\u200F غرام + 4 ملاعق تمن',
      calories: 380,
      protein: 44,
      carbs: 34,
      fat: 7,
      time: formatTimeNow(),
    ),
    MealLog(
      category: 'عشاء',
      name: 'علبة تونة بالماء + سلطة خضار + خبز أسمر',
      calories: 290,
      protein: 32,
      carbs: 22,
      fat: 6,
      time: formatTimeNow(),
    ),
    MealLog(
      category: 'فطور',
      name: '3 بيضات مسلوقة + جبن قريش \u200F100\u200F غرام',
      calories: 310,
      protein: 30,
      carbs: 4,
      fat: 18,
      time: formatTimeNow(),
    ),
    MealLog(
      category: 'سناك',
      name: 'زبادي يوناني \u200F200\u200F غرام + ملعقة عسل',
      calories: 195,
      protein: 19,
      carbs: 16,
      fat: 5,
      time: formatTimeNow(),
    ),
    MealLog(
      category: 'عشاء',
      name: 'كباب دجاج مشوي \u200F200\u200F غرام + طماطة مشوية',
      calories: 440,
      protein: 48,
      carbs: 8,
      fat: 22,
      time: formatTimeNow(),
    ),
    MealLog(
      category: 'سناك',
      name: 'مخفوق واي بروتين + موزة متوسطة',
      calories: 230,
      protein: 26,
      carbs: 27,
      fat: 2,
      time: formatTimeNow(),
    ),
  ];

  final targetCal = remainingCal > 0 ? remainingCal : 250;
  final targetP = remainingProtein > 0 ? remainingProtein : 25;

  pool.sort((a, b) {
    final scoreA = (a.calories - targetCal).abs() * 0.4 + (a.protein - targetP).abs() * 3.5;
    final scoreB = (b.calories - targetCal).abs() * 0.4 + (b.protein - targetP).abs() * 3.5;
    return scoreA.compareTo(scoreB);
  });

  final suggestions = pool.take(3).toList();

  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (ctx) => SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'شنو آكل حسب المتبقي؟',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            Text(
              'المتبقي لك اليوم: \u200F$remainingCal\u200F سعرة • \u200F$remainingProtein\u200F غ بروتين',
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w600, fontSize: 13),
            ),
            const SizedBox(height: 14),
            ...suggestions.map((m) => Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: ListTile(
                    title: Text(m.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5)),
                    subtitle: Row(
                      children: [
                        Text('\u200F${m.calories}\u200F سعرة • \u200F${m.protein}\u200Fغ بروتين'),
                        const SizedBox(width: 8),
                        MealQualityBadge(meal: m),
                      ],
                    ),
                    trailing: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        visualDensity: VisualDensity.compact,
                      ),
                      onPressed: () {
                        onAddMeal(MealLog(
                          category: m.category,
                          name: m.name,
                          calories: m.calories,
                          protein: m.protein,
                          carbs: m.carbs,
                          fat: m.fat,
                          time: formatTimeNow(),
                        ));
                        Navigator.pop(ctx);
                      },
                      child: const Text('إضافة'),
                    ),
                  ),
                )),
          ],
        ),
      ),
    ),
  );
}

/// Persistent one-tap favorite meals store (⭐ المفضلة).
class FavoriteMealsService {
  static const String _key = 'favorite_meals_v1';

  static Future<List<MealLog>> load() async {
    final p = await SharedPreferences.getInstance();
    final raw = p.getString(_key);
    if (raw == null || raw.isEmpty) return [];
    try {
      return (jsonDecode(raw) as List)
          .map((e) => MealLog.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    } catch (_) {
      return [];
    }
  }

  static Future<void> toggle(MealLog meal) async {
    final list = await load();
    final existsIdx = list.indexWhere((m) => m.name == meal.name && m.calories == meal.calories);
    if (existsIdx != -1) {
      list.removeAt(existsIdx);
    } else {
      list.insert(0, meal);
    }
    final p = await SharedPreferences.getInstance();
    await p.setString(_key, jsonEncode(list.map((e) => e.toJson()).toList()));
  }
}

void showFavoriteMealsSheet(
  BuildContext context, {
  required void Function(MealLog meal) onAddMeal,
}) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (ctx) => SafeArea(
      top: false,
      child: FutureBuilder<List<MealLog>>(
        future: FavoriteMealsService.load(),
        builder: (context, snap) {
          final favs = snap.data ?? [];
          return Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  '⭐ الوجبات المفضلة (إضافة بنقرة واحدة)',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 16.5, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                if (favs.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(16),
                    child: Text(
                      'لا توجد وجبات مفضلة بعد. اضغط على أيقونة النجمة بجانب أي وجبة لحفظها هنا.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.grey),
                    ),
                  )
                else
                  ...favs.take(6).map((m) => Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        child: ListTile(
                          leading: const Icon(Icons.star_rounded, color: AppColors.accent),
                          title: Text(m.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                          subtitle: Text('\u200F${m.calories}\u200F سعرة • \u200F${m.protein}\u200Fغ بروتين'),
                          trailing: IconButton(
                            icon: const Icon(Icons.add_circle_rounded, color: AppColors.primary),
                            onPressed: () {
                              onAddMeal(MealLog(
                                category: m.category,
                                name: m.name,
                                calories: m.calories,
                                protein: m.protein,
                                carbs: m.carbs,
                                fat: m.fat,
                                time: formatTimeNow(),
                              ));
                              Navigator.pop(ctx);
                            },
                          ),
                        ),
                      )),
              ],
            ),
          );
        },
      ),
    ),
  );
}
