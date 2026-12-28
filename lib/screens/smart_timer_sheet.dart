import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models.dart';

class SmartGymTimerSheet extends StatefulWidget {
  const SmartGymTimerSheet({super.key});

  @override
  State<SmartGymTimerSheet> createState() => _SmartGymTimerSheetState();
}

class _SmartGymTimerSheetState extends State<SmartGymTimerSheet> {
  Timer? _timer;
  int _mode = 0; // 0: Rest Timer, 1: HIIT / Tabata
  int _selectedRestSec = 60;
  int _remainingSec = 60;
  bool _running = false;

  // HIIT settings
  int _hiitWorkSec = 30;
  int _hiitRestSec = 15;
  int _hiitTotalRounds = 6;
  int _currentRound = 1;
  bool _isWorkPhase = true;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _playAlertOverMusic() async {
    // Plays system alert + haptic without interrupting background music playback.
    await HapticFeedback.heavyImpact();
    await SystemSound.play(SystemSoundType.alert);
  }

  void _selectRest(int sec) {
    _timer?.cancel();
    setState(() {
      _mode = 0;
      _selectedRestSec = sec;
      _remainingSec = sec;
      _running = false;
    });
  }

  void _resetHiit() {
    _timer?.cancel();
    setState(() {
      _mode = 1;
      _currentRound = 1;
      _isWorkPhase = true;
      _remainingSec = _hiitWorkSec;
      _running = false;
    });
  }

  void _toggleStartPause() {
    if (_running) {
      _timer?.cancel();
      setState(() => _running = false);
      return;
    }

    setState(() => _running = true);
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_remainingSec > 1) {
        setState(() => _remainingSec--);
        if (_remainingSec <= 3) {
          HapticFeedback.selectionClick();
        }
      } else {
        _playAlertOverMusic();
        if (_mode == 0) {
          t.cancel();
          setState(() {
            _remainingSec = 0;
            _running = false;
          });
        } else {
          if (_isWorkPhase) {
            setState(() {
              _isWorkPhase = false;
              _remainingSec = _hiitRestSec;
            });
          } else {
            if (_currentRound < _hiitTotalRounds) {
              setState(() {
                _currentRound++;
                _isWorkPhase = true;
                _remainingSec = _hiitWorkSec;
              });
            } else {
              t.cancel();
              setState(() {
                _remainingSec = 0;
                _running = false;
              });
            }
          }
        }
      }
    });
  }

  String _fmt(int sec) {
    final m = (sec ~/ 60).toString().padLeft(2, '0');
    final s = (sec % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final total = _mode == 0
        ? _selectedRestSec
        : (_isWorkPhase ? _hiitWorkSec : _hiitRestSec);
    final pct = total > 0 ? (_remainingSec / total).clamp(0.0, 1.0) : 0.0;
    final phaseColor = _mode == 0
        ? AppColors.primary
        : (_isWorkPhase ? AppColors.danger : AppColors.secondary);

    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.only(
          left: 20,
          right: 20,
          top: 16,
          bottom: MediaQuery.of(context).viewInsets.bottom + 24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 44,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.withOpacity(0.4),
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'مؤقت التمرين الذكي (Gym & HIIT Timer)',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            const Text(
              'تنبيه صوتي واهتزاز فوق الموسيقى دون إيقافها',
              style: TextStyle(fontSize: 11.5, color: Colors.grey),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: ChoiceChip(
                    label: const Center(child: Text('راحة بين الجولات')),
                    selected: _mode == 0,
                    onSelected: (_) => _selectRest(_selectedRestSec),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ChoiceChip(
                    label: const Center(child: Text('تاباتا / HIIT')),
                    selected: _mode == 1,
                    onSelected: (_) => _resetHiit(),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: 150,
              height: 150,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  CircularProgressIndicator(
                    value: pct,
                    strokeWidth: 10,
                    backgroundColor: Colors.grey.withOpacity(0.2),
                    color: phaseColor,
                  ),
                  Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          _fmt(_remainingSec),
                          style: TextStyle(
                            fontSize: 34,
                            fontWeight: FontWeight.bold,
                            color: phaseColor,
                          ),
                        ),
                        Text(
                          _mode == 0
                              ? 'استراحة'
                              : (_isWorkPhase
                                  ? 'عمل • جولة $_currentRound/$_hiitTotalRounds'
                                  : 'راحة • جولة $_currentRound/$_hiitTotalRounds'),
                          style: const TextStyle(fontSize: 11.5, color: Colors.grey),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            if (_mode == 0)
              Wrap(
                spacing: 8,
                runSpacing: 8,
                alignment: WrapAlignment.center,
                children: [30, 60, 90, 120].map((sec) {
                  return ChoiceChip(
                    label: Text('\u200F$sec\u200F ثانية'),
                    selected: _selectedRestSec == sec,
                    onSelected: (_) => _selectRest(sec),
                  );
                }).toList(),
              )
            else
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _hiitMini('عمل', _hiitWorkSec, (v) {
                    setState(() {
                      _hiitWorkSec = v;
                      if (!_running && _isWorkPhase) _remainingSec = v;
                    });
                  }),
                  _hiitMini('راحة', _hiitRestSec, (v) {
                    setState(() {
                      _hiitRestSec = v;
                      if (!_running && !_isWorkPhase) _remainingSec = v;
                    });
                  }),
                  _hiitMini('جولات', _hiitTotalRounds, (v) {
                    setState(() => _hiitTotalRounds = v.clamp(1, 20));
                  }, isRounds: true),
                ],
              ),
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: phaseColor,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                    icon: Icon(_running ? Icons.pause_rounded : Icons.play_arrow_rounded),
                    label: Text(_running ? 'إيقاف مؤقت' : 'ابدأ المؤقت'),
                    onPressed: _toggleStartPause,
                  ),
                ),
                const SizedBox(width: 10),
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  icon: const Icon(Icons.replay_rounded),
                  label: const Text('إعادة'),
                  onPressed: () {
                    if (_mode == 0) {
                      _selectRest(_selectedRestSec);
                    } else {
                      _resetHiit();
                    }
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _hiitMini(String label, int val, ValueChanged<int> onChanged, {bool isRounds = false}) {
    final step = isRounds ? 1 : 5;
    final minVal = isRounds ? 1 : 5;
    return Column(
      children: [
        Text(label, style: const TextStyle(fontSize: 11, color: Colors.grey)),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              iconSize: 18,
              visualDensity: VisualDensity.compact,
              onPressed: () => onChanged((val - step).clamp(minVal, 300)),
              icon: const Icon(Icons.remove_circle_outline_rounded),
            ),
            Text(
              isRounds ? '$val' : '$valث',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            IconButton(
              iconSize: 18,
              visualDensity: VisualDensity.compact,
              onPressed: () => onChanged((val + step).clamp(minVal, 300)),
              icon: const Icon(Icons.add_circle_outline_rounded),
            ),
          ],
        ),
      ],
    );
  }
}

void showSmartGymTimerSheet(BuildContext context) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => const SmartGymTimerSheet(),
  );
}
