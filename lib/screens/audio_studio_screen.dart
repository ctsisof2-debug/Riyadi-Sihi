import 'dart:math';
import 'package:flutter/material.dart';
import '../models.dart';
import '../services/audio_studio_service.dart';

class AudioVisualizer extends StatefulWidget {
  final bool isPlaying;
  final int barCount;
  final double height;
  final Color color;

  const AudioVisualizer({
    super.key,
    required this.isPlaying,
    this.barCount = 24,
    this.height = 46,
    this.color = AppColors.primary,
  });

  @override
  State<AudioVisualizer> createState() => _AudioVisualizerState();
}

class _AudioVisualizerState extends State<AudioVisualizer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  final Random _rng = Random();
  late List<double> _phases;

  @override
  void initState() {
    super.initState();
    _phases = List.generate(widget.barCount, (_) => _rng.nextDouble() * pi * 2);
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        return SizedBox(
          height: widget.height,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: List.generate(widget.barCount, (i) {
              final wave = widget.isPlaying
                  ? (0.25 + 0.75 * ((sin(_controller.value * pi * 2 + _phases[i]) + 1) / 2))
                  : 0.16;
              return AnimatedContainer(
                duration: const Duration(milliseconds: 110),
                width: 4,
                height: widget.height * wave,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(4),
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    colors: [
                      widget.color,
                      AppColors.secondary,
                    ],
                  ),
                ),
              );
            }),
          ),
        );
      },
    );
  }
}

class AudioMiniPlayerBar extends StatelessWidget {
  final VoidCallback onOpenStudio;

  const AudioMiniPlayerBar({super.key, required this.onOpenStudio});

  @override
  Widget build(BuildContext context) {
    final service = AudioStudioService.instance;
    return AnimatedBuilder(
      animation: service,
      builder: (context, _) {
        final track = service.currentTrack;
        if (track == null) return const SizedBox.shrink();
        final durMs = service.duration.inMilliseconds;
        final posMs = service.position.inMilliseconds;
        final pct = durMs > 0 ? (posMs / durMs).clamp(0.0, 1.0) : 0.0;

        return Material(
          color: AppColors.darkSurface,
          elevation: 8,
          child: InkWell(
            onTap: onOpenStudio,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                LinearProgressIndicator(
                  value: pct,
                  minHeight: 2.5,
                  color: AppColors.primary,
                  backgroundColor: Colors.white12,
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 6, 12, 6),
                  child: Row(
                    children: [
                      Container(
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(
                          color: AppColors.primary.withOpacity(0.18),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.graphic_eq_rounded, color: AppColors.primary, size: 20),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              track.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold, color: Colors.white),
                            ),
                            Text(
                              '${track.playlist} • ${track.format ?? "HI-FI"}',
                              style: const TextStyle(fontSize: 10, color: Colors.white60),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        visualDensity: VisualDensity.compact,
                        icon: Icon(
                          service.isPlaying ? Icons.pause_circle_filled_rounded : Icons.play_circle_fill_rounded,
                          color: AppColors.primary,
                          size: 32,
                        ),
                        onPressed: service.togglePlayPause,
                      ),
                      IconButton(
                        visualDensity: VisualDensity.compact,
                        icon: const Icon(Icons.skip_next_rounded, color: Colors.white70),
                        onPressed: service.playNext,
                      ),
                      IconButton(
                        visualDensity: VisualDensity.compact,
                        tooltip: 'إغلاق المشغل',
                        icon: const Icon(Icons.close_rounded, color: Colors.white70, size: 22),
                        onPressed: service.stopAndClear,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class AudioStudioScreen extends StatefulWidget {
  const AudioStudioScreen({super.key});

  @override
  State<AudioStudioScreen> createState() => _AudioStudioScreenState();
}

class _AudioStudioScreenState extends State<AudioStudioScreen> {
  final _service = AudioStudioService.instance;
  final _urlCtrl = TextEditingController();
  final _titleCtrl = TextEditingController();
  String _selectedPlaylist = AudioStudioService.playlistStrength;

  @override
  void initState() {
    super.initState();
    _service.init();
  }

  @override
  void dispose() {
    _urlCtrl.dispose();
    _titleCtrl.dispose();
    super.dispose();
  }

  String _fmtDuration(Duration d) {
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      appBar: AppBar(
        title: const Text('استوديو الصوتيات / Gym Beats'),
      ),
      body: SafeArea(
        top: false,
        child: AnimatedBuilder(
          animation: _service,
          builder: (context, _) {
            final playlistTracks = _service.tracksForPlaylist(_selectedPlaylist);
            final current = _service.currentTrack;
            final maxMs = _service.duration.inMilliseconds.toDouble();
            final posMs = _service.position.inMilliseconds.toDouble().clamp(0.0, maxMs > 0 ? maxMs : 1.0);

            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 120),
              children: [
                // Now Playing Card + Visualizer
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(22),
                    gradient: const LinearGradient(
                      colors: [Color(0xFF0F2027), Color(0xFF1A2940), Color(0xFF0E3A36)],
                      begin: Alignment.topRight,
                      end: Alignment.bottomLeft,
                    ),
                    border: Border.all(color: AppColors.primary.withOpacity(0.3)),
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              color: AppColors.primary.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: const Icon(Icons.headphones_rounded, color: AppColors.primary, size: 28),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  current?.title ?? 'اختر مقطعاً أو استورد موسيقاك',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15),
                                ),
                                Text(
                                  current != null
                                      ? '${current.playlist} • ${current.format ?? "HI-FI"} • يعمل في الخلفية'
                                      : 'يدعم MP3, WAV, AAC, FLAC بأعلى جودة أصلية',
                                  style: const TextStyle(color: Colors.white70, fontSize: 11.5),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      AudioVisualizer(isPlaying: _service.isPlaying),
                      const SizedBox(height: 8),
                      SliderTheme(
                        data: SliderTheme.of(context).copyWith(
                          trackHeight: 3,
                          thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
                        ),
                        child: Slider(
                          value: maxMs > 0 ? posMs : 0,
                          max: maxMs > 0 ? maxMs : 1,
                          activeColor: AppColors.primary,
                          inactiveColor: Colors.white24,
                          onChanged: (v) => _service.seek(Duration(milliseconds: v.toInt())),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(_fmtDuration(_service.position), style: const TextStyle(color: Colors.white60, fontSize: 11)),
                            Text(_fmtDuration(_service.duration), style: const TextStyle(color: Colors.white60, fontSize: 11)),
                          ],
                        ),
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.skip_previous_rounded, color: Colors.white, size: 32),
                            onPressed: _service.playPrevious,
                          ),
                          const SizedBox(width: 12),
                          IconButton(
                            icon: Icon(
                              _service.isPlaying
                                  ? Icons.pause_circle_filled_rounded
                                  : Icons.play_circle_fill_rounded,
                              color: AppColors.primary,
                              size: 56,
                            ),
                            onPressed: _service.togglePlayPause,
                          ),
                          const SizedBox(width: 12),
                          IconButton(
                            icon: const Icon(Icons.skip_next_rounded, color: Colors.white, size: 32),
                            onPressed: _service.playNext,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Playlist Selector
                Row(
                  children: [
                    Expanded(
                      child: ChoiceChip(
                        label: const Center(child: Text(AudioStudioService.playlistStrength)),
                        selected: _selectedPlaylist == AudioStudioService.playlistStrength,
                        selectedColor: AppColors.primary.withOpacity(0.25),
                        onSelected: (_) => setState(() => _selectedPlaylist = AudioStudioService.playlistStrength),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: ChoiceChip(
                        label: const Center(child: Text(AudioStudioService.playlistCardio)),
                        selected: _selectedPlaylist == AudioStudioService.playlistCardio,
                        selectedColor: AppColors.secondary.withOpacity(0.25),
                        onSelected: (_) => setState(() => _selectedPlaylist = AudioStudioService.playlistCardio),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Import local files button
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  icon: const Icon(Icons.library_music_rounded),
                  label: const Text('استيراد ملفات صوتية (MP3, WAV, AAC, FLAC)'),
                  onPressed: () async {
                    final count = await _service.importAudioFiles(playlist: _selectedPlaylist);
                    if (!context.mounted) return;
                    if (count > 0) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('تم استيراد \u200F$count\u200F ملف صوتي إلى $_selectedPlaylist')),
                      );
                    }
                  },
                ),
                const SizedBox(height: 14),

                // Direct URL offline downloader
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Row(
                          children: [
                            Icon(Icons.cloud_download_rounded, color: AppColors.secondary),
                            SizedBox(width: 8),
                            Text('تحميل رابط صوتي مباشر (Offline Mode)', style: TextStyle(fontWeight: FontWeight.bold)),
                          ],
                        ),
                        const SizedBox(height: 10),
                        TextField(
                          controller: _titleCtrl,
                          decoration: const InputDecoration(
                            labelText: 'اسم المقطع (اختياري)',
                            border: OutlineInputBorder(),
                            isDense: true,
                          ),
                        ),
                        const SizedBox(height: 8),
                        TextField(
                          controller: _urlCtrl,
                          decoration: const InputDecoration(
                            labelText: 'رابط الملف الصوتي المباشر (Direct Audio URL)',
                            hintText: 'https://.../track.mp3',
                            border: OutlineInputBorder(),
                            isDense: true,
                          ),
                        ),
                        if (_service.isDownloading) ...[
                          const SizedBox(height: 10),
                          LinearProgressIndicator(value: _service.downloadProgress > 0 ? _service.downloadProgress : null),
                          const SizedBox(height: 4),
                          Text(
                            'جاري التحميل... ${(100 * _service.downloadProgress).round()}%',
                            style: const TextStyle(fontSize: 11, color: Colors.grey),
                          ),
                        ],
                        if (_service.lastError != null) ...[
                          const SizedBox(height: 8),
                          Text(_service.lastError!, style: const TextStyle(color: AppColors.danger, fontSize: 12)),
                        ],
                        const SizedBox(height: 10),
                        OutlinedButton.icon(
                          icon: const Icon(Icons.download_rounded),
                          label: const Text('تحميل وحفظ للاستماع بدون إنترنت'),
                          onPressed: _service.isDownloading
                              ? null
                              : () async {
                                  final ok = await _service.downloadDirectUrl(
                                    url: _urlCtrl.text,
                                    title: _titleCtrl.text,
                                    playlist: _selectedPlaylist,
                                  );
                                  if (ok && context.mounted) {
                                    _urlCtrl.clear();
                                    _titleCtrl.clear();
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(content: Text('تم التحميل والحفظ بنجاح!')),
                                    );
                                  }
                                },
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),

                Text(
                  'قائمة $_selectedPlaylist (\u200F${playlistTracks.length}\u200F)',
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                ),
                const SizedBox(height: 8),
                if (playlistTracks.isEmpty)
                  const Card(
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: Text(
                        'لا توجد مقاطع في هذه القائمة بعد. استورد ملفاتك من الهاتف أو حمّلها عبر رابط مباشر.',
                        style: TextStyle(color: Colors.grey),
                      ),
                    ),
                  )
                else
                  ...playlistTracks.map((tr) {
                    final active = current?.id == tr.id;
                    return Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        leading: Icon(
                          active && _service.isPlaying
                              ? Icons.graphic_eq_rounded
                              : Icons.music_note_rounded,
                          color: active ? AppColors.primary : Colors.grey,
                        ),
                        title: Text(tr.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text('${tr.format ?? "HI-FI"} • ${tr.isOfflineFile ? "محفوظ بدون إنترنت" : "بث مباشر"}'),
                        onTap: () => _service.playTrack(tr),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete_outline_rounded, color: AppColors.danger),
                          onPressed: () => _service.deleteTrack(tr.id),
                        ),
                      ),
                    );
                  }),
              ],
            );
          },
        ),
      ),
    );
  }
}
