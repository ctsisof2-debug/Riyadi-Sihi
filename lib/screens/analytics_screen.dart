import 'package:flutter/material.dart';
import '../models.dart';
import '../widgets/brand_widgets.dart';

class AnalyticsScreen extends StatelessWidget {
  final double currentWeight;
  final double targetWeight;
  final double heightCm;
  final List<Map<String, dynamic>> weightHistory;
  final List<MealLog> meals;
  final List<CustomExercise> exercises;
  final Function(double newWeight) onLogWeight;

  const AnalyticsScreen({
    super.key,
    required this.currentWeight,
    required this.targetWeight,
    required this.heightCm,
    required this.weightHistory,
    required this.meals,
    required this.exercises,
    required this.onLogWeight,
  });

  @override
  Widget build(BuildContext context) {
    final textColor = Theme.of(context).textTheme.bodyMedium?.color ?? Colors.white;
    final weights = weightHistory
        .map((e) => (e['weight'] as num?)?.toDouble() ?? currentWeight)
        .toList();
    final avgW = weights.isEmpty
        ? currentWeight
        : weights.reduce((a, b) => a + b) / weights.length;
    final deltaW = weights.length >= 2 ? weights.last - weights.first : 0.0;
    final hM = heightCm > 0 ? heightCm / 100.0 : 1.7;
    final bmi = currentWeight / (hM * hM);

    // Weekly comparison (real 7 days)
    final weekDays = currentWeekDays();
    final labels = weekDays.map((d) => arabicDayName(d.weekday).substring(0, 3)).toList();
    final consumed = weekDays.map((d) {
      final k = todayKey(d);
      return meals
          .where((m) => m.dateKey == k)
          .fold<int>(0, (sum, m) => sum + m.calories);
    }).toList();
    final burned = weekDays.map((d) {
      final k = todayKey(d);
      final dayName = arabicDayName(d.weekday);
      return exercises
          .where((e) => (e.dateKey == k || e.day == dayName) && e.completed)
          .fold<int>(0, (sum, e) => sum + e.burnedCal);
    }).toList();

    final totalMins = exercises.where((e) => e.completed).fold<int>(0, (s, e) => s + e.minutes);
    final totalBurned = exercises.where((e) => e.completed).fold<int>(0, (s, e) => s + e.burnedCal);
    final completedCount = exercises.where((e) => e.completed).length;

    return Scaffold(
      appBar: AppBar(title: const Text('السجلات والتحليلات الأسبوعية')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 90),
        children: [
          // Weight Log Card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('سجل الوزن', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      TextButton.icon(
                        onPressed: () => _showAddWeightDialog(context),
                        icon: const Icon(Icons.add_rounded, size: 18),
                        label: const Text('تسجيل وزن'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _statBox('المتوسط', '${avgW.toStringAsFixed(1)} كغ', AppColors.secondary),
                      _statBox('التغيير', '${deltaW >= 0 ? '+' : ''}${deltaW.toStringAsFixed(1)} كغ',
                          deltaW <= 0 ? AppColors.primary : AppColors.accent),
                      _statBox('BMI', bmi.toStringAsFixed(1), AppColors.purple),
                    ],
                  ),
                  const SizedBox(height: 14),
                  WeightTrendChart(
                    weights: weights.isEmpty ? [currentWeight] : weights,
                    targetWeight: targetWeight,
                    lineColor: AppColors.primary,
                    textColor: textColor,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'الخط المتقطع الذهبي يمثل الوزن الهدف (${targetWeight.toStringAsFixed(1)} كغ)',
                    style: const TextStyle(fontSize: 11, color: Colors.grey),
                    textAlign: TextAlign.center,
                  ),
                  if (weightHistory.isNotEmpty) ...[
                    const Divider(height: 20),
                    ...weightHistory.reversed.take(5).map((e) => Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(e['date'].toString(), style: const TextStyle(fontSize: 12.5)),
                            Text('${(e['weight'] as num).toStringAsFixed(1)} كغ',
                                style: const TextStyle(fontWeight: FontWeight.bold)),
                          ],
                        )),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),

          // Activity Log Card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('سجل النشاط البدني', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _statBox('التمارين المنجزة', '$completedCount', AppColors.primary),
                      _statBox('مجموع الدقائق', '$totalMins د', AppColors.secondary),
                      _statBox('السعرات المحروقة', '$totalBurned', AppColors.accent),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),

          // Weekly Analytics Comparison Card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'التحليلات الأسبوعية (المستهلك مقابل المحروق)',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _legend(AppColors.secondary, 'سعرات الوجبات'),
                      const SizedBox(width: 16),
                      _legend(AppColors.primary, 'سعرات التمارين'),
                    ],
                  ),
                  const SizedBox(height: 12),
                  WeeklyComparisonChart(
                    labels: labels,
                    consumed: consumed,
                    burned: burned,
                    textColor: textColor,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _statBox(String label, String value, Color c) {
    return Column(
      children: [
        Text(value, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17, color: c)),
        const SizedBox(height: 2),
        Text(label, style: const TextStyle(fontSize: 11, color: Colors.grey)),
      ],
    );
  }

  Widget _legend(Color c, String text) {
    return Row(
      children: [
        Container(width: 10, height: 10, decoration: BoxDecoration(color: c, borderRadius: BorderRadius.circular(3))),
        const SizedBox(width: 6),
        Text(text, style: const TextStyle(fontSize: 12)),
      ],
    );
  }

  void _showAddWeightDialog(BuildContext context) {
    final ctrl = TextEditingController(text: currentWeight.toStringAsFixed(1));
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('تسجيل قياس وزن جديد'),
        content: TextField(
          controller: ctrl,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: const InputDecoration(labelText: 'الوزن (كغ)'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
          ElevatedButton(
            onPressed: () {
              final v = double.tryParse(ctrl.text.trim());
              if (v != null && v > 20 && v < 300) {
                onLogWeight(v);
              }
              Navigator.pop(ctx);
            },
            child: const Text('حفظ'),
          ),
        ],
      ),
    );
  }
}
