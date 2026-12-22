import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models.dart';
import '../widgets/brand_widgets.dart';

class SettingsScreen extends StatelessWidget {
  final bool isArabic;
  final bool isDark;
  final bool addBurnedToGoal;
  final bool waterReminder;
  final bool mealReminder;
  final bool workoutReminder;
  final String userName;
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
    required this.onSaveProfile,
  });

  String t(String ar, String en) => isArabic ? ar : en;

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

  void _openEditDialog(BuildContext context) {
    final nameCtrl = TextEditingController(text: userName);
    final weightCtrl = TextEditingController(text: currentWeight.toStringAsFixed(1));
    final targetWCtrl = TextEditingController(text: targetWeight.toStringAsFixed(1));
    final heightCtrl = TextEditingController(text: heightCm.toStringAsFixed(0));
    final ageCtrl = TextEditingController(text: age.toString());
    final calCtrl = TextEditingController(text: targetCal.toString());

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
              onSaveProfile(
                name: nameCtrl.text.trim().isEmpty ? userName : nameCtrl.text.trim(),
                weight: double.tryParse(weightCtrl.text.trim()) ?? currentWeight,
                targetWeight: double.tryParse(targetWCtrl.text.trim()) ?? targetWeight,
                height: double.tryParse(heightCtrl.text.trim()) ?? heightCm,
                age: int.tryParse(ageCtrl.text.trim()) ?? age,
                targetCal: (int.tryParse(calCtrl.text.trim()) ?? targetCal).clamp(500, 10000),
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
    return Scaffold(
      appBar: AppBar(title: Text(t('الإعدادات والتواصل', 'Settings & Contact'))),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 90),
        children: [
          const Center(child: EngineerBrandBadge(size: 72, showNameBelow: true)),
          const SizedBox(height: 16),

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
                  subtitle: Text(userName),
                  onTap: () => _openEditDialog(context),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.monitor_weight_rounded, color: AppColors.accent),
                  title: Text(t('سجل الوزن', 'Weight Log')),
                  onTap: onOpenAnalytics,
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.directions_run_rounded, color: AppColors.purple),
                  title: Text(t('سجل النشاط البدني', 'Activity Log')),
                  onTap: onOpenAnalytics,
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
                  secondary: Icon(isDark ? Icons.dark_mode_rounded : Icons.light_mode_rounded, color: AppColors.accent),
                  title: Text(t('الوضع الليلي الداكن (Dark Mode)', 'Dark Mode')),
                  value: isDark,
                  onChanged: (_) => onToggleTheme(),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.language_rounded, color: AppColors.secondary),
                  title: Text(t('تبديل اللغة (العربية / English)', 'Language (Arabic / English)')),
                  trailing: Text(isArabic ? 'العربية' : 'English', style: const TextStyle(fontWeight: FontWeight.bold)),
                  onTap: onToggleLanguage,
                ),
                const Divider(height: 1),
                SwitchListTile(
                  secondary: const Icon(Icons.local_fire_department_rounded, color: AppColors.primary),
                  title: Text(t('إضافة السعرات المحروقة للهدف اليومي', 'Add burned calories to daily goal')),
                  value: addBurnedToGoal,
                  onChanged: onToggleBurned,
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Smart Reminders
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
                  value: waterReminder,
                  onChanged: onToggleWaterReminder,
                ),
                SwitchListTile(
                  secondary: const Icon(Icons.restaurant_rounded, color: AppColors.primary),
                  title: Text(t('تذكير بتسجيل الوجبات', 'Meal Logging Reminder')),
                  value: mealReminder,
                  onChanged: onToggleMealReminder,
                ),
                SwitchListTile(
                  secondary: const Icon(Icons.fitness_center_rounded, color: AppColors.accent),
                  title: Text(t('تذكير بموعد التمرين', 'Workout Reminder')),
                  value: workoutReminder,
                  onChanged: onToggleWorkoutReminder,
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Contact Us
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
          const SizedBox(height: 12),

          Card(
            child: ListTile(
              leading: const Icon(Icons.policy_rounded),
              title: Text(t('الشروط والأحكام وسياسة الخصوصية', 'Terms & Privacy Policy')),
              onTap: () {
                showDialog(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: Text(t('الشروط والخصوصية', 'Terms & Privacy')),
                    content: Text(t(
                      'تطبيق برنامج رياضي صحي (تصميم وتطوير م. هيثم طاهر حبيب) يحفظ بياناتك محلياً على جهازك لخصوصيتك الكاملة، ويستخدم الإنترنت فقط عند طلب تحليل الوجبات أو المساعد الذكي أو مسح الباركود.',
                      'Riyadi Sihi stores your data locally on your device for full privacy and uses the internet only for AI meal analysis, AI Coach, and barcode lookup.',
                    )),
                    actions: [
                      TextButton(onPressed: () => Navigator.pop(ctx), child: Text(t('حسناً', 'OK'))),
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
