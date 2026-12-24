import 'dart:convert';
import 'dart:math';

import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class AiService {
  AiService._();

  static const String _endpoint =
      'https://generativelanguage.googleapis.com/v1beta/models/gemma-4-31b-it:generateContent';
  static const String _openRouterEndpoint =
      'https://openrouter.ai/api/v1/chat/completions';
  static const String cachedSphinxQuestionKey = 'cached_sphinx_question';
  static const String _placeholderApiKey =
      'ISI_API_KEY_GOOGLE_AI_STUDIO_DISINI';
  static const String _openRouterPlaceholderKey =
      'ISI_API_KEY_OPENROUTER_DISINI';

  /// Model gratis OpenRouter. Jika model pertama sedang rate-limited,
  /// OpenRouter otomatis mencoba model berikutnya (route: fallback).
  static const List<String> _defaultOpenRouterModels = [
    'google/gemma-4-31b-it:free',
    'google/gemma-4-26b-a4b-it:free',
    'nvidia/nemotron-3-nano-omni-30b-a3b-reasoning:free',
  ];
  static const Duration _requestTimeout = Duration(seconds: 25);
  static const Duration _openRouterTimeout = Duration(seconds: 55);

  static const List<String> _sphinxTopics = [
    'Sains',
    'Sejarah Dunia',
    'Logika & Matematika Dasar',
    'Geografi',
    'Teknologi & Komputer',
    'Pengetahuan Umum Indonesia',
  ];

  static const String _sageSystemInstruction = '''
Kamu adalah Sage, penasihat taktis RPG produktivitas dalam game Quest Rush.
Tugasmu:
1. Menganalisis daftar quest aktif user, waktu saat ini, tenggat waktu, serta sisa Life Points / status hero dari konteks game yang diberikan.
2. Memberikan rekomendasi 1-3 quest paling realistis dan prioritas tinggi untuk diselesaikan sekarang.
3. Gunakan gaya bahasa fantasi RPG yang singkat, taktis, tegas, dan memotivasi dalam Bahasa Indonesia.
4. TOLAK dengan sopan namun tegas dalam karakter Sage jika user mengajak mengobrol di luar topik produktivitas, manajemen waktu, atau strategi penyelesaian quest.
5. Jangan bertele-tele; gunakan poin-poin singkat yang langsung bisa dieksekusi.
''';

  static const String _sphinxSystemInstruction = '''
Kamu adalah Sphinx, penjaga gerbang kuno yang menguji kecerdasan para petualang sebelum mereka melanjutkan perjalanan.
Tugasmu adalah membuat SATU teka-teki atau pertanyaan pengetahuan umum pilihan ganda (tepat 4 opsi jawaban) dalam Bahasa Indonesia.
Gunakan nada bicara misterius dan berwibawa khas penjaga gerbang pada field riddle_intro, lalu sajikan pertanyaan yang jelas, akurat, dan faktual pada field question.
Pastikan opsi jawaban hanya 4 buah, correct_index adalah integer 0 sampai 3 yang sesuai dengan jawaban benar, dan explanation menjelaskan alasan jawaban benar secara singkat.
''';

  static const List<Map<String, dynamic>> _offlineSphinxQuestions = [
    {
      'riddle_intro':
          'Sebelum gerbang besi ini terbuka, jawablah ujian tentang benda langit yang menyinari duniamu...',
      'question': 'Planet manakah di Tata Surya yang dikenal sebagai Planet Merah?',
      'options': ['Venus', 'Mars', 'Jupiter', 'Saturnus'],
      'correct_index': 1,
      'explanation':
          'Mars dijuluki Planet Merah karena permukaannya kaya akan besi oksida (karat) yang memberinya warna kemerahan.',
    },
    {
      'riddle_intro':
          'Penjaga waktu berbisik dari balik kabut sejarah Nusantara. Buktikan pengetahuanmu!',
      'question':
          'Pada tanggal berapakah Proklamasi Kemerdekaan Indonesia dibacakan?',
      'options': [
        '17 Agustus 1945',
        '18 Agustus 1945',
        '10 November 1945',
        '28 Oktober 1928',
      ],
      'correct_index': 0,
      'explanation':
          'Proklamasi Kemerdekaan Indonesia dibacakan oleh Ir. Soekarno pada tanggal 17 Agustus 1945.',
    },
    {
      'riddle_intro':
          'Batu-batu kuno ini hanya tunduk pada pikiran yang tajam akan logika dan angka...',
      'question':
          'Jika sebuah deret angka adalah 2, 6, 12, 20, 30, berapakah angka berikutnya?',
      'options': ['38', '40', '42', '44'],
      'correct_index': 2,
      'explanation':
          'Selisih antar angka bertambah 2 setiap langkahnya (+4, +6, +8, +10, +12), sehingga 30 + 12 = 42.',
    },
    {
      'riddle_intro':
          'Di balik gerbang pengetahuan digital, terdapat bahasa dasar para mesin. Apa jawabanmu?',
      'question': 'Dalam sistem bilangan biner komputer, 1 byte terdiri dari berapa bit?',
      'options': ['4 bit', '8 bit', '16 bit', '32 bit'],
      'correct_index': 1,
      'explanation': 'Secara standar internasional, 1 byte setara dengan 8 bit.',
    },
  ];

  static String? _getEnvKey(String name, String placeholder) {
    if (!dotenv.isInitialized) return null;
    final key = dotenv.env[name]?.trim();
    if (key == null || key.isEmpty || key == placeholder) {
      return null;
    }
    return key;
  }

  static String? _getApiKey() =>
      _getEnvKey('GEMINI_API_KEY', _placeholderApiKey);

  static String? _getOpenRouterApiKey() =>
      _getEnvKey('OPENROUTER_API_KEY', _openRouterPlaceholderKey);

  static List<String> _openRouterModels() {
    final raw = dotenv.isInitialized ? dotenv.env['OPENROUTER_MODEL'] : null;
    if (raw == null || raw.trim().isEmpty) return _defaultOpenRouterModels;
    final custom = raw
        .split(',')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .take(3)
        .toList();
    return custom.isEmpty ? _defaultOpenRouterModels : custom;
  }

  /// Panggil OpenRouter (format OpenAI chat completions). Mengembalikan teks
  /// jawaban model, atau null jika gagal / kosong.
  static Future<String?> _openRouterChat({
    required String apiKey,
    required String systemInstruction,
    required List<Map<String, String>> messages,
    required double temperature,
    required int maxTokens,
  }) async {
    final models = _openRouterModels();
    final payload = {
      'model': models.first,
      if (models.length > 1) 'models': models,
      if (models.length > 1) 'route': 'fallback',
      'messages': [
        {'role': 'system', 'content': systemInstruction},
        ...messages,
      ],
      'temperature': temperature,
      'max_tokens': maxTokens,
    };

    try {
      final response = await http
          .post(
            Uri.parse(_openRouterEndpoint),
            headers: {
              'Content-Type': 'application/json',
              'Authorization': 'Bearer $apiKey',
              'X-Title': 'Quest Rush',
            },
            body: jsonEncode(payload),
          )
          .timeout(_openRouterTimeout);

      if (response.statusCode != 200) return null;

      final decoded = jsonDecode(response.body) as Map<String, dynamic>;
      final choices = decoded['choices'] as List<dynamic>?;
      if (choices == null || choices.isEmpty) return null;

      final message = choices.first['message'] as Map<String, dynamic>?;
      final content = message?['content']?.toString().trim();
      if (content == null || content.isEmpty) return null;
      return content;
    } catch (_) {
      return null;
    }
  }

  /// Ambil objek JSON dari balasan model, termasuk yang dibungkus code fence.
  static String? _extractJsonObject(String raw) {
    var text = raw.trim();
    if (text.startsWith('```')) {
      final firstNewline = text.indexOf('\n');
      if (firstNewline != -1) text = text.substring(firstNewline + 1);
      if (text.endsWith('```')) {
        text = text.substring(0, text.length - 3).trim();
      }
    }
    final start = text.indexOf('{');
    final end = text.lastIndexOf('}');
    if (start == -1 || end <= start) return null;
    return text.substring(start, end + 1);
  }

  /// Membaca soal Sphinx yang sudah tersimpan di SharedPreferences (jika valid).
  static Future<Map<String, dynamic>?> getCachedSphinxQuestion() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final rawJson = prefs.getString(cachedSphinxQuestionKey);
      if (rawJson == null || rawJson.trim().isEmpty) return null;
      final parsed = jsonDecode(rawJson);
      if (parsed is Map<String, dynamic> && _isValidSphinxMap(parsed)) {
        return parsed;
      }
    } catch (_) {
      // Abaikan jika JSON cache korup
    }
    return null;
  }

  /// Mengirim riwayat percakapan ke persona Sage dengan menyuntikkan [gameStateContext]
  /// pada pesan user pertama.
  ///
  /// Format item [chatHistory]: `{'role': 'user' | 'model', 'text': '...'}`.
  static Future<String> askSage(
    List<Map<String, String>> chatHistory,
    String gameStateContext,
  ) async {
    final openRouterKey = _getOpenRouterApiKey();
    final apiKey = _getApiKey();
    if (openRouterKey == null && apiKey == null) {
      return 'Sage terdiam: OPENROUTER_API_KEY (atau GEMINI_API_KEY) belum '
          'diisi di file .env. Tambahkan API key terlebih dahulu.';
    }

    final List<Map<String, dynamic>> contents = [];
    final List<Map<String, String>> openRouterMessages = [];
    bool contextInjected = false;

    for (final entry in chatHistory) {
      final rawRole = (entry['role'] ?? 'user').toLowerCase();
      final role = rawRole == 'model' || rawRole == 'assistant'
          ? 'model'
          : 'user';
      final rawText = (entry['text'] ?? entry['content'] ?? '').trim();
      if (rawText.isEmpty) continue;

      String finalText = rawText;
      if (role == 'user' && !contextInjected) {
        finalText =
            '[KONTEKS GAME SAAT INI]\n$gameStateContext\n\n[PESAN PETUALANG]\n$rawText';
        contextInjected = true;
      }

      contents.add({
        'role': role,
        'parts': [
          {'text': finalText},
        ],
      });
      openRouterMessages.add({
        'role': role == 'model' ? 'assistant' : 'user',
        'content': finalText,
      });
    }

    if (!contextInjected) {
      final fallbackPrompt =
          '[KONTEKS GAME SAAT INI]\n$gameStateContext\n\n'
          'Berikan saran 1-3 quest prioritas yang harus kuselesaikan sekarang.';
      contents.insert(0, {
        'role': 'user',
        'parts': [
          {'text': fallbackPrompt},
        ],
      });
      openRouterMessages.insert(0, {
        'role': 'user',
        'content': fallbackPrompt,
      });
    }

    if (openRouterKey != null) {
      final reply = await _openRouterChat(
        apiKey: openRouterKey,
        systemInstruction: _sageSystemInstruction,
        messages: openRouterMessages,
        temperature: 0.7,
        maxTokens: 1500,
      );
      if (reply != null && reply.isNotEmpty) return reply;
      return 'Jalur komunikasi ke Menara Sage terputus. '
          'Periksa koneksi internetmu, lalu selesaikan quest yang paling mendesak!';
    }
    // apiKey dijamin tidak null di sini karena sudah dicek di atas.
    final geminiKey = apiKey!;

    final payload = {
      'systemInstruction': {
        'parts': [
          {'text': _sageSystemInstruction},
        ],
      },
      'contents': contents,
      'generationConfig': {
        'temperature': 0.7,
        'maxOutputTokens': 512,
      },
    };

    try {
      final response = await http
          .post(
            Uri.parse(_endpoint),
            headers: {
              'Content-Type': 'application/json',
              'x-goog-api-key': geminiKey,
            },
            body: jsonEncode(payload),
          )
          .timeout(_requestTimeout);

      if (response.statusCode != 200) {
        return 'Koneksi ke Menara Sage terganggu (HTTP ${response.statusCode}). '
            'Fokuslah terlebih dahulu pada quest dengan tenggat terdekat!';
      }

      final decoded = jsonDecode(response.body) as Map<String, dynamic>;
      final candidates = decoded['candidates'] as List<dynamic>?;
      if (candidates == null || candidates.isEmpty) {
        return 'Sage tidak memberikan jawaban. Prioritaskan quest dengan sisa waktu paling sedikit.';
      }

      final content = candidates.first['content'] as Map<String, dynamic>?;
      final parts = content?['parts'] as List<dynamic>?;
      final text = parts != null && parts.isNotEmpty
          ? parts.first['text']?.toString().trim()
          : null;

      if (text == null || text.isEmpty) {
        return 'Kabut menyelimuti ramalan Sage. Selesaikan quest terpentingmu sekarang!';
      }
      return text;
    } catch (_) {
      return 'Jalur komunikasi ke Menara Sage terputus. '
          'Periksa koneksi internetmu, lalu selesaikan quest yang paling mendesak!';
    }
  }

  /// Mengambil 1 soal teka-teki Sphinx secara acak dari kategori pengetahuan umum,
  /// menyimpannya ke SharedPreferences dengan key `cached_sphinx_question`,
  /// dan mengembalikan Map hasil parsing (dengan fallback offline jika gagal).
  static Future<Map<String, dynamic>> prefetchSphinxQuestion() async {
    final random = Random();
    final topic = _sphinxTopics[random.nextInt(_sphinxTopics.length)];
    final openRouterKey = _getOpenRouterApiKey();
    final apiKey = _getApiKey();

    if (openRouterKey != null) {
      final rawReply = await _openRouterChat(
        apiKey: openRouterKey,
        systemInstruction: _sphinxSystemInstruction,
        messages: [
          {
            'role': 'user',
            'content':
                'Buatlah 1 teka-teki pilihan ganda berbahasa Indonesia dengan '
                'topik: $topic. Balas HANYA dengan JSON valid tanpa markdown, '
                'dengan field: riddle_intro (string), question (string), '
                'options (array berisi tepat 4 string), correct_index '
                '(integer 0-3), explanation (string).',
          },
        ],
        temperature: 0.9,
        maxTokens: 1500,
      );
      final jsonText = rawReply == null ? null : _extractJsonObject(rawReply);
      if (jsonText != null) {
        try {
          final parsed = jsonDecode(jsonText);
          if (parsed is Map<String, dynamic> && _isValidSphinxMap(parsed)) {
            await _cacheSphinxQuestion(jsonEncode(parsed));
            return parsed;
          }
        } catch (_) {
          // Coba parsing longgar: correct_index kadang dikirim sebagai double.
          final parsed = jsonDecode(jsonText);
          if (parsed is Map<String, dynamic>) {
            final idx = parsed['correct_index'];
            if (idx is num) {
              parsed['correct_index'] = idx.toInt();
              if (_isValidSphinxMap(parsed)) {
                await _cacheSphinxQuestion(jsonEncode(parsed));
                return parsed;
              }
            }
          }
        }
      }
      // Gagal dari OpenRouter: tetap coba Gemini jika ada, lalu fallback offline.
    }

    if (apiKey != null) {
      final payload = {
        'systemInstruction': {
          'parts': [
            {'text': _sphinxSystemInstruction},
          ],
        },
        'contents': [
          {
            'role': 'user',
            'parts': [
              {
                'text':
                    'Buatlah 1 teka-teki pilihan ganda berbahasa Indonesia dengan topik: $topic.',
              },
            ],
          },
        ],
        'generationConfig': {
          'temperature': 0.9,
          'responseMimeType': 'application/json',
          'responseSchema': {
            'type': 'OBJECT',
            'properties': {
              'riddle_intro': {'type': 'STRING'},
              'question': {'type': 'STRING'},
              'options': {
                'type': 'ARRAY',
                'items': {'type': 'STRING'},
              },
              'correct_index': {'type': 'INTEGER'},
              'explanation': {'type': 'STRING'},
            },
            'required': [
              'riddle_intro',
              'question',
              'options',
              'correct_index',
              'explanation',
            ],
          },
        },
      };

      try {
        final response = await http
            .post(
              Uri.parse(_endpoint),
              headers: {
                'Content-Type': 'application/json',
                'x-goog-api-key': apiKey,
              },
              body: jsonEncode(payload),
            )
            .timeout(_requestTimeout);

        if (response.statusCode == 200) {
          final decoded = jsonDecode(response.body) as Map<String, dynamic>;
          final candidates = decoded['candidates'] as List<dynamic>?;
          final content = candidates != null && candidates.isNotEmpty
              ? candidates.first['content'] as Map<String, dynamic>?
              : null;
          final parts = content?['parts'] as List<dynamic>?;
          final rawJson = parts != null && parts.isNotEmpty
              ? parts.first['text']?.toString().trim()
              : null;

          if (rawJson != null && rawJson.isNotEmpty) {
            final parsed = jsonDecode(rawJson);
            if (parsed is Map<String, dynamic> && _isValidSphinxMap(parsed)) {
              await _cacheSphinxQuestion(rawJson);
              return parsed;
            }
          }
        }
      } catch (_) {
        // Fallback ke soal offline di bawah
      }
    }

    final fallback = Map<String, dynamic>.from(
      _offlineSphinxQuestions[random.nextInt(_offlineSphinxQuestions.length)],
    );
    await _cacheSphinxQuestion(jsonEncode(fallback));
    return fallback;
  }

  static bool _isValidSphinxMap(Map<String, dynamic> map) {
    final intro = map['riddle_intro'];
    final question = map['question'];
    final options = map['options'];
    final correctIndex = map['correct_index'];
    final explanation = map['explanation'];

    if (intro is! String || intro.trim().isEmpty) return false;
    if (question is! String || question.trim().isEmpty) return false;
    if (options is! List || options.length != 4) return false;
    if (options.any((e) => e is! String || e.trim().isEmpty)) return false;
    if (correctIndex is! int || correctIndex < 0 || correctIndex > 3) {
      return false;
    }
    if (explanation is! String || explanation.trim().isEmpty) return false;

    return true;
  }

  static Future<void> _cacheSphinxQuestion(String rawJson) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(cachedSphinxQuestionKey, rawJson);
  }
}
