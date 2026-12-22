import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models.dart';
import '../widgets/brand_widgets.dart';

class AuthOnboardingScreen extends StatefulWidget {
  final bool isArabic;
  final bool isDark;
  final VoidCallback onToggleTheme;
  final VoidCallback onToggleLanguage;
  final Future<void> Function({
    required String name,
    required String gender,
    required int age,
    required double height,
    required double currentWeight,
    required double targetWeight,
    required String activityLevel,
    required int targetCal,
    required int targetProtein,
    required int targetCarbs,
    required int targetFat,
  }) onComplete;

  const AuthOnboardingScreen({
    super.key,
    required this.isArabic,
    required this.isDark,
    required this.onToggleTheme,
    required this.onToggleLanguage,
    required this.onComplete,
  });

  @override
  State<AuthOnboardingScreen> createState() => _AuthOnboardingScreenState();
}

class _AuthOnboardingScreenState extends State<AuthOnboardingScreen> {
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _ageCtrl = TextEditingController(text: '26');
  final _heightCtrl = TextEditingController(text: '175');
  final _weightCtrl = TextEditingController(text: '82');
  final _targetWeightCtrl = TextEditingController(text: '75');
  final _customCalCtrl = TextEditingController();

  String _gender = 'male';
  String _activity = 'متوسط';
  String? _linkedProvider;
  bool _manualCalMode = false;

  String t(String ar, String en) => widget.isArabic ? ar : en;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    _ageCtrl.dispose();
    _heightCtrl.dispose();
    _weightCtrl.dispose();
    _targetWeightCtrl.dispose();
    _customCalCtrl.dispose();
    super.dispose();
  }

  Future<void> _openSocialLogin(String provider, String url) async {
    final uri = Uri.parse(url);
    try {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(t('تعذّر فتح رابط $provider', 'Could not open $provider'))),
        );
      }
    }
    if (mounted) {
      setState(() => _linkedProvider = provider);
    }
  }

  Map<String, int> _currentScientific() {
    return calculateScientificGoals(
      gender: _gender,
      age: int.tryParse(_ageCtrl.text.trim()) ?? 26,
      heightCm: double.tryParse(_heightCtrl.text.trim()) ?? 175,
      weightKg: double.tryParse(_weightCtrl.text.trim()) ?? 80,
      targetWeightKg: double.tryParse(_targetWeightCtrl.text.trim()) ?? 75,
      activityLevel: _activity,
    );
  }

  Future<void> _submit() async {
    final name = _nameCtrl.text.trim().isEmpty
        ? t('بطل رياضي', 'Athlete')
        : _nameCtrl.text.trim();
    final age = int.tryParse(_ageCtrl.text.trim()) ?? 26;
    final height = double.tryParse(_heightCtrl.text.trim()) ?? 175;
    final weight = double.tryParse(_weightCtrl.text.trim()) ?? 80;
    final targetW = double.tryParse(_targetWeightCtrl.text.trim()) ?? 75;
    final sci = _currentScientific();

    int cal = sci['calories']!;
    if (_manualCalMode && _customCalCtrl.text.trim().isNotEmpty) {
      final parsed = int.tryParse(_customCalCtrl.text.trim());
      if (parsed != null && parsed >= 500) cal = parsed;
    }
    final protein = ((cal * 0.30) / 4).round();
    final carbs = ((cal * 0.40) / 4).round();
    final fat = ((cal * 0.30) / 9).round();

    await widget.onComplete(
      name: name,
      gender: _gender,
      age: age,
      height: height,
      currentWeight: weight,
      targetWeight: targetW,
      activityLevel: _activity,
      targetCal: cal,
      targetProtein: protein,
      targetCarbs: carbs,
      targetFat: fat,
    );
  }

  @override
  Widget build(BuildContext context) {
    final sci = _currentScientific();
    final bgGradient = widget.isDark
        ? const [Color(0xFF0B0E14), Color(0xFF12232E), Color(0xFF0E1B1A)]
        : const [Color(0xFFF3F6FA), Color(0xFFE6F7F2), Color(0xFFEFF4FF)];

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: bgGradient,
            begin: Alignment.topRight,
            end: Alignment.bottomLeft,
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Top quick toggles
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      onPressed: widget.onToggleLanguage,
                      icon: const Icon(Icons.language_rounded),
                      tooltip: t('تغيير اللغة', 'Change Language'),
                    ),
                    IconButton(
                      onPressed: widget.onToggleTheme,
                      icon: Icon(widget.isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded),
                      tooltip: t('الوضع الليلي/النهاري', 'Toggle Theme'),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                const Center(child: EngineerBrandBadge(size: 86, showNameBelow: true)),
                const SizedBox(height: 14),
                Text(
                  t('برنامج رياضي صحي', 'Riyadi Sihi'),
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Text(
                  t('رحلتك الذكية للياقة والتغذية المتوازنة', 'Your smart fitness & nutrition journey'),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13.5,
                    color: Theme.of(context).textTheme.bodySmall?.color?.withOpacity(0.8),
                  ),
                ),
                const SizedBox(height: 20),

                // Realistic Email & Password Sign-In
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          t('تسجيل الدخول بالبريد الإلكتروني', 'Sign In with Email'),
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                        ),
                        const SizedBox(height: 10),
                        TextField(
                          controller: _emailCtrl,
                          keyboardType: TextInputType.emailAddress,
                          decoration: InputDecoration(
                            labelText: t('البريد الإلكتروني', 'Email'),
                            prefixIcon: const Icon(Icons.email_outlined),
                            isDense: true,
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                        ),
                        const SizedBox(height: 8),
                        TextField(
                          controller: _passwordCtrl,
                          obscureText: true,
                          decoration: InputDecoration(
                            labelText: t('كلمة المرور', 'Password'),
                            prefixIcon: const Icon(Icons.lock_outline_rounded),
                            isDense: true,
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),

                // 4 Separate Social Login Buttons
                Text(
                  t('أو تسجيل الدخول السريع (4 منصات مستقلة)', 'Or Quick Sign-In (4 Separate Platforms)'),
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                ),
                const SizedBox(height: 10),
                _socialButton(
                  label: t('تسجيل دخول عبر Google', 'Sign in with Google'),
                  icon: Icons.g_mobiledata_rounded,
                  color: const Color(0xFFDB4437),
                  provider: 'Google',
                  url: 'https://accounts.google.com',
                ),
                const SizedBox(height: 8),
                _socialButton(
                  label: t('تسجيل دخول عبر Facebook', 'Sign in with Facebook'),
                  icon: Icons.facebook_rounded,
                  color: const Color(0xFF1877F2),
                  provider: 'Facebook',
                  url: 'https://www.facebook.com/login',
                ),
                const SizedBox(height: 8),
                _socialButton(
                  label: t('تسجيل دخول عبر Instagram', 'Sign in with Instagram'),
                  icon: Icons.camera_alt_rounded,
                  color: const Color(0xFFE1306C),
                  provider: 'Instagram',
                  url: 'https://www.instagram.com/accounts/login/',
                ),
                const SizedBox(height: 8),
                _socialButton(
                  label: t('تسجيل دخول عبر TikTok', 'Sign in with TikTok'),
                  icon: Icons.music_note_rounded,
                  color: widget.isDark ? const Color(0xFF25F4EE) : const Color(0xFF111111),
                  textColor: widget.isDark ? Colors.black : Colors.white,
                  provider: 'TikTok',
                  url: 'https://www.tiktok.com/login',
                ),
                if (_linkedProvider != null) ...[
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withOpacity(0.14),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      t('✓ تم فتح منصة $_linkedProvider لإتمام الدخول، أكمل بياناتك بالأسفل للبدء.',
                          '✓ Opened $_linkedProvider for sign-in. Complete your profile below.'),
                      style: const TextStyle(color: AppColors.primary, fontSize: 12),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
                const SizedBox(height: 22),

                // Editable profile card
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          t('بياناتك وأهدافك القابلة للتعديل في أي وقت', 'Your Editable Profile & Goals'),
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: _nameCtrl,
                          decoration: InputDecoration(
                            labelText: t('الاسم الكامل', 'Full Name'),
                            prefixIcon: const Icon(Icons.person_rounded),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: ChoiceChip(
                                label: Text(t('ذكر', 'Male')),
                                selected: _gender == 'male',
                                onSelected: (_) => setState(() => _gender = 'male'),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: ChoiceChip(
                                label: Text(t('أنثى', 'Female')),
                                selected: _gender == 'female',
                                onSelected: (_) => setState(() => _gender = 'female'),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: _ageCtrl,
                                keyboardType: TextInputType.number,
                                onChanged: (_) => setState(() {}),
                                decoration: InputDecoration(
                                  labelText: t('العمر', 'Age'),
                                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: TextField(
                                controller: _heightCtrl,
                                keyboardType: TextInputType.number,
                                onChanged: (_) => setState(() {}),
                                decoration: InputDecoration(
                                  labelText: t('الطول (سم)', 'Height (cm)'),
                                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: _weightCtrl,
                                keyboardType: TextInputType.number,
                                onChanged: (_) => setState(() {}),
                                decoration: InputDecoration(
                                  labelText: t('الوزن الحالي (كغ)', 'Current (kg)'),
                                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: TextField(
                                controller: _targetWeightCtrl,
                                keyboardType: TextInputType.number,
                                onChanged: (_) => setState(() {}),
                                decoration: InputDecoration(
                                  labelText: t('الوزن الهدف (كغ)', 'Target (kg)'),
                                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        DropdownButtonFormField<String>(
                          value: _activity,
                          decoration: InputDecoration(
                            labelText: t('مستوى النشاط', 'Activity Level'),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                          ),
                          items: const ['خامل', 'خفيف', 'متوسط', 'عالي']
                              .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                              .toList(),
                          onChanged: (v) => setState(() => _activity = v ?? 'متوسط'),
                        ),
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Column(
                            children: [
                              Text(
                                t('السعرات المقترحة علمياً: ${sci['calories']} سعرة/يوم',
                                    'Scientifically Suggested: ${sci['calories']} kcal/day'),
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.primary,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'P: ${sci['protein']}g  •  C: ${sci['carbs']}g  •  F: ${sci['fat']}g',
                                style: const TextStyle(fontSize: 12),
                              ),
                            ],
                          ),
                        ),
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text(t('تعديل السعرات اليومية يدوياً', 'Set custom daily calories')),
                          value: _manualCalMode,
                          onChanged: (v) => setState(() => _manualCalMode = v),
                        ),
                        if (_manualCalMode)
                          TextField(
                            controller: _customCalCtrl,
                            keyboardType: TextInputType.number,
                            decoration: InputDecoration(
                              labelText: t('السعرات اليومية المخصصة (مثال: 1000)', 'Custom Daily Calories'),
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                SizedBox(
                  height: 54,
                  child: ElevatedButton.icon(
                    onPressed: _submit,
                    icon: const Icon(Icons.rocket_launch_rounded),
                    label: Text(
                      t('ابدأ رحلتي الصحية الآن', 'Start My Healthy Journey'),
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _socialButton({
    required String label,
    required IconData icon,
    required Color color,
    Color textColor = Colors.white,
    required String provider,
    required String url,
  }) {
    return SizedBox(
      height: 48,
      child: ElevatedButton.icon(
        onPressed: () => _openSocialLogin(provider, url),
        icon: Icon(icon, size: 22),
        label: Text(label, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          foregroundColor: textColor,
          elevation: 1,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
      ),
    );
  }
}
