import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models.dart';
import '../widgets/brand_widgets.dart';

class SettingsScreen extends StatefulWidget {
  final bool isArabic;
  final bool isDark;
  final bool addBurnedToGoal;
  final bool waterReminder;
  final bool mealReminder;
  final bool workoutReminder;
  final String userName;
  final String authEmail;
  final String authProvider;
  final double currentWeight;
  final double targetWeight;
  final double heightCm;
  final int age;
  final int targetCal;
  final VoidCallback onToggleTheme;
  final VoidCallback onToggleLanguage;
  final ValueChanged<bool> onToggleBurned;
  final ValueChanged<bool> onToggleWaterReminder;
  final ValueChanged<bool> onToggleMealReminder;
  final ValueChanged<bool> onToggleWorkoutReminder;
  final VoidCallback onOpenAnalytics;
  final Function(String email, String provider) onSignIn;
  final VoidCallback onSignOut;
  final Function({
    required String name,
    required double weight,
    required double targetWeight,
    required double height,
    required int age,
    required int targetCal,
  }) onSaveProfile;

  const SettingsScreen({
    super.key,
    required this.isArabic,
    required this.isDark,
    required this.addBurnedToGoal,
    required this.waterReminder,
    required this.mealReminder,
    required this.workoutReminder,
    required this.userName,
    required this.authEmail,
    required this.authProvider,
    required this.currentWeight,
    required this.targetWeight,
    required this.heightCm,
    required this.age,
    required this.targetCal,
    required this.onToggleTheme,
    required this.onToggleLanguage,
    required this.onToggleBurned,
    required this.onToggleWaterReminder,
    required this.onToggleMealReminder,
    required this.onToggleWorkoutReminder,
    required this.onOpenAnalytics,
    required this.onSignIn,
    required this.onSignOut,
    required this.onSaveProfile,
  });

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _emailCtrl.text = widget.authEmail;
  }

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  String t(String ar, String en) => widget.isArabic ? ar : en;

  Future<void> _launch(BuildContext context, String url) async {
    try {
      await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(t('تعذّر فتح الرابط', 'Could not open link'))),
        );
      }
    }
  }

  Future<void> _socialLogin(String provider, String url) async {
    await _launch(context, url);
    widget.onSignIn(
      widget.authEmail.isNotEmpty ? widget.authEmail : '$provider User',
      provider,
    );
  }

  void _emailLogin() {
    final email = _emailCtrl.text.trim();
    final pass = _passwordCtrl.text.trim();
    if (email.isEmpty || !email.contains('@')) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(t('يرجى إدخال بريد إلكتروني صحيح', 'Enter a valid email'))),
      );
      return;
    }
    if (pass.length < 4) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(t('يرجى إدخال كلمة مرور (4 أحرف على الأقل)', 'Enter a password (min 4 chars)'))),
      );
      return;
    }
    widget.onSignIn(email, 'البريد الإلكتروني');
    _passwordCtrl.clear();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(t('تم تسجيل الدخول بنجاح ✓', 'Signed in successfully ✓'))),
    );
  }

  void _openEditDialog(BuildContext context) {
    final nameCtrl = TextEditingController(text: widget.userName);
    final weightCtrl = TextEditingController(text: widget.currentWeight.toStringAsFixed(1));
    final targetWCtrl = TextEditingController(text: widget.targetWeight.toStringAsFixed(1));
    final heightCtrl = TextEditingController(text: widget.heightCm.toStringAsFixed(0));
    final ageCtrl = TextEditingController(text: widget.age.toString());
    final calCtrl = TextEditingController(text: widget.targetCal.toString());

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(t('تعديل خطتي وجسمي وبياناتي', 'Edit Profile & Goals')),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: nameCtrl, decoration: InputDecoration(labelText: t('الاسم', 'Name'))),
              TextField(controller: ageCtrl, keyboardType: TextInputType.number, decoration: InputDecoration(labelText: t('العمر', 'Age'))),
              TextField(controller: heightCtrl, keyboardType: TextInputType.number, decoration: InputDecoration(labelText: t('الطول (سم)', 'Height (cm)'))),
              TextField(controller: weightCtrl, keyboardType: TextInputType.number, decoration: InputDecoration(labelText: t('الوزن الحالي (كغ)', 'Current Weight'))),
              TextField(controller: targetWCtrl, keyboardType: TextInputType.number, decoration: InputDecoration(labelText: t('الوزن الهدف (كغ)', 'Target Weight'))),
              TextField(
                controller: calCtrl,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: t('السعرات اليومية (تعديل يدوي حر)', 'Daily Calories (manual)'),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(t('إلغاء', 'Cancel'))),
          ElevatedButton(
            onPressed: () {
              widget.onSaveProfile(
                name: nameCtrl.text.trim().isEmpty ? widget.userName : nameCtrl.text.trim(),
                weight: double.tryParse(weightCtrl.text.trim()) ?? widget.currentWeight,
                targetWeight: double.tryParse(targetWCtrl.text.trim()) ?? widget.targetWeight,
                height: double.tryParse(heightCtrl.text.trim()) ?? widget.heightCm,
                age: int.tryParse(ageCtrl.text.trim()) ?? widget.age,
                targetCal: (int.tryParse(calCtrl.text.trim()) ?? widget.targetCal).clamp(500, 10000),
              );
              Navigator.pop(ctx);
            },
            child: Text(t('حفظ التعديلات', 'Save')),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isSignedIn = widget.authProvider.isNotEmpty;
    return Scaffold(
      appBar: AppBar(title: Text(t('الإعدادات والتواصل', 'Settings & Contact'))),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 90),
        children: [
          const Center(child: EngineerBrandBadge(size: 72, showNameBelow: true)),
          const SizedBox(height: 16),

          // About the App Card (حول البرنامج)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.info_rounded, color: AppColors.primary),
                      const SizedBox(width: 8),
                      Text(
                        t('حول البرنامج', 'About the App'),
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    t('اسم التطبيق: برنامج رياضي صحي', 'App Name: Riyadi Sihi'),
                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    t('رقم الإصدار: الإصدار 1.2.0 (2026)', 'Version: 1.2.0 (2026)'),
                    style: const TextStyle(color: AppColors.secondary, fontWeight: FontWeight.w600, fontSize: 12.5),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    t(
                      'الهدف من البرنامج: مساعدة المستخدمين على تنظيم تغذيتهم اليومية، حساب السعرات الحرارية والماكروز بدقة، متابعة التمارين الرياضية والكورسات المخصصة، والوصول لأهدافهم الصحية بأسلوب ذكي وسهل.',
                      'Goal: Help users organize daily nutrition, accurately track calories and macros, follow workouts and custom courses, and reach their health goals easily.',
                    ),
                    style: const TextStyle(fontSize: 12.5, height: 1.5),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.primary.withOpacity(0.35)),
                    ),
                    child: Text(
                      t('تصميم وتطوير المبرمج م. هيثم طاهر حبيب',
                          'Designed & Developed by Eng. Haitham Taher Habib'),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: AppColors.primary,
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Account & Sign-In Section (الحساب وتسجيل الدخول)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.account_circle_rounded, color: AppColors.secondary),
                      const SizedBox(width: 8),
                      Text(
                        t('الحساب وتسجيل الدخول', 'Account & Sign-In'),
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  if (isSignedIn) ...[
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.verified_user_rounded, color: AppColors.primary),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              t('متصل عبر ${widget.authProvider}\n${widget.authEmail.isNotEmpty ? widget.authEmail : widget.userName}',
                                  'Connected via ${widget.authProvider}\n${widget.authEmail}'),
                              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12.5),
                            ),
                          ),
                          TextButton(
                            onPressed: widget.onSignOut,
                            child: Text(t('تسجيل الخروج', 'Sign Out'),
                                style: const TextStyle(color: AppColors.danger)),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                  ],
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
                  const SizedBox(height: 10),
                  ElevatedButton.icon(
                    onPressed: _emailLogin,
                    icon: const Icon(Icons.login_rounded, size: 18),
                    label: Text(t('تسجيل الدخول / إنشاء حساب', 'Sign In / Create Account')),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _socialBtn(t('تسجيل الدخول عبر Google', 'Sign in with Google'),
                      Icons.g_mobiledata_rounded, const Color(0xFFDB4437), 'Google',
                      'https://accounts.google.com'),
                  const SizedBox(height: 6),
                  _socialBtn(t('تسجيل الدخول عبر Facebook', 'Sign in with Facebook'),
                      Icons.facebook_rounded, const Color(0xFF1877F2), 'Facebook',
                      'https://www.facebook.com/login'),
                  const SizedBox(height: 6),
                  _socialBtn(t('تسجيل الدخول عبر Instagram', 'Sign in with Instagram'),
                      Icons.camera_alt_rounded, const Color(0xFFE1306C), 'Instagram',
                      'https://www.instagram.com/accounts/login/'),
                  const SizedBox(height: 6),
                  _socialBtn(
                    t('تسجيل الدخول عبر TikTok', 'Sign in with TikTok'),
                    Icons.music_note_rounded,
                    widget.isDark ? const Color(0xFF25F4EE) : const Color(0xFF111111),
                    'TikTok',
                    'https://www.tiktok.com/login',
                    textColor: widget.isDark ? Colors.black : Colors.white,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.edit_rounded, color: AppColors.primary),
                  title: Text(t('تعديل خطتي وجسمي', 'Edit Plan & Body')),
                  subtitle: Text(t('تعديل الوزن، الطول، العمر والسعرات يدوياً', 'Adjust weight, height, age & calories')),
                  onTap: () => _openEditDialog(context),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.person_outline_rounded, color: AppColors.secondary),
                  title: Text(t('تعديل بياناتي', 'Edit My Info')),
                  subtitle: Text(widget.userName),
                  onTap: () => _openEditDialog(context),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.monitor_weight_rounded, color: AppColors.accent),
                  title: Text(t('سجل الوزن', 'Weight Log')),
                  onTap: widget.onOpenAnalytics,
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.directions_run_rounded, color: AppColors.purple),
                  title: Text(t('سجل النشاط البدني', 'Activity Log')),
                  onTap: widget.onOpenAnalytics,
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.group_rounded, color: AppColors.pink),
                  title: Text(t('إدارة الأصدقاء', 'Manage Friends')),
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(t('شارك إنجازك مع أصدقائك من الصفحة الرئيسية!', 'Share your progress from Home!'))),
                    );
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          Card(
            child: Column(
              children: [
                SwitchListTile(
                  secondary: Icon(widget.isDark ? Icons.dark_mode_rounded : Icons.light_mode_rounded, color: AppColors.accent),
                  title: Text(t('الوضع الليلي الداكن (Dark Mode)', 'Dark Mode')),
                  value: widget.isDark,
                  onChanged: (_) => widget.onToggleTheme(),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.language_rounded, color: AppColors.secondary),
                  title: Text(t('تبديل اللغة (العربية / English)', 'Language (Arabic / English)')),
                  trailing: Text(widget.isArabic ? 'العربية' : 'English', style: const TextStyle(fontWeight: FontWeight.bold)),
                  onTap: widget.onToggleLanguage,
                ),
                const Divider(height: 1),
                SwitchListTile(
                  secondary: const Icon(Icons.local_fire_department_rounded, color: AppColors.primary),
                  title: Text(t('إضافة السعرات المحروقة للهدف اليومي', 'Add burned calories to daily goal')),
                  value: widget.addBurnedToGoal,
                  onChanged: widget.onToggleBurned,
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          Card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                  child: Text(t('التذكيرات الذكية', 'Smart Reminders'),
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                ),
                SwitchListTile(
                  secondary: const Icon(Icons.water_drop_rounded, color: AppColors.secondary),
                  title: Text(t('تذكير بشرب الماء', 'Water Reminder')),
                  value: widget.waterReminder,
                  onChanged: widget.onToggleWaterReminder,
                ),
                SwitchListTile(
                  secondary: const Icon(Icons.restaurant_rounded, color: AppColors.primary),
                  title: Text(t('تذكير بتسجيل الوجبات', 'Meal Logging Reminder')),
                  value: widget.mealReminder,
                  onChanged: widget.onToggleMealReminder,
                ),
                SwitchListTile(
                  secondary: const Icon(Icons.fitness_center_rounded, color: AppColors.accent),
                  title: Text(t('تذكير بموعد التمرين', 'Workout Reminder')),
                  value: widget.workoutReminder,
                  onChanged: widget.onToggleWorkoutReminder,
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(t('تواصل معنا — كابتن هيثم طاهر حبيب', 'Contact Us — Capt. Haitham Taher'),
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                  const SizedBox(height: 6),
                  InkWell(
                    onTap: () => _launch(context, 'tel:009647859181743'),
                    child: const Padding(
                      padding: EdgeInsets.symmetric(vertical: 6),
                      child: Row(
                        children: [
                          Icon(Icons.phone_rounded, color: AppColors.primary),
                          SizedBox(width: 8),
                          Text('009647859181743', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      ElevatedButton.icon(
                        onPressed: () => _launch(context, 'https://wa.me/9647859181743'),
                        icon: const Icon(Icons.chat_rounded, size: 18),
                        label: const Text('واتساب'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF25D366),
                          foregroundColor: Colors.white,
                        ),
                      ),
                      ElevatedButton.icon(
                        onPressed: () => _launch(context, 'viber://chat?number=%2B9647859181743'),
                        icon: const Icon(Icons.phone_in_talk_rounded, size: 18),
                        label: const Text('فايبر'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF7360F2),
                          foregroundColor: Colors.white,
                        ),
                      ),
                      ElevatedButton.icon(
                        onPressed: () => _launch(context, 'https://t.me/haethm'),
                        icon: const Icon(Icons.send_rounded, size: 18),
                        label: const Text('تلكرام @haethm'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF0088CC),
                          foregroundColor: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _socialBtn(
    String label,
    IconData icon,
    Color color,
    String provider,
    String url, {
    Color textColor = Colors.white,
  }) {
    return SizedBox(
      height: 42,
      child: ElevatedButton.icon(
        onPressed: () => _socialLogin(provider, url),
        icon: Icon(icon, size: 20),
        label: Text(label, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          foregroundColor: textColor,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
    );
  }
}
