import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:video_player/video_player.dart';
import 'package:share_plus/share_plus.dart';

void main() => runApp(const RiyadiSihiApp());

class RiyadiSihiApp extends StatelessWidget {
  const RiyadiSihiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'برنامج رياضي صحي',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF0F1115),
        primaryColor: const Color(0xFF00E676),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF00E676),
          secondary: Color(0xFFFFD54F),
          surface: Color(0xFF1A1D24),
        ),
        cardTheme:CardThemeData( 
          color: const Color(0xFF1A1D24),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        ),
      ),
      home: const Directionality(textDirection: TextDirection.rtl, child: MainHomeScreen()),
    );
  }
}

class EngineerLogo extends StatelessWidget {
  final double size;
  const EngineerLogo({super.key, this.size = 45});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(colors: [Color(0xFF00E676), Color(0xFF00B0FF)]),
      ),
      padding: const EdgeInsets.all(2.5),
      child: Container(
        decoration: const BoxDecoration(shape: BoxShape.circle, color: Color(0xFF121418)),
        alignment: Alignment.center,
        padding: const EdgeInsets.all(4),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            'م. هيثم\nطاهر حبيب',
            textAlign: TextAlign.center,
            style: TextStyle(color: const Color(0xFF00E676), fontWeight: FontWeight.bold, fontSize: size * 0.22),
          ),
        ),
      ),
    );
  }
}
class MainHomeScreen extends StatefulWidget {
  const MainHomeScreen({super.key});

  @override
  State<MainHomeScreen> createState() => _MainHomeScreenState();
}

class _MainHomeScreenState extends State<MainHomeScreen> {
  int _currentIndex = 0;
  int _targetCalories = 2000;
  int _consumedCalories = 0;
  double _waterLiters = 0.0;
  String _userName = 'بطل الرياضة';

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _targetCalories = prefs.getInt('targetCalories') ?? 2000;
      _consumedCalories = prefs.getInt('consumedCalories') ?? 0;
      _waterLiters = prefs.getDouble('waterLiters') ?? 0.0;
      _userName = prefs.getString('userName') ?? 'بطل الرياضة';
    });
  }

  Future<void> _saveData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('targetCalories', _targetCalories);
    await prefs.setInt('consumedCalories', _consumedCalories);
    await prefs.setDouble('waterLiters', _waterLiters);
    await prefs.setString('userName', _userName);
  }

  @override
  Widget build(BuildContext context) {
    final screens = [
      _buildDashboard(),
      const WorkoutsTab(),
      CalculatorTab(onApply: (cal) {
        setState(() => _targetCalories = cal);
        _saveData();
      }),
      _buildAccountTab(),
    ];

    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF1A1D24),
        title: const Text('برنامج رياضي صحي', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        leading: const Padding(padding: EdgeInsets.all(6), child: EngineerLogo(size: 42)),
        actions: [
          IconButton(icon: const Icon(Icons.info_outline, color: Color(0xFF00E676)), onPressed: _showAbout),
        ],
      ),
      body: screens[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        type: BottomNavigationBarType.fixed,
        backgroundColor: const Color(0xFF1A1D24),
        selectedItemColor: const Color(0xFF00E676),
        onTap: (i) => setState(() => _currentIndex = i),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.dashboard), label: 'الرئيسية'),
          BottomNavigationBarItem(icon: Icon(Icons.fitness_center), label: 'تماريني'),
          BottomNavigationBarItem(icon: Icon(Icons.calculate), label: 'السعرات'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'حسابي'),
        ],
      ),
    );
  }
  Widget _buildDashboard() {
    int remaining = (_targetCalories - _consumedCalories).clamp(0, 99999);
    double progress = (_consumedCalories / (_targetCalories == 0 ? 1 : _targetCalories)).clamp(0.0, 1.0);
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Card(
            child: ListTile(
              leading: const Icon(Icons.local_fire_department, color: Colors.orangeAccent, size: 36),
              title: Text('أهلاً بك، $_userName 👋', style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: const Text('استمر بتمارينك اليومية يا بطل 💪'),
            ),
          ),
          const SizedBox(height: 14),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  const Text('السعرات المتبقية لليوم', style: TextStyle(color: Colors.grey)),
                  const SizedBox(height: 14),
                  Stack(
                    alignment: Alignment.center,
                    children: [
                      SizedBox(
                        width: 140,
                        height: 140,
                        child: CircularProgressIndicator(value: progress, strokeWidth: 11, color: const Color(0xFF00E676), backgroundColor: Colors.grey.shade800),
                      ),
                      Column(
                        children: [
                          Text('$remaining', style: const TextStyle(fontSize: 30, fontWeight: FontWeight.bold)),
                          const Text('سعرة متبقية', style: TextStyle(color: Color(0xFF00E676), fontSize: 12)),
                        ],
                      )
                    ],
                  ),
                  const SizedBox(height: 18),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      Column(children: [const Text('الهدف', style: TextStyle(color: Colors.grey)), Text('$_targetCalories', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.blueAccent))]),
                      Column(children: [const Text('المستهلك', style: TextStyle(color: Colors.grey)), Text('$_consumedCalories', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.orangeAccent))]),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF00E676), foregroundColor: Colors.black),
                          onPressed: _addMealDialog,
                          icon: const Icon(Icons.add),
                          label: const Text('إضافة وجبة', style: TextStyle(fontWeight: FontWeight.bold)),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.refresh, color: Colors.redAccent),
                        onPressed: () {
                          setState(() {
                            _consumedCalories = 0;
                            _waterLiters = 0.0;
                          });
                          _saveData();
                        },
                      )
                    ],
                  )
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          Card(
            child: ListTile(
              leading: const Icon(Icons.water_drop, color: Colors.lightBlueAccent, size: 34),
              title: const Text('الماء المستهلك اليوم', style: TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text('${_waterLiters.toStringAsFixed(2)} لتر', style: const TextStyle(color: Colors.lightBlueAccent, fontSize: 17, fontWeight: FontWeight.bold)),
              trailing: ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: Colors.lightBlueAccent, foregroundColor: Colors.black),
                onPressed: () {
                  setState(() => _waterLiters += 0.25);
                  _saveData();
                },
                child: const Text('+ 250 مل'),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _addMealDialog() {
    final ctrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: const Text('إضافة سعرات وجبة'),
          content: TextField(controller: ctrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'عدد السعرات')),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
            ElevatedButton(
              onPressed: () {
                final v = int.tryParse(ctrl.text) ?? 0;
                if (v > 0) {
                  setState(() => _consumedCalories += v);
                  _saveData();
                }
                Navigator.pop(ctx);
              },
              child: const Text('إضافة'),
            )
          ],
        ),
      ),
    );
  }
  Widget _buildAccountTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          const EngineerLogo(size: 85),
          const SizedBox(height: 10),
          Text(_userName, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  const Text('تسجيل الدخول السريع والربط الاجتماعي', style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  _socialBtn('دخول بحساب Google', Icons.g_mobiledata, Colors.redAccent, 'مستخدم Google'),
                  const SizedBox(height: 8),
                  _socialBtn('دخول بحساب Facebook', Icons.facebook, Colors.blueAccent, 'مستخدم Facebook'),
                  const SizedBox(height: 8),
                  _socialBtn('مشاركة عبر Instagram / TikTok', Icons.share, Colors.purpleAccent, 'نجم الرياضة'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF00E676), foregroundColor: Colors.black, minimumSize: const Size(double.infinity, 48)),
            onPressed: () => Share.share('حمل تطبيق (برنامج رياضي صحي) المجاني لوجه الله تعالى - تصميم م. هيثم طاهر حبيب'),
            icon: const Icon(Icons.share),
            label: const Text('انشر التطبيق للأجر والفائدة', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Widget _socialBtn(String title, IconData icon, Color color, String defName) {
    return OutlinedButton.icon(
      style: OutlinedButton.styleFrom(minimumSize: const Size(double.infinity, 46), side: BorderSide(color: color), foregroundColor: Colors.white),
      onPressed: () {
        final ctrl = TextEditingController(text: _userName);
        showDialog(
          context: context,
          builder: (ctx) => Directionality(
            textDirection: TextDirection.rtl,
            child: AlertDialog(
              title: Text(title),
              content: TextField(controller: ctrl, decoration: const InputDecoration(labelText: 'اكتب اسمك')),
              actions: [
                ElevatedButton(
                  onPressed: () {
                    setState(() => _userName = ctrl.text.isEmpty ? defName : ctrl.text);
                    _saveData();
                    Navigator.pop(ctx);
                  },
                  child: const Text('تأكيد'),
                )
              ],
            ),
          ),
        );
      },
      icon: Icon(icon, color: color),
      label: Text(title),
    );
  }

  void _showAbout() {
    showDialog(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const EngineerLogo(size: 95),
              const SizedBox(height: 14),
              const Text('برنامج رياضي صحي', style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              const Text('تصميم وتطوير:\nم. هيثم طاهر حبيب', textAlign: TextAlign.center, style: TextStyle(color: Color(0xFF00E676), fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              const Text('تطبيق مجاني لوجه الله تعالى لمساعدة الناس على تنظيم تمارينهم وحساب سعراتهم بدقة بدون ملل.', textAlign: TextAlign.center, style: TextStyle(fontSize: 13, color: Colors.grey)),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إغلاق', style: TextStyle(color: Color(0xFF00E676)))),
          ],
        ),
      ),
    );
  }
}
class ExerciseItem {
  String name;
  String category;
  String setsReps;
  String mediaPath;
  bool isVideo;

  ExerciseItem({required this.name, required this.category, required this.setsReps, required this.mediaPath, required this.isVideo});

  Map<String, dynamic> toJson() => {'name': name, 'category': category, 'setsReps': setsReps, 'mediaPath': mediaPath, 'isVideo': isVideo};

  factory ExerciseItem.fromJson(Map<String, dynamic> json) => ExerciseItem(
        name: json['name'],
        category: json['category'],
        setsReps: json['setsReps'],
        mediaPath: json['mediaPath'],
        isVideo: json['isVideo'] ?? false,
      );
}

class WorkoutsTab extends StatefulWidget {
  const WorkoutsTab({super.key});

  @override
  State<WorkoutsTab> createState() => _WorkoutsTabState();
}

class _WorkoutsTabState extends State<WorkoutsTab> {
  List<ExerciseItem> _exercises = [];
  String _filter = 'الكل';
  final List<String> _cats = ['الكل', 'كارديو', 'مشي', 'حديد ومقاومة', 'كروس فت', 'مرونة'];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString('user_exercises');
    if (data != null) {
      final List list = jsonDecode(data);
      setState(() => _exercises = list.map((e) => ExerciseItem.fromJson(e)).toList());
    }
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user_exercises', jsonEncode(_exercises.map((e) => e.toJson()).toList()));
  }

  void _addSheet() {
    final nameCtrl = TextEditingController();
    final setsCtrl = TextEditingController();
    String cat = 'حديد ومقاومة';
    String path = '';
    bool isVid = false;
    final picker = ImagePicker();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF1A1D24),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModal) => Directionality(
          textDirection: TextDirection.rtl,
          child: Padding(
            padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom + 20, left: 20, right: 20, top: 20),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('إضافة تمرين أو كورس جديد 💪', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'اسم التمرين', border: OutlineInputBorder())),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    value: cat,
                    decoration: const InputDecoration(labelText: 'التصنيف', border: OutlineInputBorder()),
                    items: ['كارديو', 'مشي', 'حديد ومقاومة', 'كروس فت', 'مرونة'].map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                    onChanged: (v) => setModal(() => cat = v!),
                  ),
                  const SizedBox(height: 10),
                  TextField(controller: setsCtrl, decoration: const InputDecoration(labelText: 'الجولات والتكرارات أو المدة', border: OutlineInputBorder())),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () async {
                            final img = await picker.pickImage(source: ImageSource.gallery);
                            if (img != null) setModal(() { path = img.path; isVid = false; });
                          },
                          icon: const Icon(Icons.image, color: Color(0xFF00E676)),
                          label: const Text('صورة / GIF'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () async {
                            final vid = await picker.pickVideo(source: ImageSource.gallery);
                            if (vid != null) setModal(() { path = vid.path; isVid = true; });
                          },
                          icon: const Icon(Icons.videocam, color: Colors.orangeAccent),
                          label: const Text('فيديو'),
                        ),
                      ),
                    ],
                  ),
                  if (path.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 6), child: Text(isVid ? '✅ تم إرفاق فيديو' : '✅ تم إرفاق صورة', style: const TextStyle(color: Color(0xFF00E676)))),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF00E676), foregroundColor: Colors.black, minimumSize: const Size(double.infinity, 48)),
                    onPressed: () {
                      if (nameCtrl.text.isNotEmpty) {
                        setState(() => _exercises.add(ExerciseItem(name: nameCtrl.text, category: cat, setsReps: setsCtrl.text.isEmpty ? 'حسب الرغبة' : setsCtrl.text, mediaPath: path, isVideo: isVid)));
                        _save();
                        Navigator.pop(ctx);
                      }
                    },
                    child: const Text('حفظ التمرين', style: TextStyle(fontWeight: FontWeight.bold)),
                  )
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
  @override
  Widget build(BuildContext context) {
    final list = _filter == 'الكل' ? _exercises : _exercises.where((e) => e.category == _filter).toList();
    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: const Color(0xFF00E676),
        foregroundColor: Colors.black,
        onPressed: _addSheet,
        icon: const Icon(Icons.add),
        label: const Text('إضافة تمرين / كورس', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: Column(
        children: [
          SizedBox(
            height: 55,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              itemCount: _cats.length,
              itemBuilder: (ctx, i) {
                final c = _cats[i];
                final sel = _filter == c;
                return Padding(
                  padding: const EdgeInsets.only(left: 8),
                  child: ChoiceChip(
                    label: Text(c),
                    selected: sel,
                    selectedColor: const Color(0xFF00E676),
                    labelStyle: TextStyle(color: sel ? Colors.black : Colors.white, fontWeight: FontWeight.bold),
                    onSelected: (_) => setState(() => _filter = c),
                  ),
                );
              },
            ),
          ),
          Expanded(
            child: list.isEmpty
                ? const Center(child: Text('اضغط (+ إضافة تمرين / كورس) لبناء جدولك الخاص 💪', style: TextStyle(color: Colors.grey)))
                : ListView.builder(
                    padding: const EdgeInsets.only(left: 16, right: 16, top: 8, bottom: 80),
                    itemCount: list.length,
                    itemBuilder: (ctx, i) {
                      final item = list[i];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        clipBehavior: Clip.antiAlias,
                        child: Column(
                          children: [
                            if (item.mediaPath.isNotEmpty && File(item.mediaPath).existsSync())
                              item.isVideo ? VideoBox(path: item.mediaPath) : Image.file(File(item.mediaPath), height: 190, width: double.infinity, fit: BoxFit.cover),
                            ListTile(
                              title: Text(item.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                              subtitle: Text('${item.category} • ${item.setsReps}', style: const TextStyle(color: Color(0xFF00E676))),
                              trailing: IconButton(
                                icon: const Icon(Icons.delete, color: Colors.redAccent),
                                onPressed: () {
                                  setState(() => _exercises.remove(item));
                                  _save();
                                },
                              ),
                            )
                          ],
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

class VideoBox extends StatefulWidget {
  final String path;
  const VideoBox({super.key, required this.path});
  @override
  State<VideoBox> createState() => _VideoBoxState();
}

class _VideoBoxState extends State<VideoBox> {
  late VideoPlayerController _ctrl;
  @override
  void initState() {
    super.initState();
    _ctrl = VideoPlayerController.file(File(widget.path))..initialize().then((_) { _ctrl.setLooping(true); setState(() {}); });
  }
  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) {
    if (!_ctrl.value.isInitialized) return const SizedBox(height: 150, child: Center(child: CircularProgressIndicator()));
    return GestureDetector(
      onTap: () => setState(() => _ctrl.value.isPlaying ? _ctrl.pause() : _ctrl.play()),
      child: Stack(
        alignment: Alignment.center,
        children: [
          AspectRatio(aspectRatio: _ctrl.value.aspectRatio, child: VideoPlayer(_ctrl)),
          if (!_ctrl.value.isPlaying) const Icon(Icons.play_circle_fill, size: 50, color: Colors.white70),
        ],
      ),
    );
  }
}

class CalculatorTab extends StatefulWidget {
  final Function(int) onApply;
  const CalculatorTab({super.key, required this.onApply});
  @override
  State<CalculatorTab> createState() => _CalculatorTabState();
}

class _CalculatorTabState extends State<CalculatorTab> {
  final _age = TextEditingController();
  final _height = TextEditingController();
  final _weight = TextEditingController();
  String _gender = 'male';
  double _act = 1.375;
  int? _res;

  void _calc() {
    final a = double.tryParse(_age.text) ?? 0;
    final h = double.tryParse(_height.text) ?? 0;
    final w = double.tryParse(_weight.text) ?? 0;
    if (a > 0 && h > 0 && w > 0) {
      double bmr = (10 * w) + (6.25 * h) - (5 * a) + (_gender == 'male' ? 5 : -161);
      setState(() => _res = (bmr * _act).round());
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(child: ChoiceChip(label: const Center(child: Text('ذكر 👨')), selected: _gender == 'male', selectedColor: const Color(0xFF00E676), labelStyle: TextStyle(color: _gender == 'male' ? Colors.black : Colors.white), onSelected: (_) => setState(() => _gender = 'male'))),
              const SizedBox(width: 10),
              Expanded(child: ChoiceChip(label: const Center(child: Text('أنثى 👩')), selected: _gender == 'female', selectedColor: const Color(0xFF00E676), labelStyle: TextStyle(color: _gender == 'female' ? Colors.black : Colors.white), onSelected: (_) => setState(() => _gender = 'female'))),
            ],
          ),
          const SizedBox(height: 12),
          TextField(controller: _age, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'العمر (سنة)', border: OutlineInputBorder())),
          const SizedBox(height: 10),
          TextField(controller: _height, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'الطول (سم)', border: OutlineInputBorder())),
          const SizedBox(height: 10),
          TextField(controller: _weight, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'الوزن (كجم)', border: OutlineInputBorder())),
          const SizedBox(height: 10),
          DropdownButtonFormField<double>(
            value: _act,
            decoration: const InputDecoration(labelText: 'مستوى النشاط', border: OutlineInputBorder()),
            items: const [
              DropdownMenuItem(value: 1.2, child: Text('خامل (بدون رياضة)')),
              DropdownMenuItem(value: 1.375, child: Text('نشاط خفيف (1-3 أيام)')),
              DropdownMenuItem(value: 1.55, child: Text('نشاط متوسط (3-5 أيام)')),
              DropdownMenuItem(value: 1.725, child: Text('نشاط عالي (6-7 أيام)')),
            ],
            onChanged: (v) => setState(() => _act = v!),
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF00E676), foregroundColor: Colors.black, minimumSize: const Size(double.infinity, 48)),
            onPressed: _calc,
            child: const Text('احسب السعرات بدقة', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
          if (_res != null) ...[
            const SizedBox(height: 20),
            _card('تثبيت الوزن ⚖️', _res!, Colors.blueAccent),
            _card('نزول الوزن (تنشيف) 🔥', _res! - 450, Colors.orangeAccent),
            _card('زيادة الوزن (تضخيم) 💪', _res! + 400, const Color(0xFF00E676)),
          ]
        ],
      ),
    );
  }

  Widget _card(String title, int cal, Color c) {
    return Card(
      child: ListTile(
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text('$cal سعرة يومياً', style: TextStyle(color: c, fontWeight: FontWeight.bold)),
        trailing: ElevatedButton(
          style: ElevatedButton.styleFrom(backgroundColor: c, foregroundColor: Colors.black),
          onPressed: () { widget.onApply(cal); ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('تم اعتماد $cal سعرة!'))); },
          child: const Text('اعتماد'),
        ),
      ),
    );
  }
}
