import 'package:flutter/material.dart';

import '../app_state.dart';
import '../models.dart';
import '../note_field.dart';
import '../strings.dart';
import '../theme.dart';
import '../widgets.dart';

/// Screen 2: today's trip update. The card at the top is a live preview of
/// what the driver will see; the tiles below change it.
class TodayScreen extends StatelessWidget {
  const TodayScreen({super.key, required this.onSent});

  /// Called after the card is sent, to move to the status tab.
  final VoidCallback onSent;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final s = S(state.lang);
    final t = state.trip;
    final canSend = state.status == CardStatus.draft || state.hasUnsentChanges;

    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
            children: [
              PageTitle(s.todayTitle, subtitle: s.livePreview),
              RideTicket(
                s: s,
                profile: state.profile,
                trip: t,
                onTimeTap: () => _pickTime(context, state),
              ),
              SectionTitle(s.howToday, hint: s.needsTodayHint),
              TwoColumnGrid(children: [
                for (final n in TodayNeed.values)
                  NeedTile(
                    need: n,
                    on: t.needs.contains(n),
                    s: s,
                    onTap: () => state.toggleNeed(n),
                  ),
              ]),
              SectionTitle(s.noteTitle, hint: s.noteHint),
              NoteField(state: state, s: s),
            ],
          ),
        ),
        // Send stays in reach while the passenger scrolls.
        Container(
          decoration: const BoxDecoration(
            color: RC.ground,
            border: Border(top: BorderSide(color: RC.line)),
          ),
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (state.hasUnsentChanges)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Row(
                    children: [
                      const Icon(Icons.info_rounded, color: RC.amber, size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(s.changedSinceSent,
                            style: body.copyWith(fontSize: 15, fontWeight: FontWeight.w700)),
                      ),
                    ],
                  ),
                ),
              if (canSend)
                FilledButton.icon(
                  onPressed: () {
                    state.sendCard();
                    onSent();
                  },
                  icon: const Icon(Icons.send_rounded, size: 24),
                  label: Text(state.hasUnsentChanges ? s.sendAgain : s.sendToDriver),
                )
              else
                Container(
                  constraints: const BoxConstraints(minHeight: 60),
                  alignment: Alignment.center,
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: RC.greenPanel,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.check_circle_rounded, color: RC.green),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(s.alreadySent,
                            style: strong.copyWith(color: RC.green, fontSize: 17)),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _pickTime(BuildContext context, AppState state) async {
    final t = state.trip;
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: t.pickupHour, minute: t.pickupMinute),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
        child: child!,
      ),
    );
    if (picked != null) {
      state.edit(() {
        t.pickupHour = picked.hour;
        t.pickupMinute = picked.minute;
      });
    }
  }
}
