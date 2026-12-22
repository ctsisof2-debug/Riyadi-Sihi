import 'dart:convert';
import 'package:http/http.dart' as http;

class AiFoodResult {
  final String name;
  final int calories;
  final int protein;
  final int carbs;
  final int fat;
  final String breakdown;
  final bool fromInternet;

  const AiFoodResult({
    required this.name,
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fat,
    required this.breakdown,
    required this.fromInternet,
  });
}

class AiService {
  /// Calls Pollinations free text AI endpoint for live calorie/macro analysis.
  /// Falls back gracefully to a smart Arabic/Iraqi food database if offline or blocked.
  static Future<AiFoodResult> analyzeMealOnline(String query) async {
    final cleanQuery = query.trim();
    if (cleanQuery.isEmpty) {
      return const AiFoodResult(
        name: 'وجبة',
        calories: 0,
        protein: 0,
        carbs: 0,
        fat: 0,
        breakdown: 'يرجى كتابة اسم الوجبة أولاً.',
        fromInternet: false,
      );
    }

    try {
      final prompt =
          'أنت خبير تغذية. حلل هذه الوجبة وأرجع JSON فقط بدون أي نص إضافي: '
          '{"name":"اسم الوجبة","calories":رقم,"protein":رقم,"carbs":رقم,"fat":رقم,"breakdown":"تفاصيل كل مكون مع سعراته بالعربية"}. '
          'الوجبة: $cleanQuery';
      final uri = Uri.parse(
          'https://text.pollinations.ai/${Uri.encodeComponent(prompt)}?json=true');
      final res = await http.get(uri).timeout(const Duration(seconds: 12));
      if (res.statusCode == 200) {
        final raw = utf8.decode(res.bodyBytes);
        final start = raw.indexOf('{');
        final end = raw.lastIndexOf('}');
        if (start != -1 && end > start) {
          final jsonStr = raw.substring(start, end + 1);
          final data = jsonDecode(jsonStr) as Map<String, dynamic>;
          final cal = (data['calories'] as num?)?.round() ?? 0;
          if (cal > 0) {
            return AiFoodResult(
              name: (data['name'] ?? cleanQuery).toString(),
              calories: cal,
              protein: (data['protein'] as num?)?.round() ?? 0,
              carbs: (data['carbs'] as num?)?.round() ?? 0,
              fat: (data['fat'] as num?)?.round() ?? 0,
              breakdown: (data['breakdown'] ?? 'تم التحليل الذكي عبر الإنترنت').toString(),
              fromInternet: true,
            );
          }
        }
      }
    } catch (_) {
      // Fallback below
    }

    return _localArabicFoodFallback(cleanQuery);
  }

  /// OpenFoodFacts barcode lookup
  static Future<AiFoodResult?> lookupBarcode(String barcode) async {
    try {
      final uri = Uri.parse(
          'https://world.openfoodfacts.org/api/v0/product/${Uri.encodeComponent(barcode)}.json');
      final res = await http.get(uri).timeout(const Duration(seconds: 10));
      if (res.statusCode == 200) {
        final data = jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
        if (data['status'] == 1 && data['product'] != null) {
          final p = data['product'] as Map<String, dynamic>;
          final nutr = (p['nutriments'] as Map<String, dynamic>?) ?? {};
          final name = (p['product_name_ar'] ??
                  p['product_name'] ??
                  p['brands'] ??
                  'منتج $barcode')
              .toString();
          final cal = (nutr['energy-kcal_100g'] as num?)?.round() ??
              (nutr['energy-kcal'] as num?)?.round() ??
              0;
          final prot = (nutr['proteins_100g'] as num?)?.round() ?? 0;
          final carbs = (nutr['carbohydrates_100g'] as num?)?.round() ?? 0;
          final fat = (nutr['fat_100g'] as num?)?.round() ?? 0;
          return AiFoodResult(
            name: name,
            calories: cal,
            protein: prot,
            carbs: carbs,
            fat: fat,
            breakdown: 'القيم لكل 100غ من قاعدة بيانات OpenFoodFacts العالمية (باركود: $barcode).',
            fromInternet: true,
          );
        }
      }
    } catch (_) {}
    return null;
  }

  /// Free Arabic AI Coach chat via Pollinations with helpful fallback
  static Future<String> askCoach({
    required String prompt,
    required String contextSummary,
  }) async {
    try {
      final fullPrompt =
          'أنت مدرب لياقة وتغذية ذكي في تطبيق "برنامج رياضي صحي" (تصميم وتطوير م. هيثم طاهر حبيب). '
          'تحدث بالعربية الواضحة بأسلوب محفز وعملي ومختصر. '
          'معلومات المستخدم الحالية: $contextSummary. '
          'سؤال المستخدم: $prompt';
      final uri = Uri.parse(
          'https://text.pollinations.ai/${Uri.encodeComponent(fullPrompt)}');
      final res = await http.get(uri).timeout(const Duration(seconds: 15));
      if (res.statusCode == 200) {
        final text = utf8.decode(res.bodyBytes).trim();
        if (text.isNotEmpty) return text;
      }
    } catch (_) {}
    return _coachFallback(prompt, contextSummary);
  }

  static AiFoodResult _localArabicFoodFallback(String q) {
    final s = q.toLowerCase();
    final items = <Map<String, dynamic>>[
      {'keys': ['دجاج', 'صدر', 'chicken'], 'name': 'صدر دجاج مشوي', 'cal': 260, 'p': 42, 'c': 0, 'f': 6},
      {'keys': ['تمن', 'رز', 'rice', 'ارز'], 'name': 'رز/تمن مطبوخ (كوب)', 'cal': 210, 'p': 4, 'c': 45, 'f': 1},
      {'keys': ['بيض', 'egg', 'عجة'], 'name': 'بيض مسلوق/مقلي (حبتين)', 'cal': 160, 'p': 13, 'c': 1, 'f': 11},
      {'keys': ['سمك', 'مسكوف', 'fish'], 'name': 'سمك مشوي / مسكوف', 'cal': 340, 'p': 36, 'c': 2, 'f': 20},
      {'keys': ['تكة', 'كباب', 'شاورما', 'قص', 'لحم'], 'name': 'لحم مشوي / كباب عراقي', 'cal': 380, 'p': 30, 'c': 4, 'f': 26},
      {'keys': ['دولمة', 'dolma'], 'name': 'دولمة عراقية (صحن متوسط)', 'cal': 420, 'p': 14, 'c': 48, 'f': 18},
      {'keys': ['برياني', 'biryani'], 'name': 'برياني عراقي (صحن)', 'cal': 490, 'p': 22, 'c': 62, 'f': 16},
      {'keys': ['خبز', 'صمون', 'توست'], 'name': 'خبز / صمون عراقي', 'cal': 180, 'p': 6, 'c': 36, 'f': 1},
      {'keys': ['شوفان', 'oat'], 'name': 'شوفان بالماء أو الحليب', 'cal': 280, 'p': 12, 'c': 44, 'f': 6},
      {'keys': ['موز', 'banana'], 'name': 'موزة متوسطة', 'cal': 105, 'p': 1, 'c': 27, 'f': 0},
      {'keys': ['تفاح', 'apple'], 'name': 'تفاحة متوسطة', 'cal': 95, 'p': 0, 'c': 25, 'f': 0},
      {'keys': ['تونة', 'tuna'], 'name': 'علبة تونة بالماء', 'cal': 150, 'p': 32, 'c': 0, 'f': 2},
      {'keys': ['لبن', 'زبادي', 'yogurt'], 'name': 'لبن / زبادي', 'cal': 130, 'p': 11, 'c': 9, 'f': 5},
      {'keys': ['سلطة', 'خضار', 'salad'], 'name': 'سلطة خضار طازجة', 'cal': 75, 'p': 2, 'c': 12, 'f': 2},
      {'keys': ['فلافل', 'falafel'], 'name': 'فلافل (4 حبات)', 'cal': 260, 'p': 9, 'c': 28, 'f': 13},
      {'keys': ['تمر', 'dates'], 'name': 'تمر (3 حبات)', 'cal': 70, 'p': 1, 'c': 18, 'f': 0},
      {'keys': ['قهوة', 'شاي', 'نسكافيه'], 'name': 'مشروب ساخن خفيف', 'cal': 35, 'p': 1, 'c': 5, 'f': 1},
    ];

    int cal = 0, p = 0, c = 0, f = 0;
    final matched = <String>[];
    for (final it in items) {
      final keys = it['keys'] as List<String>;
      if (keys.any((k) => s.contains(k))) {
        cal += it['cal'] as int;
        p += it['p'] as int;
        c += it['c'] as int;
        f += it['f'] as int;
        matched.add('• ${it['name']}: ${it['cal']} سعرة (P:${it['p']}g C:${it['c']}g F:${it['f']}g)');
      }
    }

    if (matched.isEmpty) {
      return AiFoodResult(
        name: q,
        calories: 320,
        protein: 18,
        carbs: 34,
        fat: 12,
        breakdown: 'تقدير تقريبي محلي (تعذّر الوصول للإنترنت مؤقتاً): 320 سعرة.',
        fromInternet: false,
      );
    }

    return AiFoodResult(
      name: q,
      calories: cal,
      protein: p,
      carbs: c,
      fat: f,
      breakdown: 'تحليل محلي للأكلات العربية والعراقية:\n${matched.join('\n')}',
      fromInternet: false,
    );
  }

  static String _coachFallback(String prompt, String ctx) {
    if (prompt.contains('فطور')) {
      return 'إليك 3 خيارات فطور ممتازة:\n1. 3 بيضات + صمون أسمر + خيار وطماطم (~380 سعرة).\n2. شوفان بالحليب مع سكوب بروتين ونصف موزة (~400 سعرة).\n3. لبن يوناني مع توت وجوز (~250 سعرة).\n($ctx)';
    }
    if (prompt.contains('راجع') || prompt.contains('أسبوع')) {
      return 'مراجعة سريعة لأسبوعك:\nحافظ على ثبات السعرات اليومية وشرب الماء بانتظام، وحاول إتمام 4 تمارين على الأقل هذا الأسبوع. استمر يا بطل!\n($ctx)';
    }
    if (prompt.contains('تمرين') || prompt.contains('تمريني')) {
      return 'خطة تمرين مقترحة اليوم:\n• إحماء: 5 دقائق مشي سريع.\n• الجزء الرئيسي: 4 جولات سكوات (12)، 3 جولات ضغط (10)، 3 جولات تجديف (12).\n• ختام: 3 جولات بلانك (45 ثانية) + إطالة.';
    }
    return 'أهلاً بك في المساعد الذكي لتطبيق برنامج رياضي صحي! يبدو أن الاتصال بالإنترنت غير مستقر حالياً، لكن يمكنك استخدام جميع الميزات وسأساعدك فور عودة الاتصال.';
  }
}
