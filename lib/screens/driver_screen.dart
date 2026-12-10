import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_tts/flutter_tts.dart';

import '../app_state.dart';
import '../models.dart';
import '../strings.dart';
import '../theme.dart';
import '../widgets.dart';

/// Screen 3: the driver card. Readable in seconds, one big "Got it" button,
/// and an optional voice read-out in NL or EN.
class DriverScreen extends StatefulWidget {
  const DriverScreen({super.key});

  @override
  State<DriverScreen> createState() => _DriverScreenState();
}

class _DriverScreenState extends State<DriverScreen> {
  FlutterTts? _tts;
  bool _speaking = false;

  /// Android side: media volume to maximum while reading, then restored.
  static const _audio = MethodChannel('ridecard/audio');

  Future<void> _boostVolume() async {
    try {
      await _audio.invokeMethod('boost');
    } catch (_) {
      // Not available (iOS, tests): speak at the current volume.
    }
  }

  Future<void> _restoreVolume() async {
    try {
      await _audio.invokeMethod('restore');
    } catch (_) {}
  }

  @override
  void dispose() {
    _tts?.stop();
    _restoreVolume();
    super.dispose();
  }

  Future<void> _toggleSpeech(S s, String text) async {
    try {
      final tts = _tts ??= FlutterTts()
        ..setCompletionHandler(() => _setSpeaking(false))
        ..setCancelHandler(() => _setSpeaking(false))
        ..setErrorHandler((_) => _setSpeaking(false));
      if (_speaking) {
        await tts.stop();
        _setSpeaking(false);
        return;
      }
      await tts.setLanguage(s.ttsLocale);
      await tts.setSpeechRate(0.45);
      await tts.setVolume(1.0); // engine at full volume
      await _boostVolume(); // and the phone's media volume too
      _setSpeaking(true);
      await tts.speak(text);
    } catch (_) {
      // No speech engine available (for example in tests or on some emulators).
      _setSpeaking(false);
    }
  }

  void _setSpeaking(bool v) {
    if (!v) _restoreVolume();
    if (mounted && _speaking != v) setState(() => _speaking = v);
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final s = S(state.lang);
    final p = state.sentProfile;
    final t = state.sentTrip;

    if (state.status == CardStatus.draft || p == null || t == null) {
      return _Waiting(s: s);
    }

    final time = formatTime(t.pickupHour, t.pickupMinute);
    final seen = state.status == CardStatus.seen;

    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
            children: [
              PageTitle(s.todaysPassenger),
              if (state.hasUnsentChanges)
                Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: NotePanel(
                    icon: Icons.edit_note_rounded,
                    title: s.todaysPassenger,
                    text: s.newVersionPending,
                    color: RC.amberPanel,
                    ink: RC.amber,
                  ),
                ),
              RideTicket(
                s: s,
                profile: p,
                trip: t,
                full: true,
                footer: Align(
                  alignment: Alignment.centerLeft,
                  child: OutlinedButton.icon(
                    onPressed: () => _toggleSpeech(s, s.speech(p, t, time)),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: RC.navy,
                      backgroundColor: Colors.white,
                      side: const BorderSide(color: RC.line, width: 1.5),
                      minimumSize: const Size(0, 52),
                      padding: const EdgeInsets.symmetric(horizontal: 18),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(40)),
                      textStyle: const TextStyle(
                          fontFamily: RC.textFamily, fontSize: 17, fontWeight: FontWeight.w700),
                    ),
                    icon: Icon(_speaking ? Icons.stop_circle_rounded : Icons.volume_up_rounded,
                        size: 24),
                    label: Text(_speaking ? s.stopReading : s.readAloud),
                  ),
                ),
              ),
            ],
          ),
        ),
        // The big button stays visible, outside the scroll area.
        Container(
          decoration: const BoxDecoration(
            color: RC.ground,
            border: Border(top: BorderSide(color: RC.line)),
          ),
          child: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 250),
                transitionBuilder: (child, a) => FadeTransition(
                  opacity: a,
                  child:
                      ScaleTransition(scale: Tween(begin: .96, end: 1.0).animate(a), child: child),
                ),
                child: seen
                    ? Container(
                        key: const ValueKey('seen'),
                        constraints: const BoxConstraints(minHeight: 68),
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: RC.greenPanel,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: RC.green, width: 2),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.check_circle_rounded, color: RC.green, size: 28),
                            const SizedBox(width: 10),
                            Flexible(
                              child: Text(
                                s.confirmedAt(formatDateTime(state.seenAt!)),
                                style: strong.copyWith(color: RC.green, fontSize: 19),
                              ),
                            ),
                          ],
                        ),
                      )
                    : FilledButton.icon(
                        key: const ValueKey('confirm'),
                        style: FilledButton.styleFrom(
                          backgroundColor: RC.green,
                          minimumSize: const Size.fromHeight(68),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                          textStyle: const TextStyle(
                              fontFamily: RC.textFamily, fontSize: 23, fontWeight: FontWeight.w700),
                        ),
                        onPressed: state.driverConfirm,
                        icon: const Icon(Icons.check_circle_rounded, size: 30),
                        label: Text(s.gotIt),
                      ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Before the passenger has sent anything.
class _Waiting extends StatelessWidget {
  const _Waiting({required this.s});
  final S s;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
      children: [
        PageTitle(s.todaysPassenger),
        Panel(
          padding: const EdgeInsets.fromLTRB(24, 36, 24, 36),
          child: Column(
            children: [
              Container(
                width: 88,
                height: 88,
                decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                child: const Icon(Icons.hourglass_top_rounded, size: 44, color: RC.navy),
              ),
              const SizedBox(height: 18),
              Text(s.noCardYet, style: display(26), textAlign: TextAlign.center),
              const SizedBox(height: 8),
              Text(s.noCardYetBody,
                  textAlign: TextAlign.center, style: body.copyWith(color: RC.muted)),
            ],
          ),
        ),
      ],
    );
  }
}
