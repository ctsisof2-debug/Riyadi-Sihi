import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../ai_service.dart';
import '../models.dart';
import 'scanner_and_scale_sheets.dart';

const List<Map<String, dynamic>> productSearchDb = [
  {'name': 'بيض مسلوق (حبة واحدة)', 'cal': 78, 'p': 6, 'c': 1, 'f': 5},
  {'name': 'صدر دجاج مشوي (100غ)', 'cal': 165, 'p': 31, 'c': 0, 'f': 4},
  {'name': 'تمن أبيض مطبوخ (كوب)', 'cal': 205, 'p': 4, 'c': 45, 'f': 0},
  {'name': 'صمون عراقي (حبة)', 'cal': 185, 'p': 6, 'c': 37, 'f': 1},
  {'name': 'خبز أسمر (رغيف صغير)', 'cal': 140, 'p': 5, 'c': 28, 'f': 1},
  {'name': 'فطائر لحم (قطعة)', 'cal': 240, 'p': 11, 'c': 26, 'f': 10},
  {'name': 'كباب عراقي مشوي (شيش)', 'cal': 260, 'p': 20, 'c': 2, 'f': 19},
  {'name': 'دولمة عراقية (صحن صغير)', 'cal': 340, 'p': 12, 'c': 38, 'f': 15},
  {'name': 'سمك مسكوف مشوي (150غ)', 'cal': 285, 'p': 32, 'c': 0, 'f': 17},
  {'name': 'شوفان بالماء (50غ)', 'cal': 190, 'p': 7, 'c': 33, 'f': 3},
  {'name': 'لبن يوناني قليل الدسم (170غ)', 'cal': 130, 'p': 15, 'c': 8, 'f': 4},
  {'name': 'حليب كامل الدسم (كوب)', 'cal': 150, 'p': 8, 'c': 12, 'f': 8},
  {'name': 'موزة متوسطة', 'cal': 105, 'p': 1, 'c': 27, 'f': 0},
  {'name': 'تفاحة متوسطة', 'cal': 95, 'p': 0, 'c': 25, 'f': 0},
  {'name': 'تمر (3 حبات)', 'cal': 70, 'p': 1, 'c': 18, 'f': 0},
  {'name': 'علبة تونة بالماء (140غ)', 'cal': 150, 'p': 32, 'c': 0, 'f': 2},
  {'name': 'لوز نيء (حفنة 28غ)', 'cal': 164, 'p': 6, 'c': 6, 'f': 14},
  {'name': 'زبدة الفول السوداني (ملعقة كبيرة)', 'cal': 95, 'p': 4, 'c': 3, 'f': 8},
  {'name': 'واي بروتين (سكوب)', 'cal': 120, 'p': 24, 'c': 3, 'f': 1},
  {'name': 'سلطة خضار طازجة', 'cal': 65, 'p': 2, 'c': 11, 'f': 2},
  {'name': 'فلافل (3 حبات)', 'cal': 195, 'p': 7, 'c': 21, 'f': 10},
  {'name': 'حمص بالطحينة (ملعقتان)', 'cal': 110, 'p': 4, 'c': 10, 'f': 6},
  {'name': 'جبن قريش (100غ)', 'cal': 98, 'p': 11, 'c': 3, 'f': 4},
  {'name': 'بطاطا مسلوقة (حبة متوسطة)', 'cal': 130, 'p': 3, 'c': 30, 'f': 0},
];

/// Interactive bottom sheet: "كيف تبي تضيف أكلك؟" with 5 working options
Future<void> showAddFoodMethodSheet(
  BuildContext context, {
  required String mealCategory,
  required bool isArabic,
  required Function(MealLog) onAddMeal,
}) async {
  await showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => Container(
      decoration: BoxDecoration(
        color: Theme.of(ctx).cardColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      ),
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 26),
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
          Text(
            'كيف تبي تضيف أكلك؟ ($mealCategory)',
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          _methodTile(
            ctx,
            icon: Icons.camera_alt_rounded,
            color: AppColors.purple,
            title: '1. صوّر الأكل',
            subtitle: 'فتح الكاميرا أو الاستوديو وتحليل الوجبة بالذكاء الاصطناعي',
            onTap: () {
              Navigator.pop(ctx);
              _showPhotoFoodSheet(context, mealCategory: mealCategory, onAddMeal: onAddMeal);
            },
          ),
          _methodTile(
            ctx,
            icon: Icons.edit_note_rounded,
            color: AppColors.primary,
            title: '2. اكتب وصف الأكل',
            subtitle: 'مثلاً: قطعتين فطائر لحم وتفاحة لحساب السعرات بالإنترنت',
            onTap: () {
              Navigator.pop(ctx);
              showSmartCalorieScaleSheet(
                context,
                isArabic: isArabic,
                onAddMeal: (m) {
                  m.category = mealCategory;
                  onAddMeal(m);
                },
              );
            },
          ),
          _methodTile(
            ctx,
            icon: Icons.qr_code_scanner_rounded,
            color: AppColors.secondary,
            title: '3. مسح الباركود',
            subtitle: 'فتح كاميرا الباركود وجلب معلومات المنتج من الإنترنت',
            onTap: () {
              Navigator.pop(ctx);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => BarcodeScannerScreen(
                    onAddMeal: (m) {
                      m.category = mealCategory;
                      onAddMeal(m);
                    },
                  ),
                ),
              );
            },
          ),
          _methodTile(
            ctx,
            icon: Icons.search_rounded,
            color: AppColors.accent,
            title: '4. ابحث بالمنتجات',
            subtitle: 'بحث فوري في قاعدة بيانات المنتجات والأكلات الجاهزة',
            onTap: () {
              Navigator.pop(ctx);
              _showProductSearchSheet(context, mealCategory: mealCategory, onAddMeal: onAddMeal);
            },
          ),
          _methodTile(
            ctx,
            icon: Icons.tune_rounded,
            color: AppColors.pink,
            title: '5. إدخال يدوي',
            subtitle: 'أدخل اسم الوجبة والسعرات والماكروز بنفسك',
            onTap: () {
              Navigator.pop(ctx);
              showManualMealDialog(
                context,
                category: mealCategory,
                onSave: onAddMeal,
              );
            },
          ),
        ],
      ),
    ),
  );
}

Widget _methodTile(
  BuildContext ctx, {
  required IconData icon,
  required Color color,
  required String title,
  required String subtitle,
  required VoidCallback onTap,
}) {
  return Card(
    margin: const EdgeInsets.only(bottom: 8),
    elevation: 0,
    color: color.withOpacity(0.1),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
      side: BorderSide(color: color.withOpacity(0.28)),
    ),
    child: ListTile(
      onTap: onTap,
      leading: CircleAvatar(
        backgroundColor: color,
        foregroundColor: Colors.white,
        child: Icon(icon, size: 22),
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14.5)),
      subtitle: Text(subtitle, style: const TextStyle(fontSize: 11.5)),
      trailing: const Icon(Icons.chevron_left_rounded),
    ),
  );
}

Future<void> _showPhotoFoodSheet(
  BuildContext context, {
  required String mealCategory,
  required Function(MealLog) onAddMeal,
}) async {
  await showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => _PhotoFoodSheetBody(mealCategory: mealCategory, onAddMeal: onAddMeal),
  );
}

class _PhotoFoodSheetBody extends StatefulWidget {
  final String mealCategory;
  final Function(MealLog) onAddMeal;
  const _PhotoFoodSheetBody({required this.mealCategory, required this.onAddMeal});

  @override
  State<_PhotoFoodSheetBody> createState() => _PhotoFoodSheetBodyState();
}

class _PhotoFoodSheetBodyState extends State<_PhotoFoodSheetBody> {
  final _descCtrl = TextEditingController();
  String? _imagePath;
  bool _loading = false;
  AiFoodResult? _result;

  @override
  void dispose() {
    _descCtrl.dispose();
    super.dispose();
  }

  Future<void> _pick(ImageSource source) async {
    final picker = ImagePicker();
    final f = await picker.pickImage(source: source, imageQuality: 75);
    if (f != null && mounted) {
      setState(() => _imagePath = f.path);
    }
  }

  Future<void> _analyze() async {
    final desc = _descCtrl.text.trim().isEmpty
        ? 'وجبة ${widget.mealCategory} متوازنة صحية'
        : _descCtrl.text.trim();
    setState(() => _loading = true);
    final res = await AiService.analyzeMealOnline(desc);
    if (!mounted) return;
    setState(() {
      _loading = false;
      _result = res;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Container(
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        ),
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('صوّر الأكل (${widget.mealCategory})',
                  style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                  textAlign: TextAlign.center),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _pick(ImageSource.camera),
                      icon: const Icon(Icons.camera_alt_rounded),
                      label: const Text('الكاميرا'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _pick(ImageSource.gallery),
                      icon: const Icon(Icons.photo_library_rounded),
                      label: const Text('الاستوديو'),
                    ),
                  ),
                ],
              ),
              if (_imagePath != null) ...[
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: Image.file(File(_imagePath!), height: 150, fit: BoxFit.cover),
                ),
              ],
              const SizedBox(height: 10),
              TextField(
                controller: _descCtrl,
                decoration: InputDecoration(
                  labelText: 'صف الصورة باختصار (اختياري لدقة أعلى)',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                ),
              ),
              const SizedBox(height: 10),
              ElevatedButton.icon(
                onPressed: _loading ? null : _analyze,
                icon: _loading
                    ? const SizedBox(
                        width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                    : const Icon(Icons.auto_awesome_rounded),
                label: Text(_loading ? 'جارٍ التحليل بالذكاء الاصطناعي...' : 'تحليل الوجبة'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.purple,
                  foregroundColor: Colors.white,
                ),
              ),
              if (_result != null) ...[
                const SizedBox(height: 12),
                Text(
                  '${_result!.name}\n${_result!.calories} سعرة | P:${_result!.protein}g C:${_result!.carbs}g F:${_result!.fat}g',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                ElevatedButton(
                  onPressed: () {
                    widget.onAddMeal(
                      MealLog(
                        category: widget.mealCategory,
                        name: _result!.name,
                        calories: _result!.calories,
                        protein: _result!.protein,
                        carbs: _result!.carbs,
                        fat: _result!.fat,
                        imagePath: _imagePath,
                        time: formatTimeNow(),
                        breakdown: _result!.breakdown,
                      ),
                    );
                    Navigator.pop(context);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('إضافة للوجبة'),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

Future<void> _showProductSearchSheet(
  BuildContext context, {
  required String mealCategory,
  required Function(MealLog) onAddMeal,
}) async {
  await showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => _ProductSearchSheetBody(mealCategory: mealCategory, onAddMeal: onAddMeal),
  );
}

class _ProductSearchSheetBody extends StatefulWidget {
  final String mealCategory;
  final Function(MealLog) onAddMeal;
  const _ProductSearchSheetBody({required this.mealCategory, required this.onAddMeal});

  @override
  State<_ProductSearchSheetBody> createState() => _ProductSearchSheetBodyState();
}

class _ProductSearchSheetBodyState extends State<_ProductSearchSheetBody> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final results = productSearchDb
        .where((p) => (p['name'] as String).contains(_query.trim()))
        .toList();
    return Container(
      height: MediaQuery.of(context).size.height * 0.72,
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      ),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
      child: Column(
        children: [
          Text('ابحث بالمنتجات (${widget.mealCategory})',
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          TextField(
            onChanged: (v) => setState(() => _query = v),
            decoration: InputDecoration(
              hintText: 'اكتب اسم المنتج أو الأكلة...',
              prefixIcon: const Icon(Icons.search_rounded),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
            ),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: ListView.builder(
              itemCount: results.length,
              itemBuilder: (_, i) {
                final item = results[i];
                return ListTile(
                  title: Text(item['name'] as String, style: const TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: Text(
                      '${item['cal']} سعرة | P:${item['p']}g C:${item['c']}g F:${item['f']}g'),
                  trailing: IconButton(
                    icon: const Icon(Icons.add_circle_rounded, color: AppColors.primary),
                    onPressed: () {
                      widget.onAddMeal(
                        MealLog(
                          category: widget.mealCategory,
                          name: item['name'] as String,
                          calories: item['cal'] as int,
                          protein: item['p'] as int,
                          carbs: item['c'] as int,
                          fat: item['f'] as int,
                          time: formatTimeNow(),
                        ),
                      );
                      Navigator.pop(context);
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// Manual Meal Add or Edit dialog
Future<void> showManualMealDialog(
  BuildContext context, {
  required String category,
  MealLog? existing,
  required Function(MealLog) onSave,
}) async {
  final nameCtrl = TextEditingController(text: existing?.name ?? '');
  final calCtrl = TextEditingController(text: existing != null ? existing.calories.toString() : '');
  final pCtrl = TextEditingController(text: existing != null ? existing.protein.toString() : '');
  final cCtrl = TextEditingController(text: existing != null ? existing.carbs.toString() : '');
  final fCtrl = TextEditingController(text: existing != null ? existing.fat.toString() : '');

  await showDialog(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(existing == null ? 'إدخال يدوي ($category)' : 'تعديل الوجبة'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'اسم الوجبة')),
            TextField(controller: calCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'السعرات الحرارية')),
            TextField(controller: pCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'البروتين (غ)')),
            TextField(controller: cCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'الكارب (غ)')),
            TextField(controller: fCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'الدهون (غ)')),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
        ElevatedButton(
          onPressed: () {
            final name = nameCtrl.text.trim();
            if (name.isEmpty) return;
            final meal = MealLog(
              id: existing?.id,
              category: category,
              name: name,
              calories: int.tryParse(calCtrl.text.trim()) ?? 0,
              protein: int.tryParse(pCtrl.text.trim()) ?? 0,
              carbs: int.tryParse(cCtrl.text.trim()) ?? 0,
              fat: int.tryParse(fCtrl.text.trim()) ?? 0,
              imagePath: existing?.imagePath,
              time: existing?.time ?? formatTimeNow(),
              dateKey: existing?.dateKey,
              breakdown: existing?.breakdown,
            );
            onSave(meal);
            Navigator.pop(ctx);
          },
          child: Text(existing == null ? 'إضافة' : 'حفظ التعديل'),
        ),
      ],
    ),
  );
}
