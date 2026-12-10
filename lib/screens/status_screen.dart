import 'package:flutter/material.dart';

import '../app_state.dart';
import '../models.dart';
import '../strings.dart';
import '../theme.dart';
import '../widgets.dart';

/// Screen 4: closes the loop. A two-step timeline shows whether the card was
/// sent and whether the driver has seen it.
class StatusScreen extends StatelessWidget {
  const StatusScreen({super.key, required this.onGoToToday});
  final VoidCallback onGoToToday;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final s = S(state.lang);
    final sent = state.status != CardStatus.draft;
    final seen = state.status == CardStatus.seen;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
      children: [
        PageTitle(s.statusTitle, subtitle: s.statusSubtitle),
        Panel(
          padding: const EdgeInsets.fromLTRB(18, 22, 18, 22),
          child: Column(
            children: [
              _Step(
                done: sent,
                doneIcon: Icons.send_rounded,
                pendingIcon: Icons.outbox_rounded,
                title: sent ? s.sent : s.notSentYet,
                text: sent ? s.sentBody : s.notSentBody,
                time: sent ? formatDateTime(state.sentAt!) : null,
                todayWord: s.today,
                lineBelow: true,
                lineDone: seen,
              ),
              _Step(
                done: seen,
                doneIcon: Icons.check_rounded,
                pendingIcon: Icons.hourglass_top_rounded,
                title: seen ? s.driverSawIt : s.waitingForDriver,
                text: seen ? null : s.waitingBody,
                time: seen ? formatDateTime(state.seenAt!) : null,
                todayWord: s.today,
                bigTime: true,
              ),
            ],
          ),
        ),
        if (!sent || state.hasUnsentChanges) ...[
          const SizedBox(height: 14),
          if (state.hasUnsentChanges)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: NotePanel(
                icon: Icons.info_rounded,
                title: s.changedSinceSent,
                text: s.waitingBody,
                color: RC.amberPanel,
                ink: RC.amber,
              ),
            ),
          FilledButton.icon(
            onPressed: onGoToToday,
            icon: const Icon(Icons.event_rounded),
            label: Text(s.goToToday),
          ),
        ],
        if (sent) ...[
          SectionTitle(s.whatDriverGot),
          RideTicket(s: s, profile: state.sentProfile!, trip: state.sentTrip!),
        ],
        const SizedBox(height: 18),
        NotePanel(
          icon: Icons.lock_rounded,
          title: s.privacyMatters,
          text: s.privacyMattersBody,
          color: RC.panel,
          ink: RC.navy,
        ),
      ],
    );
  }
}

class _Step extends StatelessWidget {
  const _Step({
    required this.done,
    required this.doneIcon,
    required this.pendingIcon,
    required this.title,
    required this.todayWord,
    this.text,
    this.time,
    this.lineBelow = false,
    this.lineDone = false,
    this.bigTime = false,
  });
  final bool done;
  final IconData doneIcon;
  final IconData pendingIcon;
  final String title;
  final String? text;
  final String? time;
  final String todayWord;
  final bool lineBelow;
  final bool lineDone;
  final bool bigTime;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      liveRegion: true,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              width: 56,
              child: Column(
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: done ? RC.green : Colors.white,
                      shape: BoxShape.circle,
                      border: Border.all(color: done ? RC.green : RC.line, width: 2),
                    ),
                    child: Icon(done ? doneIcon : pendingIcon,
                        color: done ? Colors.white : RC.muted, size: 28),
                  ),
                  if (lineBelow)
                    Expanded(
                      child: Container(
                        width: 4,
                        margin: const EdgeInsets.symmetric(vertical: 6),
                        decoration: BoxDecoration(
                          color: lineDone ? RC.green : RC.line,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Padding(
                padding: EdgeInsets.only(top: 4, bottom: lineBelow ? 28 : 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: display(24, color: done ? RC.green : RC.ink)),
                    if (time != null) ...[
                      const SizedBox(height: 4),
                      Text.rich(
                        TextSpan(children: [
                          TextSpan(
                            text: time,
                            style: TextStyle(
                              fontSize: bigTime ? 30 : 18,
                              fontWeight: FontWeight.w700,
                              color: RC.ink,
                            ),
                          ),
                          TextSpan(
                              text: '  $todayWord',
                              style: const TextStyle(fontSize: 15, color: RC.muted)),
                        ]),
                      ),
                    ],
                    if (text != null) ...[
                      const SizedBox(height: 4),
                      Text(text!, style: body.copyWith(fontSize: 15, color: RC.muted)),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
