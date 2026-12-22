import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../ai_service.dart';
import '../models.dart';
import '../widgets/brand_widgets.dart';

/// Smart Calorie Scale sheet (أيقونة الميزان) linked to internet AI
Future<void> showSmartCalorieScaleSheet(
  BuildContext context, {
  required bool isArabic,
  required Function(MealLog) onAddMeal,
}) async {
  await showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => _SmartScaleSheetBody(isArabic: isArabic, onAddMeal: onAddMeal),
  );
}

class _SmartScaleSheetBody extends StatefulWidget {
  final bool isArabic;
  final Function(MealLog) onAddMeal;
  const _SmartScaleSheetBody({required this.isArabic, required this.onAddMeal});

  @override
  State<_SmartScaleSheetBody> createState() => _SmartScaleSheetBodyState();
}

class _SmartScaleSheetBodyState extends State<_SmartScaleSheetBody> {
  final _queryCtrl = TextEditingController();
  String _category = 'غداء';
  bool _loading = false;
  AiFoodResult? _result;

  @override
  void dispose() {
    _queryCtrl.dispose();
    super.dispose();
  }

  Future<void> _analyze() async {
    if (_queryCtrl.text.trim().isEmpty) return;
    setState(() {
      _loading = true;
      _result = null;
    });
    final res = await AiService.analyzeMealOnline(_queryCtrl.text.trim());
    if (!mounted) return;
    setState(() {
      _loading = false;
      _result = res;
    });
  }

  @override
  Widget build(BuildContext context) {
    final bg = Theme.of(context).cardColor;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Container(
        decoration: BoxDecoration(
          color: bg,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        ),
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 44,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.withOpacity(0.4),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              const Row(
                children: [
                  ScaleIconBadge(size: 46),
                  SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'حاسبة السعرات الذكية (الميزان)',
                          style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                        ),
                        Text(
                          'اكتب أي وجبة لحساب السعرات والماكروز بالإنترنت',
                          style: TextStyle(fontSize: 12, color: Colors.grey),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                children: ['فطور', 'غداء', 'عشاء', 'سناك'].map((c) {
                  return ChoiceChip(
                    label: Text(c),
                    selected: _category == c,
                    onSelected: (_) => setState(() => _category = c),
                  );
                }).toList(),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _queryCtrl,
                maxLines: 2,
                decoration: InputDecoration(
                  hintText: 'مثال: صحن تمن مع صدر دجاج مشوي وسلطة خضار...',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
                  prefixIcon: const Icon(Icons.restaurant_rounded),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 48,
                child: ElevatedButton.icon(
                  onPressed: _loading ? null : _analyze,
                  icon: _loading
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                        )
                      : const Icon(Icons.auto_awesome_rounded),
                  label: Text(_loading ? 'جارٍ التحليل عبر الإنترنت...' : 'احسب السعرات الآن'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                ),
              ),
              if (_result != null) ...[
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: AppColors.primary.withOpacity(0.4)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              _result!.name,
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                            ),
                          ),
                          Chip(
                            label: Text(
                              _result!.fromInternet ? 'متصل بالذكاء' : 'تحليل محلي',
                              style: const TextStyle(fontSize: 11),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _macroCol('السعرات', '${_result!.calories}', AppColors.accent),
                          _macroCol('بروتين', '${_result!.protein}g', AppColors.primary),
                          _macroCol('كارب', '${_result!.carbs}g', AppColors.secondary),
                          _macroCol('دهون', '${_result!.fat}g', AppColors.pink),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        _result!.breakdown,
                        style: const TextStyle(fontSize: 12.5, height: 1.4),
                      ),
                      const SizedBox(height: 12),
                      ElevatedButton.icon(
                        onPressed: () {
                          widget.onAddMeal(
                            MealLog(
                              category: _category,
                              name: _result!.name,
                              calories: _result!.calories,
                              protein: _result!.protein,
                              carbs: _result!.carbs,
                              fat: _result!.fat,
                              time: formatTimeNow(),
                              breakdown: _result!.breakdown,
                            ),
                          );
                          Navigator.pop(context);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('تمت إضافة الوجبة للعداد اليومي ✓')),
                          );
                        },
                        icon: const Icon(Icons.add_task_rounded),
                        label: const Text('إضافة للعداد اليومي'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _macroCol(String label, String val, Color c) {
    return Column(
      children: [
        Text(val, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: c)),
        Text(label, style: const TextStyle(fontSize: 11, color: Colors.grey)),
      ],
    );
  }
}

/// Camera Barcode Scanner Screen
class BarcodeScannerScreen extends StatefulWidget {
  final Function(MealLog) onAddMeal;
  const BarcodeScannerScreen({super.key, required this.onAddMeal});

  @override
  State<BarcodeScannerScreen> createState() => _BarcodeScannerScreenState();
}

class _BarcodeScannerScreenState extends State<BarcodeScannerScreen> {
  bool _processing = false;

  Future<void> _onDetect(BarcodeCapture capture) async {
    if (_processing) return;
    final code = capture.barcodes.firstOrNull?.rawValue;
    if (code == null || code.isEmpty) return;
    setState(() => _processing = true);

    final res = await AiService.lookupBarcode(code);
    if (!mounted) return;
    if (res == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('لم يتم العثور على المنتج (باركود: $code). جرّب الميزان الذكي.')),
      );
      setState(() => _processing = false);
      return;
    }

    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(res.name),
        content: Text(
          'السعرات: ${res.calories} سعرة\nبروتين: ${res.protein}g • كارب: ${res.carbs}g • دهون: ${res.fat}g\n\n${res.breakdown}',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
          ElevatedButton(
            onPressed: () {
              widget.onAddMeal(
                MealLog(
                  category: 'سناك',
                  name: res.name,
                  calories: res.calories,
                  protein: res.protein,
                  carbs: res.carbs,
                  fat: res.fat,
                  time: formatTimeNow(),
                  breakdown: res.breakdown,
                ),
              );
              Navigator.pop(ctx);
              Navigator.pop(context);
            },
            child: const Text('إضافة لليوم'),
          ),
        ],
      ),
    );
    if (mounted) setState(() => _processing = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('ماسح الباركود الغذائي')),
      body: Stack(
        children: [
          MobileScanner(onDetect: _onDetect),
          Center(
            child: Container(
              width: 240,
              height: 160,
              decoration: BoxDecoration(
                border: Border.all(color: AppColors.primaryBright, width: 3),
                borderRadius: BorderRadius.circular(18),
              ),
            ),
          ),
          if (_processing)
            Container(
              color: Colors.black54,
              child: const Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 10),
                    Text('جارٍ جلب السعرات من الإنترنت...', style: TextStyle(color: Colors.white)),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
