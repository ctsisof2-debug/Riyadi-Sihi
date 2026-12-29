import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:video_player/video_player.dart';
import '../models.dart';
import '../services/voice_coach_service.dart';

class WorkoutRowEntry {
  String name;
  String repsOrTime;
  String restSeconds;
  String mediaPath; // image/gif/video local permanent path
  String mediaType; // 'image' | 'video' | ''

  WorkoutRowEntry({
    this.name = '',
    this.repsOrTime = '',
    this.restSeconds = '',
    this.mediaPath = '',
    this.mediaType = '',
  });

  Map<String, dynamic> toJson() => {
        'name': name,
        'repsOrTime': repsOrTime,
        'restSeconds': restSeconds,
        'mediaPath': mediaPath,
        'mediaType': mediaType,
      };

  factory WorkoutRowEntry.fromJson(Map<String, dynamic> j) => WorkoutRowEntry(
        name: j['name'] ?? '',
        repsOrTime: j['repsOrTime'] ?? '',
        restSeconds: j['restSeconds'] ?? '',
        mediaPath: j['mediaPath'] ?? '',
        mediaType: j['mediaType'] ?? '',
      );
}

class InteractiveWorkoutTable extends StatefulWidget {
  final String storageKey;
  final String headerTitle;
  final int initialRows;

  const InteractiveWorkoutTable({
    super.key,
    required this.storageKey,
    required this.headerTitle,
    this.initialRows = 10,
  });

  @override
  State<InteractiveWorkoutTable> createState() =>
      _InteractiveWorkoutTableState();
}

class _InteractiveWorkoutTableState extends State<InteractiveWorkoutTable> {
  final List<WorkoutRowEntry> _rows = [];
  final List<TextEditingController> _nameCtrls = [];
  final List<TextEditingController> _repsCtrls = [];
  final List<TextEditingController> _restCtrls = [];
  bool _loading = true;

  // Active rest timer
  int? _activeTimerIndex;
  int _remainingSeconds = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _timer?.cancel();
    for (final c in _nameCtrls) {
      c.dispose();
    }
    for (final c in _repsCtrls) {
      c.dispose();
    }
    for (final c in _restCtrls) {
      c.dispose();
    }
    super.dispose();
  }

  void _syncControllers() {
    for (final c in _nameCtrls) {
      c.dispose();
    }
    for (final c in _repsCtrls) {
      c.dispose();
    }
    for (final c in _restCtrls) {
      c.dispose();
    }
    _nameCtrls.clear();
    _repsCtrls.clear();
    _restCtrls.clear();

    for (final r in _rows) {
      _nameCtrls.add(TextEditingController(text: r.name));
      _repsCtrls.add(TextEditingController(text: r.repsOrTime));
      _restCtrls.add(TextEditingController(text: r.restSeconds));
    }
  }

  Future<void> _load() async {
    final p = await SharedPreferences.getInstance();
    final raw = p.getString(widget.storageKey);
    _rows.clear();
    if (raw != null && raw.isNotEmpty) {
      try {
        final list = jsonDecode(raw) as List;
        _rows.addAll(
          list.map((e) => WorkoutRowEntry.fromJson(Map<String, dynamic>.from(e))),
        );
      } catch (_) {}
    }
    while (_rows.length < widget.initialRows) {
      _rows.add(WorkoutRowEntry());
    }
    _syncControllers();
    if (mounted) {
      setState(() => _loading = false);
    }
  }

  Future<void> _save() async {
    final p = await SharedPreferences.getInstance();
    await p.setString(
      widget.storageKey,
      jsonEncode(_rows.map((e) => e.toJson()).toList()),
    );
  }

  void _addRow() {
    setState(() {
      _rows.add(WorkoutRowEntry());
      _nameCtrls.add(TextEditingController());
      _repsCtrls.add(TextEditingController());
      _restCtrls.add(TextEditingController());
    });
    _save();
  }

  void _startOrStopTimer(int index) {
    if (_activeTimerIndex == index) {
      _timer?.cancel();
      setState(() {
        _activeTimerIndex = null;
        _remainingSeconds = 0;
      });
      return;
    }

    final rawSec = _restCtrls[index].text.trim();
    final secs = int.tryParse(rawSec) ?? 60;
    if (secs <= 0) return;

    _timer?.cancel();
    setState(() {
      _activeTimerIndex = index;
      _remainingSeconds = secs;
    });

    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) {
        t.cancel();
        return;
      }
      if (_remainingSeconds <= 1) {
        t.cancel();
        setState(() {
          _activeTimerIndex = null;
          _remainingSeconds = 0;
        });
        VoiceCoachService.instance.speakRestFinished();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            backgroundColor: AppColors.primary,
            content: Text('انتهت الراحة، ابدأ التمرين التالي 🔥'),
          ),
        );
      } else {
        setState(() => _remainingSeconds--);
      }
    });
  }

  Future<void> _attachMedia(int index) async {
    final choice = await showModalBottomSheet<String>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.image_rounded, color: AppColors.primary),
                title: const Text('إرفاق صورة أو GIF من الاستوديو'),
                onTap: () => Navigator.pop(ctx, 'image'),
              ),
              ListTile(
                leading: const Icon(Icons.videocam_rounded, color: AppColors.secondary),
                title: const Text('إرفاق فيديو قصير من الاستوديو'),
                onTap: () => Navigator.pop(ctx, 'video'),
              ),
              if (_rows[index].mediaPath.isNotEmpty)
                ListTile(
                  leading: const Icon(Icons.delete_outline_rounded, color: AppColors.danger),
                  title: const Text('إزالة المرفق الحالي'),
                  onTap: () => Navigator.pop(ctx, 'remove'),
                ),
            ],
          ),
        ),
      ),
    );

    if (choice == null) return;
    if (choice == 'remove') {
      setState(() {
        _rows[index].mediaPath = '';
        _rows[index].mediaType = '';
      });
      await _save();
      return;
    }

    try {
      final picker = ImagePicker();
      final picked = choice == 'video'
          ? await picker.pickVideo(source: ImageSource.gallery)
          : await picker.pickImage(source: ImageSource.gallery, imageQuality: 85);
      if (picked == null) return;

      final dir = await getApplicationDocumentsDirectory();
      final ext = picked.path.contains('.')
          ? picked.path.split('.').last
          : (choice == 'video' ? 'mp4' : 'jpg');
      final dest = File(
        '${dir.path}/workout_media_${DateTime.now().millisecondsSinceEpoch}.$ext',
      );
      await File(picked.path).copy(dest.path);

      setState(() {
        _rows[index].mediaPath = dest.path;
        _rows[index].mediaType = choice;
      });
      await _save();
    } catch (_) {}
  }

  void _previewMedia(WorkoutRowEntry row) {
    if (row.mediaPath.isEmpty || !File(row.mediaPath).existsSync()) return;
    showDialog(
      context: context,
      builder: (_) => Dialog(
        insetPadding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      row.name.isEmpty ? 'مرفق التمرين' : row.name,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close_rounded),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),
            if (row.mediaType == 'video')
              _InlineVideoPreview(path: row.mediaPath)
            else
              ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 420),
                child: Image.file(
                  File(row.mediaPath),
                  fit: BoxFit.contain,
                ),
              ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 100),
      children: [
        if (_activeTimerIndex != null)
          Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.18),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.primary.withOpacity(0.5)),
            ),
            child: Row(
              children: [
                const Icon(Icons.timer_rounded, color: AppColors.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'مؤقت الراحة (تمرين #${_activeTimerIndex! + 1}): $_remainingSeconds ثانية',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                TextButton(
                  onPressed: () => _startOrStopTimer(_activeTimerIndex!),
                  child: const Text('إيقاف'),
                ),
              ],
            ),
          ),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Text(
              widget.headerTitle,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
          ),
        ),
        const SizedBox(height: 8),
        // Header labels
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
          child: Row(
            children: const [
              SizedBox(width: 28, child: Text('#', textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
              Expanded(flex: 3, child: Text('اسم التمرين', textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11.5))),
              SizedBox(width: 6),
              Expanded(flex: 2, child: Text('التكرار/الوقت', textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
              SizedBox(width: 6),
              Expanded(flex: 2, child: Text('الراحة (ث)', textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
              SizedBox(width: 68, child: Text('مؤقت/مرفق', textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 10.5))),
            ],
          ),
        ),
        ...List.generate(_rows.length, (i) {
          final row = _rows[i];
          final hasMedia = row.mediaPath.isNotEmpty && File(row.mediaPath).existsSync();
          final isRunning = _activeTimerIndex == i;

          return Card(
            margin: const EdgeInsets.only(bottom: 8),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
              child: Column(
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      SizedBox(
                        width: 26,
                        child: Text(
                          '${i + 1}',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: AppColors.primary,
                            fontSize: 13,
                          ),
                        ),
                      ),
                      Expanded(
                        flex: 3,
                        child: TextField(
                          controller: _nameCtrls[i],
                          style: const TextStyle(fontSize: 12.5),
                          decoration: const InputDecoration(
                            isDense: true,
                            contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                            border: OutlineInputBorder(),
                          ),
                          onChanged: (v) {
                            _rows[i].name = v;
                            _save();
                          },
                        ),
                      ),
                      const SizedBox(width: 5),
                      Expanded(
                        flex: 2,
                        child: TextField(
                          controller: _repsCtrls[i],
                          style: const TextStyle(fontSize: 12.5),
                          decoration: const InputDecoration(
                            isDense: true,
                            contentPadding: EdgeInsets.symmetric(horizontal: 6, vertical: 8),
                            border: OutlineInputBorder(),
                          ),
                          onChanged: (v) {
                            _rows[i].repsOrTime = v;
                            _save();
                          },
                        ),
                      ),
                      const SizedBox(width: 5),
                      Expanded(
                        flex: 2,
                        child: TextField(
                          controller: _restCtrls[i],
                          keyboardType: TextInputType.number,
                          style: const TextStyle(fontSize: 12.5),
                          decoration: const InputDecoration(
                            isDense: true,
                            contentPadding: EdgeInsets.symmetric(horizontal: 6, vertical: 8),
                            border: OutlineInputBorder(),
                          ),
                          onChanged: (v) {
                            _rows[i].restSeconds = v;
                            _save();
                          },
                        ),
                      ),
                      const SizedBox(width: 2),
                      SizedBox(
                        width: 32,
                        height: 34,
                        child: IconButton(
                          padding: EdgeInsets.zero,
                          tooltip: isRunning ? 'إيقاف المؤقت' : 'تشغيل مؤقت الراحة',
                          icon: Icon(
                            isRunning ? Icons.stop_circle_rounded : Icons.play_circle_fill_rounded,
                            color: isRunning ? AppColors.danger : AppColors.primary,
                            size: 24,
                          ),
                          onPressed: () => _startOrStopTimer(i),
                        ),
                      ),
                      SizedBox(
                        width: 32,
                        height: 34,
                        child: IconButton(
                          padding: EdgeInsets.zero,
                          tooltip: 'إرفاق صورة / GIF / فيديو',
                          icon: Icon(
                            hasMedia
                                ? (row.mediaType == 'video'
                                    ? Icons.videocam_rounded
                                    : Icons.image_rounded)
                                : Icons.attach_file_rounded,
                            color: hasMedia ? AppColors.secondary : Colors.grey,
                            size: 22,
                          ),
                          onPressed: () => _attachMedia(i),
                        ),
                      ),
                    ],
                  ),
                  if (hasMedia)
                    Padding(
                      padding: const EdgeInsets.only(top: 6, right: 26),
                      child: InkWell(
                        onTap: () => _previewMedia(row),
                        borderRadius: BorderRadius.circular(10),
                        child: Row(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: row.mediaType == 'video'
                                  ? Container(
                                      width: 56,
                                      height: 40,
                                      color: Colors.black54,
                                      child: const Icon(Icons.play_arrow_rounded, color: Colors.white),
                                    )
                                  : Image.file(
                                      File(row.mediaPath),
                                      width: 56,
                                      height: 40,
                                      fit: BoxFit.cover,
                                    ),
                            ),
                            const SizedBox(width: 8),
                            const Text(
                              'اضغط لعرض المرفق',
                              style: TextStyle(fontSize: 11.5, color: AppColors.secondary),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
          );
        }),
        const SizedBox(height: 6),
        ElevatedButton.icon(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 12),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          ),
          onPressed: _addRow,
          icon: const Icon(Icons.add_rounded),
          label: const Text('+ إضافة تمرين جديد للجدول', style: TextStyle(fontWeight: FontWeight.bold)),
        ),
      ],
    );
  }
}

class _InlineVideoPreview extends StatefulWidget {
  final String path;
  const _InlineVideoPreview({required this.path});

  @override
  State<_InlineVideoPreview> createState() => _InlineVideoPreviewState();
}

class _InlineVideoPreviewState extends State<_InlineVideoPreview> {
  late VideoPlayerController _ctrl;
  bool _ready = false;

  @override
  void initState() {
    super.initState();
    _ctrl = VideoPlayerController.file(File(widget.path))
      ..initialize().then((_) {
        if (mounted) {
          setState(() => _ready = true);
          _ctrl.play();
        }
      });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_ready) {
      return const Padding(
        padding: EdgeInsets.all(24),
        child: CircularProgressIndicator(),
      );
    }
    return AspectRatio(
      aspectRatio: _ctrl.value.aspectRatio,
      child: Stack(
        alignment: Alignment.bottomCenter,
        children: [
          VideoPlayer(_ctrl),
          IconButton(
            icon: Icon(
              _ctrl.value.isPlaying ? Icons.pause_circle : Icons.play_circle,
              color: Colors.white,
              size: 40,
            ),
            onPressed: () {
              setState(() {
                if (_ctrl.value.isPlaying) {
                  _ctrl.pause();
                } else {
                  _ctrl.play();
                }
              });
            },
          ),
        ],
      ),
    );
  }
}

class WorkoutDayDetailScreen extends StatelessWidget {
  final String workoutId;
  final String title;
  final String subtitle;

  const WorkoutDayDetailScreen({
    super.key,
    required this.workoutId,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              Text(subtitle, style: const TextStyle(fontSize: 11, color: Colors.grey)),
            ],
          ),
        ),
        body: InteractiveWorkoutTable(
          storageKey: 'workout_day_table_$workoutId',
          headerTitle: 'املأ جدولك التدريبي بحرية — يمكنك إرفاق صورة/GIF/فيديو وتشغيل مؤقت الراحة الصوتي',
        ),
      ),
    );
  }
}

class MilitaryWorkoutsScreen extends StatelessWidget {
  const MilitaryWorkoutsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: DefaultTabController(
        length: 2,
        child: Scaffold(
          appBar: AppBar(
            title: const Text('تمارين العسكريين'),
            bottom: const TabBar(
              indicatorColor: AppColors.primary,
              labelColor: AppColors.primary,
              tabs: [
                Tab(text: 'تمارين الإجازة (في قاعة المدني)'),
                Tab(text: 'تمارين المعسكر (بدون أجهزة / ميداني)'),
              ],
            ),
          ),
          body: const TabBarView(
            children: [
              InteractiveWorkoutTable(
                storageKey: 'military_leave_gym_table_v1',
                headerTitle: 'جدول تمارين الإجازة (في قاعة المدني) — قابل للكتابة والتعديل الكامل',
              ),
              InteractiveWorkoutTable(
                storageKey: 'military_camp_field_table_v1',
                headerTitle: 'جدول تمارين المعسكر (بدون أجهزة / ميداني) — قابل للكتابة والتعديل الكامل',
              ),
            ],
          ),
        ),
      ),
    );
  }
}
