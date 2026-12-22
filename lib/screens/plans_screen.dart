import 'package:flutter/material.dart';
import '../models.dart';
import 'workout_screens.dart';

class PlansScreen extends StatefulWidget {
  final bool isArabic;
  final int targetCal;
  final int eatenCal;
  final int targetProtein;
  final int eatenProtein;
  final int targetCarbs;
  final int eatenCarbs;
  final int targetFat;
  final int eatenFat;
  final double currentWeight;
  final List<CustomExercise> exercises;
  final List<String> savedRecipeIds;
  final Function(String recipeId) onToggleSavedRecipe;
  final Function(MealLog) onAddMealFromRecipe;
  final Function(CustomExercise) onAddExercise;
  final Function(CustomExercise) onToggleExerciseDone;
  final Function(String id) onDeleteExercise;

  const PlansScreen({
    super.key,
    required this.isArabic,
    required this.targetCal,
    required this.eatenCal,
    required this.targetProtein,
    required this.eatenProtein,
    required this.targetCarbs,
    required this.eatenCarbs,
    required this.targetFat,
    required this.eatenFat,
    required this.currentWeight,
    required this.exercises,
    required this.savedRecipeIds,
    required this.onToggleSavedRecipe,
    required this.onAddMealFromRecipe,
    required this.onAddExercise,
    required this.onToggleExerciseDone,
    required this.onDeleteExercise,
  });

  @override
  State<PlansScreen> createState() => _PlansScreenState();
}

class _PlansScreenState extends State<PlansScreen> with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;
  String _selectedCat = 'الكل';
  String _searchQuery = '';
  bool _onlySaved = false;
  int _fitnessSubTab = 0; // 0: خطة الأسبوع, 1: كورس فيت, 2: اكتب كورسك الخاص

  final List<String> _cats = const [
    'الكل',
    'فطور',
    'غداء',
    'عشاء',
    'سناك',
    'عالي البروتين',
    'قليل الكربوهيدرات',
    'بالقلاية الهوائية',
  ];

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('خططي الشاملة'),
        bottom: TabBar(
          controller: _tabCtrl,
          indicatorColor: AppColors.primary,
          tabs: const [
            Tab(icon: Icon(Icons.restaurant_menu_rounded), text: 'التغذية'),
            Tab(icon: Icon(Icons.fitness_center_rounded), text: 'اللياقة'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabCtrl,
        children: [
          _buildNutritionTab(),
          _buildFitnessTab(),
        ],
      ),
    );
  }

  Widget _buildNutritionTab() {
    final remaining = (widget.targetCal - widget.eatenCal).clamp(-9999, 9999);
    final filtered = builtInRecipes.where((r) {
      if (_onlySaved && !widget.savedRecipeIds.contains(r.id)) return false;
      if (_selectedCat != 'الكل' && r.category != _selectedCat) return false;
      if (_searchQuery.trim().isNotEmpty &&
          !r.titleAr.contains(_searchQuery.trim()) &&
          !r.ingredientsAr.contains(_searchQuery.trim())) {
        return false;
      }
      return true;
    }).toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 90),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('السعرات المتبقية لليوم', style: TextStyle(fontWeight: FontWeight.bold)),
                    Text(
                      '$remaining سعرة',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: remaining >= 0 ? AppColors.primary : AppColors.danger,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _miniMacro('بروتين', widget.eatenProtein, widget.targetProtein, AppColors.primary),
                    _miniMacro('كارب', widget.eatenCarbs, widget.targetCarbs, AppColors.secondary),
                    _miniMacro('دهون', widget.eatenFat, widget.targetFat, AppColors.pink),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: TextField(
                onChanged: (v) => setState(() => _searchQuery = v),
                decoration: InputDecoration(
                  hintText: 'ابحث في الوصفات الصحية...',
                  prefixIcon: const Icon(Icons.search_rounded),
                  isDense: true,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                ),
              ),
            ),
            const SizedBox(width: 8),
            FilterChip(
              label: const Text('المحفوظة'),
              selected: _onlySaved,
              onSelected: (v) => setState(() => _onlySaved = v),
            ),
          ],
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 38,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: _cats.length,
            separatorBuilder: (_, __) => const SizedBox(width: 6),
            itemBuilder: (_, i) {
              final c = _cats[i];
              return ChoiceChip(
                label: Text(c, style: const TextStyle(fontSize: 12)),
                selected: _selectedCat == c,
                onSelected: (_) => setState(() => _selectedCat = c),
              );
            },
          ),
        ),
        const SizedBox(height: 12),
        if (filtered.isEmpty)
          const Padding(
            padding: EdgeInsets.all(24),
            child: Center(child: Text('لا توجد وصفات مطابقة لبحثك حالياً')),
          ),
        ...filtered.map((r) {
          final isSaved = widget.savedRecipeIds.contains(r.id);
          return Card(
            margin: const EdgeInsets.only(bottom: 10),
            child: ExpansionTile(
              title: Text(r.titleAr, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
              subtitle: Text(
                '${r.category} • ${r.calories} سعرة • ${r.prepTime}  |  P:${r.protein}g C:${r.carbs}g F:${r.fat}g',
                style: const TextStyle(fontSize: 11.5),
              ),
              trailing: IconButton(
                icon: Icon(isSaved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
                    color: isSaved ? AppColors.accent : null),
                onPressed: () => widget.onToggleSavedRecipe(r.id),
              ),
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text('المكونات: ${r.ingredientsAr}', style: const TextStyle(fontSize: 12.5)),
                      const SizedBox(height: 6),
                      Text('التحضير: ${r.stepsAr}', style: const TextStyle(fontSize: 12.5)),
                      const SizedBox(height: 10),
                      ElevatedButton.icon(
                        onPressed: () {
                          widget.onAddMealFromRecipe(
                            MealLog(
                              category: r.category == 'فطور' || r.category == 'غداء' || r.category == 'عشاء' || r.category == 'سناك'
                                  ? r.category
                                  : 'غداء',
                              name: r.titleAr,
                              calories: r.calories,
                              protein: r.protein,
                              carbs: r.carbs,
                              fat: r.fat,
                              time: formatTimeNow(),
                            ),
                          );
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('تمت إضافة الوصفة لوجبات اليوم ✓')),
                          );
                        },
                        icon: const Icon(Icons.add_rounded),
                        label: const Text('إضافة إلى عداد اليوم'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }

  Widget _buildFitnessTab() {
    final weekDates = currentWeekDays();
    final todayStr = arabicDayName(DateTime.now().weekday);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 90),
      children: [
        Wrap(
          spacing: 8,
          children: [
            ChoiceChip(
              label: const Text('خطة الأسبوع'),
              selected: _fitnessSubTab == 0,
              onSelected: (_) => setState(() => _fitnessSubTab = 0),
            ),
            ChoiceChip(
              label: const Text('كورس فيت (Fit)'),
              selected: _fitnessSubTab == 1,
              onSelected: (_) => setState(() => _fitnessSubTab = 1),
            ),
            ChoiceChip(
              label: const Text('اكتب كورسك الخاص'),
              selected: _fitnessSubTab == 2,
              onSelected: (_) => setState(() => _fitnessSubTab = 2),
            ),
          ],
        ),
        const SizedBox(height: 12),

        if (_fitnessSubTab == 0) ...[
          ...weekDates.map((d) {
            final dayName = arabicDayName(d.weekday);
            final isToday = dayName == todayStr;
            final dayExercises = widget.exercises.where((e) => e.day == dayName).toList();
            return Card(
              margin: const EdgeInsets.only(bottom: 10),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
                side: BorderSide(
                  color: isToday ? AppColors.primary : Colors.transparent,
                  width: 1.5,
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '$dayName ${d.day}/${d.month}${isToday ? '  (اليوم)' : ''}',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: isToday ? AppColors.primary : null,
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.add_circle_outline_rounded, color: AppColors.primary),
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => AddWorkoutSheet(
                                  currentWeight: widget.currentWeight,
                                  defaultDay: dayName,
                                  onSave: widget.onAddExercise,
                                ),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                    if (dayExercises.isEmpty)
                      const Text(
                        'يوم راحة أو لم تُضف تمارين بعد — اضغط + لإضافة تمرين',
                        style: TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                    ...dayExercises.map((ex) => ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: Checkbox(
                            value: ex.completed,
                            activeColor: AppColors.primary,
                            onChanged: (_) => widget.onToggleExerciseDone(ex),
                          ),
                          title: Text(
                            ex.title,
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              decoration: ex.completed ? TextDecoration.lineThrough : null,
                            ),
                          ),
                          subtitle: Text('${ex.type} • ${ex.minutes} د • ${ex.burnedCal} سعرة'),
                          trailing: IconButton(
                            icon: const Icon(Icons.delete_outline_rounded, size: 20),
                            onPressed: () => widget.onDeleteExercise(ex.id),
                          ),
                        )),
                  ],
                ),
              ),
            );
          }),
        ] else if (_fitnessSubTab == 1) ...[
          ...fitCourseDays.map((fc) => Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: AppColors.primary.withOpacity(0.18),
                    child: Text(
                      fc['day']!.substring(0, 2),
                      style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.primary),
                    ),
                  ),
                  title: Text('${fc['day']}: ${fc['title']}', style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text('${fc['exercises']}\n⏱ ${fc['duration']}'),
                  isThreeLine: true,
                  trailing: IconButton(
                    icon: const Icon(Icons.add_task_rounded, color: AppColors.primary),
                    onPressed: () {
                      widget.onAddExercise(
                        CustomExercise(
                          day: fc['day']!,
                          title: 'كورس فيت - ${fc['title']}',
                          type: 'تمارين القوة',
                          intensity: 'متوسط',
                          minutes: 40,
                          burnedCal: estimateBurnedCalories(
                            type: 'تمارين القوة',
                            intensity: 'متوسط',
                            minutes: 40,
                            weightKg: widget.currentWeight,
                          ),
                          setsReps: fc['exercises']!,
                          mediaPath: '',
                          isVideo: false,
                        ),
                      );
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('تمت إضافة تمرين ${fc['day']} لخطتك ✓')),
                      );
                    },
                  ),
                ),
              )),
        ] else ...[
          ElevatedButton.icon(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => AddWorkoutSheet(
                    currentWeight: widget.currentWeight,
                    defaultDay: todayStr,
                    onSave: (ex) {
                      ex.isCustomCourse = true;
                      widget.onAddExercise(ex);
                    },
                  ),
                ),
              );
            },
            icon: const Icon(Icons.add_rounded),
            label: const Text('إضافة تمرين بكورسك الخاص (مع صورة / GIF / فيديو)'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              minimumSize: const Size.fromHeight(48),
            ),
          ),
          const SizedBox(height: 12),
          ...widget.exercises.map((ex) => Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Checkbox(
                            value: ex.completed,
                            onChanged: (_) => widget.onToggleExerciseDone(ex),
                          ),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(ex.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                                Text('${ex.day} • ${ex.setsReps.isNotEmpty ? ex.setsReps : ex.type} • ${ex.minutes} د'),
                              ],
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete_outline_rounded),
                            onPressed: () => widget.onDeleteExercise(ex.id),
                          ),
                        ],
                      ),
                      if (ex.notes.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Text('ملاحظات: ${ex.notes}', style: const TextStyle(fontSize: 12, color: Colors.grey)),
                        ),
                      if (ex.mediaPath.isNotEmpty) ExerciseMediaPreview(exercise: ex),
                    ],
                  ),
                ),
              )),
        ],
      ],
    );
  }

  Widget _miniMacro(String label, int val, int target, Color c) {
    return Column(
      children: [
        Text(label, style: const TextStyle(fontSize: 11, color: Colors.grey)),
        Text('$val / $target g', style: TextStyle(fontWeight: FontWeight.bold, color: c, fontSize: 13)),
      ],
    );
  }
}
