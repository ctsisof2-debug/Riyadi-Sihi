import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:audio_session/audio_session.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:just_audio/just_audio.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AudioTrackItem {
  final String id;
  final String title;
  final String source; // local path or url
  final String playlist; // 'حديد' | 'كارديو'
  final bool isOfflineFile;
  final String? format;

  const AudioTrackItem({
    required this.id,
    required this.title,
    required this.source,
    required this.playlist,
    this.isOfflineFile = true,
    this.format,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'source': source,
        'playlist': playlist,
        'isOfflineFile': isOfflineFile,
        'format': format,
      };

  factory AudioTrackItem.fromJson(Map<String, dynamic> j) => AudioTrackItem(
        id: j['id']?.toString() ?? DateTime.now().microsecondsSinceEpoch.toString(),
        title: j['title']?.toString() ?? 'مقطع صوتي',
        source: j['source']?.toString() ?? '',
        playlist: j['playlist']?.toString() ?? 'حديد',
        isOfflineFile: j['isOfflineFile'] ?? true,
        format: j['format']?.toString(),
      );
}

class AudioStudioService extends ChangeNotifier {
  static final AudioStudioService instance = AudioStudioService._();
  AudioStudioService._();

  final AudioPlayer player = AudioPlayer();
  List<AudioTrackItem> tracks = [];
  AudioTrackItem? currentTrack;
  bool isPlaying = false;
  Duration position = Duration.zero;
  Duration duration = Duration.zero;
  bool isDownloading = false;
  double downloadProgress = 0.0;
  String? lastError;
  bool _initialized = false;

  static const String playlistStrength = 'تمرين الحديد';
  static const String playlistCardio = 'الكارديو والجري';
  static const String _storageKey = 'gym_audio_tracks_v1';

  Future<void> init() async {
    if (_initialized) return;
    _initialized = true;
    try {
      final session = await AudioSession.instance;
      await session.configure(const AudioSessionConfiguration.music());
    } catch (_) {}

    player.playerStateStream.listen((state) {
      isPlaying = state.playing;
      if (state.processingState == ProcessingState.completed) {
        playNext();
      }
      notifyListeners();
    });
    player.positionStream.listen((p) {
      position = p;
      notifyListeners();
    });
    player.durationStream.listen((d) {
      duration = d ?? Duration.zero;
      notifyListeners();
    });

    await _loadTracks();
  }

  Future<void> _loadTracks() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_storageKey);
    if (raw != null && raw.isNotEmpty) {
      try {
        final decoded = jsonDecode(raw) as List;
        tracks = decoded
            .map((e) => AudioTrackItem.fromJson(Map<String, dynamic>.from(e)))
            .toList();
      } catch (_) {
        tracks = [];
      }
    }
    notifyListeners();
  }

  Future<void> _saveTracks() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _storageKey,
      jsonEncode(tracks.map((e) => e.toJson()).toList()),
    );
  }

  List<AudioTrackItem> tracksForPlaylist(String playlist) {
    return tracks.where((t) => t.playlist == playlist).toList();
  }

  Future<int> importAudioFiles({required String playlist}) async {
    lastError = null;
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: const ['mp3', 'wav', 'aac', 'flac', 'm4a'],
        allowMultiple: true,
      );
      if (result == null || result.files.isEmpty) return 0;

      final dir = await getApplicationDocumentsDirectory();
      final audioDir = Directory('${dir.path}/gym_audio');
      if (!await audioDir.exists()) {
        await audioDir.create(recursive: true);
      }

      int added = 0;
      for (final f in result.files) {
        final path = f.path;
        if (path == null) continue;
        final ext = (f.extension ?? 'mp3').toLowerCase();
        final fileName = '${DateTime.now().microsecondsSinceEpoch}_$added.$ext';
        final dest = '${audioDir.path}/$fileName';
        await File(path).copy(dest);
        final cleanTitle = f.name.replaceAll(RegExp(r'\.[^.]+$'), '');
        tracks.insert(
          0,
          AudioTrackItem(
            id: DateTime.now().microsecondsSinceEpoch.toString(),
            title: cleanTitle.isEmpty ? 'مقطع صوتي' : cleanTitle,
            source: dest,
            playlist: playlist,
            isOfflineFile: true,
            format: ext.toUpperCase(),
          ),
        );
        added++;
      }
      await _saveTracks();
      notifyListeners();
      return added;
    } catch (e) {
      lastError = 'تعذر استيراد الملفات الصوتية: $e';
      notifyListeners();
      return 0;
    }
  }

  Future<bool> downloadDirectUrl({
    required String url,
    required String title,
    required String playlist,
  }) async {
    lastError = null;
    final trimmed = url.trim();
    if (trimmed.isEmpty || (!trimmed.startsWith('http://') && !trimmed.startsWith('https://'))) {
      lastError = 'يرجى إدخال رابط صوتي مباشر صحيح يبدأ بـ http أو https';
      notifyListeners();
      return false;
    }

    isDownloading = true;
    downloadProgress = 0.0;
    notifyListeners();

    try {
      final client = http.Client();
      final request = http.Request('GET', Uri.parse(trimmed));
      final response = await client.send(request);
      if (response.statusCode < 200 || response.statusCode >= 300) {
        lastError = 'فشل التحميل (رمز الاستجابة: ${response.statusCode})';
        isDownloading = false;
        notifyListeners();
        client.close();
        return false;
      }

      final dir = await getApplicationDocumentsDirectory();
      final audioDir = Directory('${dir.path}/gym_audio');
      if (!await audioDir.exists()) {
        await audioDir.create(recursive: true);
      }

      final lower = trimmed.toLowerCase();
      String ext = 'mp3';
      for (final candidate in const ['flac', 'wav', 'aac', 'm4a', 'mp3']) {
        if (lower.contains('.$candidate')) {
          ext = candidate;
          break;
        }
      }

      final outFile = File('${audioDir.path}/${DateTime.now().microsecondsSinceEpoch}.$ext');
      final sink = outFile.openWrite();
      final total = response.contentLength ?? 0;
      int received = 0;

      await for (final chunk in response.stream) {
        sink.add(chunk);
        received += chunk.length;
        if (total > 0) {
          downloadProgress = (received / total).clamp(0.0, 1.0);
          notifyListeners();
        }
      }
      await sink.close();
      client.close();

      final trackTitle = title.trim().isEmpty
          ? 'مقطع محمّل (${ext.toUpperCase()})'
          : title.trim();

      final item = AudioTrackItem(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        title: trackTitle,
        source: outFile.path,
        playlist: playlist,
        isOfflineFile: true,
        format: ext.toUpperCase(),
      );
      tracks.insert(0, item);
      await _saveTracks();

      isDownloading = false;
      downloadProgress = 1.0;
      notifyListeners();
      return true;
    } catch (e) {
      isDownloading = false;
      downloadProgress = 0.0;
      lastError = 'تعذر تحميل المقطع الصوتي: $e';
      notifyListeners();
      return false;
    }
  }

  Future<void> playTrack(AudioTrackItem track) async {
    await init();
    lastError = null;
    try {
      currentTrack = track;
      if (track.isOfflineFile) {
        await player.setFilePath(track.source);
      } else {
        await player.setUrl(track.source);
      }
      await player.play();
      notifyListeners();
    } catch (e) {
      lastError = 'تعذر تشغيل المقطع: $e';
      notifyListeners();
    }
  }

  Future<void> togglePlayPause() async {
    await init();
    if (currentTrack == null) {
      if (tracks.isNotEmpty) {
        await playTrack(tracks.first);
      }
      return;
    }
    if (player.playing) {
      await player.pause();
    } else {
      await player.play();
    }
    notifyListeners();
  }

  Future<void> stopAndClear() async {
    await init();
    try {
      await player.stop();
    } catch (_) {}
    currentTrack = null;
    isPlaying = false;
    position = Duration.zero;
    duration = Duration.zero;
    notifyListeners();
  }

  Future<void> playNext() async {
    if (tracks.isEmpty) return;
    if (currentTrack == null) {
      await playTrack(tracks.first);
      return;
    }
    final idx = tracks.indexWhere((t) => t.id == currentTrack!.id);
    final nextIdx = (idx + 1) % tracks.length;
    await playTrack(tracks[nextIdx]);
  }

  Future<void> playPrevious() async {
    if (tracks.isEmpty) return;
    if (currentTrack == null) {
      await playTrack(tracks.first);
      return;
    }
    final idx = tracks.indexWhere((t) => t.id == currentTrack!.id);
    final prevIdx = (idx - 1 + tracks.length) % tracks.length;
    await playTrack(tracks[prevIdx]);
  }

  Future<void> seek(Duration pos) async {
    await player.seek(pos);
  }

  Future<void> deleteTrack(String id) async {
    final idx = tracks.indexWhere((t) => t.id == id);
    if (idx == -1) return;
    final removed = tracks.removeAt(idx);
    if (currentTrack?.id == id) {
      await player.stop();
      currentTrack = null;
    }
    if (removed.isOfflineFile) {
      try {
        final f = File(removed.source);
        if (await f.exists()) await f.delete();
      } catch (_) {}
    }
    await _saveTracks();
    notifyListeners();
  }
}
