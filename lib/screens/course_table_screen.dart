import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models.dart';
import 'smart_timer_sheet.dart';

class CourseRowItem {
  String name;
  String repsOrTime;
  String restSeconds;
  String mediaPath;
  bool isVideo;

  CourseRowItem({
    this.name = '',
    this.repsOrTime = '',
    this.restSeconds = '',
    this.mediaPath = '',
    this.isVideo = false,
  });

  Map<String, dynamic> toJson() => {
        'name': name,
        'repsOrTime': repsOrTime,
        'restSeconds': restSeconds,
        'mediaPath': mediaPath,
        'isVideo': isVideo,
      };

  factory CourseRowItem.fromJson(Map<String, dynamic> j) => CourseRowItem(
        name: j['name']?.toString() ?? '',
        repsOrTime: j['repsOrTime']?.toString() ?? '',
        restSeconds: j['restSeconds']?.toString() ?? '',
        mediaPath: j['mediaPath']?.toString() ?? '',
        isVideo: j['isVideo'] ?? false,
      );
}

class CourseDayPlan {
  String id;
  String title;
  String mode; // 'كورس القاعة / المدني' | 'كورس المعسكر / الميدان'
  List<CourseRowItem> rows;

  CourseDayPlan({
    required this.id,
    required this.title,
    required this.mode,
    required this.rows,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'mode': mode,
        'rows': rows.map((r) => r.toJson()).toList(),
      };

  factory CourseDayPlan.fromJson(Map<String, dynamic> j) => CourseDayPlan(
        id: j['id']?.toString() ?? DateTime.now().microsecondsSinceEpoch.toString(),
        title: j['title']?.toString() ?? 'اليوم الأول',
        mode: j['mode']?.toString() ?? 'كورس القاعة / المدني',
        rows: ((j['rows'] as List?) ?? const [])
            .map((e) => CourseRowItem.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList(),
      );
}

class CourseTableScreen extends StatefulWidget {
  const CourseTableScreen({super.key});

  @override
  State<CourseTableScreen> createState() => _CourseTableScreenState();
}

class _CourseTableScreenState extends State<CourseTableScreen> {
  static const String _storageKey = 'custom_course_days_v1';
  static const String modeGym = 'كورس القاعة / المدني';
  static const String modeField = 'كورس المعسكر / الميدان';

  String _selectedMode = modeGym;
  List<CourseDayPlan> _days = [];
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final p = await SharedPreferences.getInstance();
    final raw = p.getString(_storageKey);
    if (raw != null && raw.isNotEmpty) {
      try {
        _days = (jsonDecode(raw) as List)
            .map((e) => CourseDayPlan.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList();
      } catch (_) {}
    }
    setState(() => _loaded = true);
  }

  Future<void> _save() async {
    final p = await SharedPreferences.getInstance();
    await p.setString(_storageKey, jsonEncode(_days.map((d) => d.toJson()).toList()));
  }

  void _createDayDialog() {
    final ctrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('إضافة يوم تدريبي جديد'),
        content: TextField(
          controller: ctrl,
          decoration: const InputDecoration(
            hintText: 'مثال: اليوم الأول، صدر وتراي...',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
          ElevatedButton(
            onPressed: () {
              final title = ctrl.text.trim().isEmpty
                  ? 'اليوم ${_days.where((d) => d.mode == _selectedMode).length + 1}'
                  : ctrl.text.trim();
              final plan = CourseDayPlan(
                id: DateTime.now().microsecondsSinceEpoch.toString(),
                title: title,
                mode: _selectedMode,
                rows: [CourseRowItem(), CourseRowItem(), CourseRowItem()],
              );
              setState(() => _days.add(plan));
              _save();
              Navigator.pop(ctx);
            },
            child: const Text('إضافة'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final visibleDays = _days.where((d) => d.mode == _selectedMode).toList();
    return Scaffold(
      resizeToAvoidBottomInset: true,
      appBar: AppBar(title: const Text('جدول الكورس التدريبي الذكي')),
      body: SafeArea(
        top: false,
        child: !_loaded
            ? const Center(child: CircularProgressIndicator())
            : Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: ChoiceChip(
                            label: const Center(child: Text(modeGym)),
                            selected: _selectedMode == modeGym,
                            onSelected: (_) => setState(() => _selectedMode = modeGym),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: ChoiceChip(
                            label: const Center(child: Text(modeField)),
                            selected: _selectedMode == modeField,
                            onSelected: (_) => setState(() => _selectedMode = modeField),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Expanded(
                      child: visibleDays.isEmpty
                          ? const Center(
                              child: Text(
                                'لا توجد أيام تدريبية بعد.\nاضغط بالأسفل لإضافة أول يوم في كورسك.',
                                textAlign: TextAlign.center,
                                style: TextStyle(color: Colors.grey),
                              ),
                            )
                          : ListView.builder(
                              itemCount: visibleDays.length,
                              itemBuilder: (_, i) {
                                final d = visibleDays[i];
                                return Card(
                                  margin: const EdgeInsets.only(bottom: 10),
                                  child: ListTile(
                                    leading: CircleAvatar(
                                      backgroundColor: AppColors.primary.withOpacity(0.16),
                                      child: Text('${i + 1}', style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold)),
                                    ),
                                    title: Text(d.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                                    subtitle: Text('${d.mode} • ${d.rows.length} صفوف تمارين'),
                                    trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 15),
                                    onTap: () async {
                                      await Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) => CourseDayDetailPage(
                                            day: d,
                                            onSave: () {
                                              _save();
                                              setState(() {});
                                            },
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                                );
                              },
                            ),
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      ),
                      icon: const Icon(Icons.add_rounded),
                      label: const Text('إضافة يوم تدريبي جديد'),
                      onPressed: _createDayDialog,
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}

class CourseDayDetailPage extends StatefulWidget {
  final CourseDayPlan day;
  final VoidCallback onSave;

  const CourseDayDetailPage({
    super.key,
    required this.day,
    required this.onSave,
  });

  @override
  State<CourseDayDetailPage> createState() => _CourseDayDetailPageState();
}

class _CourseDayDetailPageState extends State<CourseDayDetailPage> {
  Future<void> _pickMedia(CourseRowItem row) async {
    try {
      final picked = await ImagePicker().pickMedia();
      if (picked != null) {
        final lower = picked.path.toLowerCase();
        final isVid = lower.endsWith('.mp4') || lower.endsWith('.mov') || lower.endsWith('.mkv');
        setState(() {
          row.mediaPath = picked.path;
          row.isVideo = isVid;
        });
        widget.onSave();
      }
    } catch (_) {}
  }

  void _previewMedia(CourseRowItem row) {
    if (row.mediaPath.isEmpty || !File(row.mediaPath).existsSync()) return;
    showDialog(
      context: context,
      builder: (_) => Dialog(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              row.isVideo
                  ? const Padding(
                      padding: EdgeInsets.all(24),
                      child: Column(
                        children: [
                          Icon(Icons.play_circle_fill_rounded, size: 64, color: AppColors.primary),
                          SizedBox(height: 8),
                          Text('تم إرفاق فيديو التمرين بنجاح'),
                        ],
                      ),
                    )
                  : Image.file(File(row.mediaPath), fit: BoxFit.contain),
              const SizedBox(height: 8),
              TextButton(onPressed: () => Navigator.pop(context), child: const Text('إغلاق')),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      appBar: AppBar(title: Text(widget.day.title)),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.fromLTRB(12, 12, 12, 24),
                itemCount: widget.day.rows.length,
                itemBuilder: (_, idx) {
                  final row = widget.day.rows[idx];
                  return Card(
                    margin: const EdgeInsets.only(bottom: 10),
                    child: Padding(
                      padding: const EdgeInsets.all(10),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              CircleAvatar(
                                radius: 14,
                                backgroundColor: AppColors.primary.withOpacity(0.18),
                                child: Text('${idx + 1}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.primary)),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: TextFormField(
                                  initialValue: row.name,
                                  decoration: const InputDecoration(
                                    hintText: 'اكتب اسم التمرين',
                                    isDense: true,
                                    border: OutlineInputBorder(),
                                  ),
                                  onChanged: (v) => row.name = v,
                                ),
                              ),
                              const SizedBox(width: 6),
                              GestureDetector(
                                onLongPress: () => _pickMedia(row),
                                child: IconButton(
                                  tooltip: 'إرفاق صورة / GIF / فيديو',
                                  icon: Icon(
                                    row.mediaPath.isNotEmpty
                                        ? (row.isVideo ? Icons.videocam_rounded : Icons.image_rounded)
                                        : Icons.add_photo_alternate_outlined,
                                    color: row.mediaPath.isNotEmpty ? AppColors.primary : Colors.grey,
                                  ),
                                  onPressed: () => row.mediaPath.isNotEmpty ? _previewMedia(row) : _pickMedia(row),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Expanded(
                                child: TextFormField(
                                  initialValue: row.repsOrTime,
                                  decoration: const InputDecoration(
                                    hintText: 'التكرار / الوقت',
                                    isDense: true,
                                    border: OutlineInputBorder(),
                                  ),
                                  onChanged: (v) => row.repsOrTime = v,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: TextFormField(
                                  initialValue: row.restSeconds,
                                  keyboardType: TextInputType.number,
                                  decoration: const InputDecoration(
                                    hintText: 'الراحة بالثواني',
                                    isDense: true,
                                    border: OutlineInputBorder(),
                                  ),
                                  onChanged: (v) => row.restSeconds = v,
                                ),
                              ),
                              const SizedBox(width: 4),
                              IconButton(
                                tooltip: 'تشغيل مؤقت الراحة',
                                icon: const Icon(Icons.timer_rounded, color: AppColors.accent),
                                onPressed: () => showSmartGymTimerSheet(context),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      icon: const Icon(Icons.add_rounded),
                      label: const Text('+ إضافة سطر تمرين جديد'),
                      onPressed: () {
                        setState(() => widget.day.rows.add(CourseRowItem()));
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                    ),
                    icon: const Icon(Icons.save_rounded),
                    label: const Text('حفظ'),
                    onPressed: () {
                      widget.onSave();
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('تم حفظ الجدول التدريبي بنجاح')),
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Accurate scientific MET burned calories calculator:
/// Calories = MET * weightKg * (minutes / 60)
int calculateMetBurnedCalories({
  required double weightKg,
  required int minutes,
  required String workoutType,
  required String intensity,
}) {
  double met = 4.0;
  final t = workoutType.toLowerCase();
  if (t.contains('جري') || t.contains('run')) {
    met = 8.0;
  } else if (t.contains('مشي') || t.contains('walk')) {
    met = 4.0;
  } else if (t.contains('قوة') || t.contains('حديد') || t.contains('gym')) {
    met = intensity.contains('عال') || intensity.contains('شديد') ? 5.0 : 3.5;
  } else if (t.contains('hiit') || t.contains('تاباتا') || t.contains('هت')) {
    met = 8.0;
  } else {
    met = 4.5;
  }
  return (met * weightKg * (minutes / 60.0)).round().clamp(10, 2500);
}
