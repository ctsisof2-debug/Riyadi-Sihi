import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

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
  static const String _envGeminiKey = String.fromEnvironment('GEMINI_API_KEY');
  static const String _prefsGeminiKey = 'gemini_api_key';

  static Future<String> _getGeminiKey() async {
    if (_envGeminiKey.trim().isNotEmpty) return _envGeminiKey.trim();
    try {
      final prefs = await SharedPreferences.getInstance();
      return (prefs.getString(_prefsGeminiKey) ?? '').trim();
    } catch (_) {
      return '';
    }
  }

  /// Strips markdown asterisks, stray backticks, and extra formatting.
  static String _cleanArabicText(String input) {
    return input
        .replaceAll('**', '')
        .replaceAll('*', '• ')
        .replaceAll('```', '')
        .replaceAll('#', '')
        .replaceAll(RegExp(r'\n{3,}'), '\n\n')
        .trim();
  }

  /// Sanity check: prevent astronomically impossible calories for a given gram amount.
  static AiFoodResult _validateAndClamp(AiFoodResult r, String originalQuery) {
    int cal = r.calories.clamp(0, 3500);
    int p = r.protein.clamp(0, 250);
    int c = r.carbs.clamp(0, 450);
    int f = r.fat.clamp(0, 200);

    // Detect explicit gram amount in the user query (e.g. "250 غرام" or "250g" or "250 غم")
    final gramMatch = RegExp(r'(\d{2,4})\s*(?:غ|غم|غرام|جرام|g|gr|gram)', caseSensitive: false)
        .firstMatch(originalQuery);
    if (gramMatch != null) {
      final grams = int.tryParse(gramMatch.group(1) ?? '') ?? 0;
      if (grams >= 10 && grams <= 2000) {
        final maxRealisticCal = (grams * 9.0).round(); // Pure fat ceiling
        if (cal > maxRealisticCal) {
          final ratio = maxRealisticCal / (cal == 0 ? 1 : cal);
          cal = maxRealisticCal;
          p = (p * ratio).round();
          c = (c * ratio).round();
          f = (f * ratio).round();
        }
      }
    }

    // Reconcile if calories are zero while macros exist
    final macroCal = (p * 4) + (c * 4) + (f * 9);
    if (cal == 0 && macroCal > 0) cal = macroCal;

    return AiFoodResult(
      name: _cleanArabicText(r.name),
      calories: cal,
      protein: p,
      carbs: c,
      fat: f,
      breakdown: _cleanArabicText(r.breakdown),
      fromInternet: r.fromInternet,
    );
  }

  static Future<String?> _callGemini(String prompt) async {
    final key = await _getGeminiKey();
    if (key.isEmpty) return null;
    try {
      final uri = Uri.parse(
        'https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent?key=$key',
      );
      final res = await http
          .post(
            uri,
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode({
              'contents': [
                {
                  'parts': [
                    {'text': prompt}
                  ]
                }
              ],
              'generationConfig': {
                'temperature': 0.2,
                'maxOutputTokens': 700,
              }
            }),
          )
          .timeout(const Duration(seconds: 15));
      if (res.statusCode == 200) {
        final data = jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
        final candidates = data['candidates'] as List?;
        if (candidates != null && candidates.isNotEmpty) {
          final text = candidates.first['content']?['parts']?.first?['text']?.toString();
          if (text != null && text.trim().isNotEmpty) return text.trim();
        }
      }
    } catch (_) {}
    return null;
  }

  static Future<String?> _callPollinations(String prompt, {bool jsonMode = false}) async {
    try {
      final suffix = jsonMode ? '?json=true' : '';
      final uri = Uri.parse(
        'https://text.pollinations.ai/${Uri.encodeComponent(prompt)}$suffix',
      );
      final res = await http.get(uri).timeout(const Duration(seconds: 14));
      if (res.statusCode == 200) {
        final text = utf8.decode(res.bodyBytes).trim();
        if (text.isNotEmpty) return text;
      }
    } catch (_) {}
    return null;
  }

  /// Clinical nutritionist calorie & macro analysis across all Arabic dialects & global foods.
  static Future<AiFoodResult> analyzeMealOnline(String query) async {
    final cleanQuery = query.trim();
    if (cleanQuery.isEmpty) {
      return const AiFoodResult(
        name: 'وجبة',
        calories: 0,
        protein: 0,
        carbs: 0,
        fat: 0,
        breakdown: 'يرجى كتابة اسم الوجبة والكمية أولاً.',
        fromInternet: false,
      );
    }

    final prompt = '''
أنت أخصائي تغذية سريري معتمد تتقن جميع اللهجات العربية (العراقية، الخليجية، الشامية، المصرية، المغاربية) واللغات العالمية.
استخدم القيم المرجعية الدقيقة (مثل: تمن/عيش/رز مطبوخ ≈ 130 سعرة لكل 100 غرام، مرقة فاصوليا ≈ 100 سعرة لكل 100 غرام، صدر دجاج مشوي ≈ 165 سعرة لكل 100 غرام).
أرجع JSON فقط دون أي نص إضافي أو علامات تنسيق:
{"name":"اسم الوجبة بالعربية","calories":رقم_صحيح,"protein":رقم_صحيح,"carbs":رقم_صحيح,"fat":رقم_صحيح,"breakdown":"تفاصيل كل مكون وسعراته باللغة العربية الواضحة فقط دون أي كلمات أجنبية"}
الوجبة: $cleanQuery
''';

    final raw = await _callGemini(prompt) ?? await _callPollinations(prompt, jsonMode: true);
    if (raw != null) {
      try {
        final start = raw.indexOf('{');
        final end = raw.lastIndexOf('}');
        if (start != -1 && end > start) {
          final data = jsonDecode(raw.substring(start, end + 1)) as Map<String, dynamic>;
          final cal = (data['calories'] as num?)?.round() ?? 0;
          if (cal > 0) {
            return _validateAndClamp(
              AiFoodResult(
                name: (data['name'] ?? cleanQuery).toString(),
                calories: cal,
                protein: (data['protein'] as num?)?.round() ?? 0,
                carbs: (data['carbs'] as num?)?.round() ?? 0,
                fat: (data['fat'] as num?)?.round() ?? 0,
                breakdown: (data['breakdown'] ?? 'تم التحليل الغذائي الدقيق باللغة العربية.').toString(),
                fromInternet: true,
              ),
              cleanQuery,
            );
          }
        }
      } catch (_) {}
    }

    return _validateAndClamp(_localArabicFoodFallback(cleanQuery), cleanQuery);
  }

  /// OpenFoodFacts barcode lookup.
  static Future<AiFoodResult?> lookupBarcode(String barcode) async {
    try {
      final uri = Uri.parse(
        'https://world.openfoodfacts.org/api/v0/product/${Uri.encodeComponent(barcode)}.json',
      );
      final res = await http.get(uri).timeout(const Duration(seconds: 10));
      if (res.statusCode == 200) {
        final data = jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
        if (data['status'] == 1 && data['product'] != null) {
          final p = data['product'] as Map<String, dynamic>;
          final nutr = (p['nutriments'] as Map<String, dynamic>?) ?? {};
          final name = (p['product_name_ar'] ??
                  p['product_name'] ??
                  p['brands'] ??
                  'منتج رقم $barcode')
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
            breakdown: 'القيم لكل 100 غرام من قاعدة بيانات المنتجات العالمية (باركود: $barcode).',
            fromInternet: true,
          );
        }
      }
    } catch (_) {}
    return null;
  }

  /// AI Coach strictly in clean Modern Standard Arabic, no markdown asterisks, no mixed languages.
  static Future<String> askCoach({
    required String prompt,
    required String contextSummary,
  }) async {
    final fullPrompt = '''
أنت مدرب لياقة وأخصائي تغذية سريري معتمد في تطبيق "برنامج رياضي صحي" (تصميم وتطوير م. هيثم طاهر حبيب).
تعليمات صارمة:
1. تحدث باللغة العربية الفصحى السلسة والواضحة فقط.
2. يُمنع منعاً باتاً خلط أي كلمات إنجليزية أو إسبانية أو لغات أخرى داخل النص.
3. يُمنع استخدام رموز النجمات أو علامات التنسيق المبعثرة؛ اكتب فقرات ونقاطاً نظيفة ومرتبة تبعث على الثقة والاحترافية.
4. اعتمد في نصيحتك على بيانات المستخدم الحقيقية التالية: $contextSummary.
سؤال المستخدم: $prompt
''';

    final live = await _callGemini(fullPrompt) ?? await _callPollinations(fullPrompt);
    if (live != null && live.trim().isNotEmpty) {
      return _cleanArabicText(live);
    }
    return _coachFallback(prompt, contextSummary);
  }

  static AiFoodResult _localArabicFoodFallback(String q) {
    final s = q.toLowerCase();
    // Extract multiplier if user writes grams like "200 غرام"
    double scale = 1.0;
    final gramMatch = RegExp(r'(\d{2,4})\s*(?:غ|غم|غرام|جرام|g|gr|gram)', caseSensitive: false).firstMatch(s);
    if (gramMatch != null) {
      final grams = int.tryParse(gramMatch.group(1) ?? '') ?? 100;
      if (grams >= 10 && grams <= 1500) scale = grams / 100.0;
    }

    // Per 100g clinical reference values across Arabic dialects
    final items = <Map<String, dynamic>>[
      {'keys': ['تمن', 'رز', 'عيش', 'أرز', 'ارز', 'rice'], 'name': 'أرز / تمن مطبوخ', 'cal': 130, 'p': 3, 'c': 28, 'f': 0},
      {'keys': ['مرقة فاصوليا', 'فاصوليا', 'مرق فاصوليا'], 'name': 'مرقة فاصوليا', 'cal': 100, 'p': 6, 'c': 14, 'f': 2},
      {'keys': ['صدر دجاج', 'دجاج مشوي', 'دجاج', 'chicken'], 'name': 'صدر دجاج مشوي', 'cal': 165, 'p': 31, 'c': 0, 'f': 4},
      {'keys': ['بيض', 'egg', 'عجة'], 'name': 'بيض مسلوق', 'cal': 155, 'p': 13, 'c': 1, 'f': 11},
      {'keys': ['سمك', 'مسكوف', 'fish'], 'name': 'سمك مشوي', 'cal': 195, 'p': 24, 'c': 0, 'f': 10},
      {'keys': ['كباب', 'تكة', 'شاورما', 'قص', 'لحم'], 'name': 'لحم مشوي / كباب', 'cal': 250, 'p': 26, 'c': 2, 'f': 15},
      {'keys': ['دولمة', 'محشي', 'dolma'], 'name': 'دولمة / محشي', 'cal': 185, 'p': 6, 'c': 22, 'f': 8},
      {'keys': ['برياني', 'كبسة', 'مقلوبة', 'biryani'], 'name': 'برياني / أرز متبل', 'cal': 190, 'p': 9, 'c': 26, 'f': 6},
      {'keys': ['خبز', 'صمون', 'توست'], 'name': 'خبز / صمون', 'cal': 265, 'p': 9, 'c': 52, 'f': 2},
      {'keys': ['شوفان', 'oat'], 'name': 'شوفان', 'cal': 150, 'p': 5, 'c': 26, 'f': 3},
      {'keys': ['موز', 'banana'], 'name': 'موز', 'cal': 89, 'p': 1, 'c': 23, 'f': 0},
      {'keys': ['تفاح', 'apple'], 'name': 'تفاح', 'cal': 52, 'p': 0, 'c': 14, 'f': 0},
      {'keys': ['تونة', 'tuna'], 'name': 'تونة بالماء', 'cal': 116, 'p': 26, 'c': 0, 'f': 1},
      {'keys': ['لبن', 'زبادي', 'روبة', 'yogurt'], 'name': 'لبن / زبادي', 'cal': 63, 'p': 5, 'c': 5, 'f': 3},
      {'keys': ['سلطة', 'خضار', 'زلاطة', 'salad'], 'name': 'سلطة خضار', 'cal': 40, 'p': 1, 'c': 7, 'f': 1},
      {'keys': ['فلافل', 'falafel'], 'name': 'فلافل', 'cal': 330, 'p': 13, 'c': 32, 'f': 18},
      {'keys': ['تمر', 'dates'], 'name': 'تمر', 'cal': 277, 'p': 2, 'c': 75, 'f': 0},
      {'keys': ['حمص', 'فول'], 'name': 'حمص / فول مطبوخ', 'cal': 140, 'p': 8, 'c': 21, 'f': 3},
      {'keys': ['قهوة', 'شاي', 'نسكافيه'], 'name': 'مشروب ساخن خفيف', 'cal': 20, 'p': 1, 'c': 3, 'f': 1},
    ];

    int cal = 0, p = 0, c = 0, f = 0;
    final matched = <String>[];
    for (final it in items) {
      final keys = it['keys'] as List<String>;
      if (keys.any((k) => s.contains(k))) {
        final ic = ((it['cal'] as int) * scale).round();
        final ip = ((it['p'] as int) * scale).round();
        final icb = ((it['c'] as int) * scale).round();
        final ift = ((it['f'] as int) * scale).round();
        cal += ic;
        p += ip;
        c += icb;
        f += ift;
        matched.add('• ${it['name']}: \u200F$ic\u200F سعرة (بروتين \u200F$ip\u200F غ، كربوهيدرات \u200F$icb\u200F غ، دهون \u200F$ift\u200F غ)');
      }
    }

    if (matched.isEmpty) {
      final estCal = (160 * scale).round().clamp(50, 900);
      return AiFoodResult(
        name: q,
        calories: estCal,
        protein: (estCal * 0.25 / 4).round(),
        carbs: (estCal * 0.45 / 4).round(),
        fat: (estCal * 0.30 / 9).round(),
        breakdown: 'تقدير غذائي مرجعي باللغة العربية بناءً على الكمية المدخلة.',
        fromInternet: false,
      );
    }

    return AiFoodResult(
      name: q,
      calories: cal,
      protein: p,
      carbs: c,
      fat: f,
      breakdown: 'تحليل غذائي مرجعي باللغة العربية:\n${matched.join('\n')}',
      fromInternet: false,
    );
  }

  static String _coachFallback(String prompt, String ctx) {
    if (prompt.contains('فطور')) {
      return 'إليك ثلاثة خيارات فطور متوازنة ومناسبة لهدفك:\n'
          '• ثلاث بيضات مسلوقة مع خبز أسمر وخيار وطماطم (نحو 360 سعرة و24 غرام بروتين).\n'
          '• شوفان بالحليب مع نصف موزة وملعقة صغيرة من العسل (نحو 340 سعرة).\n'
          '• لبن زبادي مع قليل من الجوز وحبات التمر (نحو 260 سعرة).\n\n'
          'بياناتك الحالية: $ctx';
    }
    if (prompt.contains('راجع') || prompt.contains('أسبوع') || prompt.contains('تحليل')) {
      return 'مراجعة عملية لتقدمك:\n'
          '• حافظ على ثبات السعرات اليومية قريباً من هدفك المحدد.\n'
          '• احرص على تغطية احتياجك اليومي من البروتين لدعم الكتلة العضلية.\n'
          '• التزم بشرب الماء بانتظام وأداء أربعة تمارين أسبوعياً على الأقل.\n\n'
          'ملخص بياناتك الحالية: $ctx';
    }
    if (prompt.contains('تمرين') || prompt.contains('تمريني') || prompt.contains('جيم')) {
      return 'خطة تمرين عملية ومناسبة ليومك:\n'
          '• الإحماء: خمس دقائق من المشي السريع وتحريك المفاصل.\n'
          '• الجزء الأساسي: أربع جولات من القرفصاء (12 تكراراً)، ثلاث جولات من الضغط (10 تكرارات)، وثلاث جولات من السحب (12 تكراراً).\n'
          '• الختام: ثلاث جولات من تمرين الثبات للبطن لمدة 45 ثانية مع تمارين إطالة خفيفة.';
    }
    return 'أهلاً بك في المساعد الذكي لتطبيق برنامج رياضي صحي.\n'
        'بناءً على بياناتك الحالية ($ctx)، أنصحك بالتركيز على وجبة غنية بالبروتين مع شرب كوبين من الماء وتنظيم وقت راحتك بعد التمرين. '
        'يمكنك سؤالي عن خطة فطور أو عشاء أو برنامج تمرين مناسب لهدفك.';
  }
}
