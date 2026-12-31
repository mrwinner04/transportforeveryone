import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_recognition_error.dart';
import 'package:speech_to_text/speech_recognition_result.dart';
import 'package:speech_to_text/speech_to_text.dart';

import 'app_state.dart';
import 'models.dart';
import 'strings.dart';
import 'theme.dart';

/// Free-text note for the driver, typed or spoken.
///
/// Speech is recognised in the app's language (NL or EN). Spoken words are
/// added after what is already there, and stay editable.
class NoteField extends StatefulWidget {
  const NoteField({super.key, required this.state, required this.s});
  final AppState state;
  final S s;

  @override
  State<NoteField> createState() => _NoteFieldState();
}

class _NoteFieldState extends State<NoteField> {
  static const maxLength = 200;

  late final TextEditingController _text = TextEditingController(text: widget.state.trip.note);
  final _focus = FocusNode();
  final _speech = SpeechToText();

  bool? _available; // null until the first tap on Speak
  bool _listening = false;
  String _before = ''; // text that was there when listening started
  String? _problem;

  TripUpdate get _trip => widget.state.trip;

  @override
  void didUpdateWidget(NoteField old) {
    super.didUpdateWidget(old);
    // Follow outside changes, such as "Reset demo data".
    if (!_focus.hasFocus && !_listening && _text.text != _trip.note) {
      _text.text = _trip.note;
    }
  }

  @override
  void dispose() {
    if (_listening) _speech.stop();
    _text.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _save(String value) => widget.state.edit(() => _trip.note = value);

  Future<void> _toggleListening() async {
    if (_listening) {
      await _speech.stop();
      _setListening(false);
      return;
    }
    setState(() => _problem = null);
    String? initError;
    if (_available != true) {
      try {
        _available = await _speech.initialize(
          onStatus: (status) {
            if (status == SpeechToText.doneStatus || status == SpeechToText.notListeningStatus) {
              _setListening(false);
            }
          },
          onError: (e) {
            initError ??= e.errorMsg;
            _onError(e);
          },
        );
      } catch (e) {
        _available = false;
        initError ??= e.toString();
      }
    }
    if (_available != true) {
      // Leave _available unset so the next tap tries again.
      _available = null;
      setState(() => _problem = _explain(initError ?? 'not supported'));
      return;
    }
    _focus.unfocus();
    _before = _text.text.trimRight();
    _setListening(true);
    try {
      await _speech.listen(
        onResult: _onResult,
        listenOptions: SpeechListenOptions(
          localeId: widget.state.lang == AppLang.nl ? 'nl_NL' : 'en_US',
          listenFor: const Duration(seconds: 30),
          pauseFor: const Duration(seconds: 4),
          autoPunctuation: true,
          partialResults: true,
          cancelOnError: true,
          listenMode: ListenMode.dictation,
        ),
      );
    } catch (e) {
      _setListening(false);
      setState(() => _problem = _explain(e.toString()));
    }
  }

  void _onResult(SpeechRecognitionResult result) {
    final words = result.recognizedWords.trim();
    if (words.isEmpty) return;
    var next = _before.isEmpty ? _capitalise(words) : '$_before $words';
    if (next.length > maxLength) next = next.substring(0, maxLength);
    _text.value = TextEditingValue(
      text: next,
      selection: TextSelection.collapsed(offset: next.length),
    );
    _save(next);
  }

  void _onError(SpeechRecognitionError error) {
    _setListening(false);
    final message = _explain(error.errorMsg);
    if (message != null && mounted) setState(() => _problem = message);
  }

  /// Turns a speech error code (Android `error_*`, web `kebab-case`) into a
  /// plain sentence. Returns null when nothing went wrong worth saying, such
  /// as no speech heard.
  String? _explain(String code) {
    final c = code.toLowerCase();
    final s = widget.s;
    bool has(List<String> keys) => keys.any(c.contains);
    if (has(['no_match', 'no-match', 'no-speech', 'speech_timeout', 'aborted', 'client'])) {
      return null;
    }
    if (has(['not supported', 'speech_not_supported', 'recognizer_not_available'])) {
      return s.micNoBrowser;
    }
    if (has(['permission', 'not-allowed', 'service-not-allowed', 'insufficient'])) {
      return s.micDenied;
    }
    if (has(['audio-capture', 'error_audio'])) return s.micNoDevice;
    if (has(['network', 'server'])) return s.micNoNetwork;
    if (has(['language'])) return s.micNoLanguage;
    return '${s.micUnavailable} ($code)';
  }

  void _setListening(bool v) {
    if (mounted && _listening != v) setState(() => _listening = v);
  }

  static String _capitalise(String s) => s[0].toUpperCase() + s.substring(1);

  @override
  Widget build(BuildContext context) {
    final s = widget.s;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: _text,
          focusNode: _focus,
          minLines: 3,
          maxLines: 6,
          maxLength: maxLength,
          textCapitalization: TextCapitalization.sentences,
          style: body.copyWith(fontSize: 18),
          onChanged: _save,
          decoration: InputDecoration(
            hintText: s.notePlaceholder,
            hintStyle: body.copyWith(fontSize: 17, color: RC.muted),
            filled: true,
            fillColor: _listening ? Colors.white : RC.panel,
            contentPadding: const EdgeInsets.fromLTRB(18, 16, 8, 16),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(20),
              borderSide: BorderSide(
                color: _listening ? RC.navy : Colors.transparent,
                width: 2,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(20),
              borderSide: const BorderSide(color: RC.navy, width: 2),
            ),
            suffixIcon: _text.text.isEmpty
                ? null
                : IconButton(
                    tooltip: s.clearNote,
                    icon: const Icon(Icons.close_rounded, color: RC.muted),
                    onPressed: () {
                      if (_listening) _speech.stop();
                      _text.clear();
                      _before = '';
                      _save('');
                    },
                  ),
          ),
        ),
        const SizedBox(height: 4),
        _SpeakButton(listening: _listening, s: s, onPressed: _toggleListening),
        if (_problem != null)
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.mic_off_rounded, color: RC.amber, size: 20),
                const SizedBox(width: 8),
                Expanded(child: Text(_problem!, style: body.copyWith(fontSize: 15))),
              ],
            ),
          ),
      ],
    );
  }
}

/// Large Speak button. While listening it turns navy with a pulsing mic,
/// and the label says how to stop.
class _SpeakButton extends StatefulWidget {
  const _SpeakButton({required this.listening, required this.s, required this.onPressed});
  final bool listening;
  final S s;
  final VoidCallback onPressed;

  @override
  State<_SpeakButton> createState() => _SpeakButtonState();
}

class _SpeakButtonState extends State<_SpeakButton> with SingleTickerProviderStateMixin {
  late final AnimationController _pulse =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 900));

  @override
  void didUpdateWidget(_SpeakButton old) {
    super.didUpdateWidget(old);
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    if (widget.listening && !reduceMotion) {
      _pulse.repeat(reverse: true);
    } else {
      _pulse.stop();
      _pulse.value = 0;
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final on = widget.listening;
    return Semantics(
      button: true,
      toggled: on,
      label: on ? widget.s.listening : widget.s.speak,
      excludeSemantics: true,
      child: Material(
        color: on ? RC.navy : Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: on ? RC.navy : RC.line, width: 1.5),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: widget.onPressed,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 60),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  AnimatedBuilder(
                    animation: _pulse,
                    builder: (context, child) => Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: on ? Colors.white : RC.navy,
                        boxShadow: on
                            ? [
                                BoxShadow(
                                  color: Colors.white.withValues(alpha: 0.35),
                                  spreadRadius: 2 + 8 * _pulse.value,
                                ),
                              ]
                            : null,
                      ),
                      child: Icon(
                        on ? Icons.stop_rounded : Icons.mic_rounded,
                        color: on ? RC.navy : Colors.white,
                        size: 24,
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Flexible(
                    child: Text(
                      on ? widget.s.listening : widget.s.speak,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: on ? Colors.white : RC.navy,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
