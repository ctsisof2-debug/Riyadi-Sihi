import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:video_player/video_player.dart';
import '../models.dart';

class AddWorkoutSheet extends StatefulWidget {
  final double currentWeight;
  final String defaultDay;
  final Function(CustomExercise) onSave;

  const AddWorkoutSheet({
    super.key,
    required this.currentWeight,
    required this.defaultDay,
    required this.onSave,
  });

  @override
  State<AddWorkoutSheet> createState() => _AddWorkoutSheetState();
}

class _AddWorkoutSheetState extends State<AddWorkoutSheet> {
  final _nameCtrl = TextEditingController();
  final _minutesCtrl = TextEditingController(text: '30');
  final _setsRepsCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();
  final _mediaUrlCtrl = TextEditingController();

  String _type = 'تمارين القوة';
  String _intensity = 'متوسط';
  late String _day;
  String _mediaPath = '';
  bool _isVideo = false;
  bool _isNetworkMedia = false;

  // Stopwatch (count-up)
  Timer? _swTimer;
  int _swSeconds = 0;
  bool _swRunning = false;

  // Rest countdown timer
  Timer? _restTimer;
  int _restSeconds = 60;
  int _restTarget = 60;
  bool _restRunning = false;

  final List<Map<String, dynamic>> _types = const [
    {'label': 'المشي', 'icon': Icons.directions_walk_rounded, 'color': Color(0xFF00C896)},
    {'label': 'الجري', 'icon': Icons.directions_run_rounded, 'color': Color(0xFF3B82F6)},
    {'label': 'تمارين القوة', 'icon': Icons.fitness_center_rounded, 'color': Color(0xFFFFB300)},
    {'label': 'السباحة', 'icon': Icons.pool_rounded, 'color': Color(0xFF06B6D4)},
    {'label': 'اليوغا', 'icon': Icons.self_improvement_rounded, 'color': Color(0xFF8B5CF6)},
    {'label': 'الرقص', 'icon': Icons.music_note_rounded, 'color': Color(0xFFEC4899)},
    {'label': 'إدخال يدوي', 'icon': Icons.edit_note_rounded, 'color': Color(0xFF64748B)},
  ];

  @override
  void initState() {
    super.initState();
    _day = widget.defaultDay;
  }

  @override
  void dispose() {
    _swTimer?.cancel();
    _restTimer?.cancel();
    _nameCtrl.dispose();
    _minutesCtrl.dispose();
    _setsRepsCtrl.dispose();
    _notesCtrl.dispose();
    _mediaUrlCtrl.dispose();
    super.dispose();
  }

  void _toggleStopwatch() {
    if (_swRunning) {
      _swTimer?.cancel();
      setState(() {
        _swRunning = false;
        final mins = (_swSeconds / 60).ceil();
        if (mins > 0) _minutesCtrl.text = mins.toString();
      });
    } else {
      setState(() => _swRunning = true);
      _swTimer = Timer.periodic(const Duration(seconds: 1), (_) {
        if (mounted) setState(() => _swSeconds++);
      });
    }
  }

  void _resetStopwatch() {
    _swTimer?.cancel();
    setState(() {
      _swRunning = false;
      _swSeconds = 0;
    });
  }

  void _toggleRestTimer() {
    if (_restRunning) {
      _restTimer?.cancel();
      setState(() => _restRunning = false);
    } else {
      if (_restSeconds <= 0) _restSeconds = _restTarget;
      setState(() => _restRunning = true);
      _restTimer = Timer.periodic(const Duration(seconds: 1), (_) {
        if (!mounted) return;
        if (_restSeconds > 1) {
          setState(() => _restSeconds--);
        } else {
          _restTimer?.cancel();
          setState(() {
            _restSeconds = 0;
            _restRunning = false;
          });
          HapticFeedback.heavyImpact();
          SystemSound.play(SystemSoundType.alert);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('⏰ انتهت فترة الراحة! ابدأ الجولة التالية 💪')),
          );
        }
      });
    }
  }

  void _setRestPreset(int sec) {
    _restTimer?.cancel();
    setState(() {
      _restRunning = false;
      _restTarget = sec;
      _restSeconds = sec;
    });
  }

  String _fmt(int totalSec) {
    final m = (totalSec ~/ 60).toString().padLeft(2, '0');
    final s = (totalSec % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  Future<void> _pickMedia({required bool video}) async {
    final picker = ImagePicker();
    final XFile? file = video
        ? await picker.pickVideo(source: ImageSource.gallery)
        : await picker.pickImage(source: ImageSource.gallery);
    if (file != null && mounted) {
      setState(() {
        _mediaPath = file.path;
        _isVideo = video;
        _isNetworkMedia = false;
      });
    }
  }

  void _save() {
    final mins = int.tryParse(_minutesCtrl.text.trim()) ?? 30;
    final title = _nameCtrl.text.trim().isEmpty ? _type : _nameCtrl.text.trim();
    final burned = estimateBurnedCalories(
      type: _type,
      intensity: _intensity,
      minutes: mins,
      weightKg: widget.currentWeight,
    );
    final urlText = _mediaUrlCtrl.text.trim();
    final finalMedia = urlText.isNotEmpty ? urlText : _mediaPath;
    final isNet = urlText.isNotEmpty;
    final isVid = isNet
        ? (urlText.toLowerCase().endsWith('.mp4') || urlText.toLowerCase().endsWith('.mov'))
        : _isVideo;

    widget.onSave(
      CustomExercise(
        day: _day,
        title: title,
        type: _type,
        intensity: _intensity,
        minutes: mins,
        burnedCal: burned,
        setsReps: _setsRepsCtrl.text.trim(),
        notes: _notesCtrl.text.trim(),
        mediaPath: finalMedia,
        isVideo: isVid,
        isNetworkMedia: isNet,
        completed: false,
      ),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final mins = int.tryParse(_minutesCtrl.text.trim()) ?? 30;
    final previewBurn = estimateBurnedCalories(
      type: _type,
      intensity: _intensity,
      minutes: mins,
      weightKg: widget.currentWeight,
    );

    return Scaffold(
      appBar: AppBar(title: const Text('إضافة تمرين جديد')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('اختر نوع التمرين', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
            const SizedBox(height: 10),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _types.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
                childAspectRatio: 1.05,
              ),
              itemBuilder: (_, i) {
                final item = _types[i];
                final selected = _type == item['label'];
                final c = item['color'] as Color;
                return InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () => setState(() => _type = item['label'] as String),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    decoration: BoxDecoration(
                      color: selected ? c.withOpacity(0.22) : Theme.of(context).cardColor,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: selected ? c : Colors.grey.withOpacity(0.2),
                        width: selected ? 2 : 1,
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(item['icon'] as IconData, color: c, size: 28),
                        const SizedBox(height: 6),
                        Text(
                          item['label'] as String,
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 14),

            // Timers Card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            children: [
                              const Text('مؤقت التمرين (تصاعدي)', style: TextStyle(fontSize: 12, color: Colors.grey)),
                              const SizedBox(height: 4),
                              Text(
                                _fmt(_swSeconds),
                                style: const TextStyle(
                                  fontSize: 26,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.primary,
                                ),
                              ),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  IconButton(
                                    onPressed: _toggleStopwatch,
                                    icon: Icon(_swRunning ? Icons.pause_circle : Icons.play_circle),
                                    color: AppColors.primary,
                                  ),
                                  IconButton(
                                    onPressed: _resetStopwatch,
                                    icon: const Icon(Icons.replay_rounded),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        Container(width: 1, height: 80, color: Colors.grey.withOpacity(0.25)),
                        Expanded(
                          child: Column(
                            children: [
                              const Text('مؤقت الراحة (تنازلي)', style: TextStyle(fontSize: 12, color: Colors.grey)),
                              const SizedBox(height: 4),
                              Text(
                                _fmt(_restSeconds),
                                style: const TextStyle(
                                  fontSize: 26,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.accent,
                                ),
                              ),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  IconButton(
                                    onPressed: _toggleRestTimer,
                                    icon: Icon(_restRunning ? Icons.pause_circle : Icons.play_circle),
                                    color: AppColors.accent,
                                  ),
                                  TextButton(
                                    onPressed: () => _setRestPreset(_restTarget == 60 ? 90 : (_restTarget == 90 ? 30 : 60)),
                                    child: Text('${_restTarget}ث'),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),

            TextField(
              controller: _nameCtrl,
              decoration: InputDecoration(
                labelText: 'اسم التمرين الذي أديته اليوم (مثال: بنش برس / سكوات)',
                prefixIcon: const Icon(Icons.sports_gymnastics_rounded),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _minutesCtrl,
                    keyboardType: TextInputType.number,
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      labelText: 'المدة (دقيقة)',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: _day,
                    decoration: InputDecoration(
                      labelText: 'اليوم',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                    items: allWeekDaysAr
                        .map((d) => DropdownMenuItem(value: d, child: Text(d)))
                        .toList(),
                    onChanged: (v) => setState(() => _day = v ?? _day),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            const Text('الشدة', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              children: ['خفيف', 'متوسط', 'شديد'].map((lv) {
                return ChoiceChip(
                  label: Text(lv),
                  selected: _intensity == lv,
                  onSelected: (_) => setState(() => _intensity = lv),
                );
              }).toList(),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _setsRepsCtrl,
              decoration: InputDecoration(
                labelText: 'الجولات والتكرارات (مثال: 4×12)',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _notesCtrl,
              decoration: InputDecoration(
                labelText: 'ملاحظات الأداء (اختياري)',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _mediaUrlCtrl,
              decoration: InputDecoration(
                labelText: 'رابط صورة / GIF / فيديو للتوضيح (اختياري)',
                prefixIcon: const Icon(Icons.link_rounded),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _pickMedia(video: false),
                    icon: const Icon(Icons.image_rounded),
                    label: const Text('صورة / GIF'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _pickMedia(video: true),
                    icon: const Icon(Icons.videocam_rounded),
                    label: const Text('فيديو قصير'),
                  ),
                ),
              ],
            ),
            if (_mediaPath.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  '✓ تم إرفاق ${_isVideo ? 'فيديو' : 'صورة'} من الاستوديو',
                  style: const TextStyle(color: AppColors.primary, fontSize: 12),
                ),
              ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.12),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Text(
                '🔥 السعرات المحروقة المتوقعة: $previewBurn سعرة',
                textAlign: TextAlign.center,
                style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary, fontSize: 15),
              ),
            ),
            const SizedBox(height: 14),
            SizedBox(
              height: 50,
              child: ElevatedButton.icon(
                onPressed: _save,
                icon: const Icon(Icons.check_rounded),
                label: const Text('حفظ التمرين في السجل', style: TextStyle(fontWeight: FontWeight.bold)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ExerciseMediaPreview extends StatefulWidget {
  final CustomExercise exercise;
  const ExerciseMediaPreview({super.key, required this.exercise});

  @override
  State<ExerciseMediaPreview> createState() => _ExerciseMediaPreviewState();
}

class _ExerciseMediaPreviewState extends State<ExerciseMediaPreview> {
  VideoPlayerController? _vc;

  @override
  void initState() {
    super.initState();
    if (widget.exercise.isVideo && widget.exercise.mediaPath.isNotEmpty) {
      _vc = widget.exercise.isNetworkMedia
          ? VideoPlayerController.networkUrl(Uri.parse(widget.exercise.mediaPath))
          : VideoPlayerController.file(File(widget.exercise.mediaPath));
      _vc!.initialize().then((_) {
        if (mounted) setState(() {});
      });
    }
  }

  @override
  void dispose() {
    _vc?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final path = widget.exercise.mediaPath;
    if (path.isEmpty) return const SizedBox.shrink();

    if (widget.exercise.isVideo) {
      if (_vc == null || !_vc!.value.isInitialized) {
        return const Padding(
          padding: EdgeInsets.all(12),
          child: Center(child: CircularProgressIndicator()),
        );
      }
      return Column(
        children: [
          AspectRatio(
            aspectRatio: _vc!.value.aspectRatio,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: VideoPlayer(_vc!),
            ),
          ),
          IconButton(
            onPressed: () {
              setState(() {
                _vc!.value.isPlaying ? _vc!.pause() : _vc!.play();
              });
            },
            icon: Icon(_vc!.value.isPlaying ? Icons.pause_circle : Icons.play_circle, size: 32),
          ),
        ],
      );
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: widget.exercise.isNetworkMedia
          ? Image.network(path, height: 150, width: double.infinity, fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => const SizedBox.shrink())
          : Image.file(File(path), height: 150, width: double.infinity, fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => const SizedBox.shrink()),
    );
  }
}
