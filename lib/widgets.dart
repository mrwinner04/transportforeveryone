import 'package:flutter/material.dart';

import 'models.dart';
import 'strings.dart';
import 'theme.dart';

// ---------------------------------------------------------------------------
// Icons and formatting

IconData needIcon(TodayNeed n) => switch (n) {
      TodayNeed.physicalHelp => Icons.elderly,
      TodayNeed.wheelchairAccessible => Icons.accessible,
      TodayNeed.quietEnvironment => Icons.volume_down_rounded,
      TodayNeed.extraTime => Icons.schedule_rounded,
      TodayNeed.tiredToday => Icons.battery_2_bar_rounded,
      TodayNeed.balanceWorse => Icons.accessibility_new_rounded,
    };

IconData helpIcon(BoardingHelp h) => switch (h) {
      BoardingHelp.none => Icons.directions_walk_rounded,
      BoardingHelp.armSupport => Icons.front_hand_rounded,
      BoardingHelp.physicalHelp => Icons.elderly,
      BoardingHelp.doorEscort => Icons.door_front_door_rounded,
    };

IconData aidIcon(MobilityAid a) => switch (a) {
      MobilityAid.none => Icons.directions_walk_rounded,
      MobilityAid.walkingStick => Icons.elderly,
      MobilityAid.rollator => Icons.elderly_woman,
      MobilityAid.manualWheelchair => Icons.accessible,
      MobilityAid.electricWheelchair => Icons.electric_moped_rounded,
    };

String formatTime(int h, int m) =>
    '${h.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}';

String formatDateTime(DateTime t) => formatTime(t.hour, t.minute);

// ---------------------------------------------------------------------------
// Page structure

/// Serif page title with an optional one-line subtitle.
class PageTitle extends StatelessWidget {
  const PageTitle(this.title, {super.key, this.subtitle});
  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 8, 4, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(header: true, child: Text(title, style: display(32))),
          if (subtitle != null) ...[
            const SizedBox(height: 6),
            Text(subtitle!, style: body.copyWith(color: RC.muted)),
          ],
        ],
      ),
    );
  }
}

/// Small section heading inside a page.
class SectionTitle extends StatelessWidget {
  const SectionTitle(this.title, {super.key, this.hint});
  final String title;
  final String? hint;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 26, 4, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(header: true, child: Text(title, style: display(22))),
          if (hint != null) ...[
            const SizedBox(height: 4),
            Text(hint!, style: small),
          ],
        ],
      ),
    );
  }
}

/// Soft tinted panel, the deck's main surface.
class Panel extends StatelessWidget {
  const Panel({
    super.key,
    required this.child,
    this.color = RC.panel,
    this.padding = const EdgeInsets.all(18),
  });
  final Widget child;
  final Color color;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(22)),
      child: child,
    );
  }
}

/// Icon + heading + text, for notes such as privacy.
class NotePanel extends StatelessWidget {
  const NotePanel({
    super.key,
    required this.icon,
    required this.title,
    required this.text,
    this.color = RC.greenPanel,
    this.ink = RC.green,
  });
  final IconData icon;
  final String title;
  final String text;
  final Color color;
  final Color ink;

  @override
  Widget build(BuildContext context) {
    return Panel(
      color: color,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: ink, size: 28),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: strong.copyWith(color: ink, fontSize: 17)),
                const SizedBox(height: 4),
                Text(text, style: body.copyWith(fontSize: 15)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// A group of settings rows in one panel, separated by hairlines.
class SettingsGroup extends StatelessWidget {
  const SettingsGroup({super.key, required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(22),
      child: ColoredBox(
        color: RC.panel,
        child: Column(
          children: [
            for (var i = 0; i < children.length; i++) ...[
              if (i > 0) const Divider(indent: 76, endIndent: 18),
              children[i],
            ],
          ],
        ),
      ),
    );
  }
}

/// One row: round icon, small label, value, optional detail, chevron.
class SettingsRow extends StatelessWidget {
  const SettingsRow({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    this.detail,
    this.onTap,
  });
  final IconData icon;
  final String label;
  final String value;
  final String? detail;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 12, 14),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                child: Icon(icon, color: RC.navy, size: 24),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(label, style: small),
                    const SizedBox(height: 2),
                    Text(value, style: strong),
                    if (detail != null) ...[
                      const SizedBox(height: 2),
                      Text(detail!, style: body.copyWith(fontSize: 15, color: RC.muted)),
                    ],
                  ],
                ),
              ),
              if (onTap != null) const Icon(Icons.chevron_right_rounded, color: RC.muted),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Today's needs: large toggle tiles

class NeedTile extends StatelessWidget {
  const NeedTile({super.key, required this.need, required this.on, required this.s, this.onTap});
  final TodayNeed need;
  final bool on;
  final S s;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final fg = on ? Colors.white : RC.ink;
    return Semantics(
      toggled: on,
      button: true,
      label: s.need(need),
      excludeSemantics: true,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOut,
        decoration: BoxDecoration(
          color: on ? RC.navy : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: on ? RC.navy : RC.line, width: 1.5),
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 12, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(needIcon(need), size: 32, color: on ? Colors.white : RC.blue),
                      const Spacer(),
                      // State shown by a mark as well as by colour.
                      Icon(
                        on ? Icons.check_circle_rounded : Icons.circle_outlined,
                        color: on ? Colors.white : RC.line,
                        size: 26,
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Text(s.need(need),
                      style: TextStyle(
                          fontSize: 17, height: 1.2, fontWeight: FontWeight.w700, color: fg)),
                  const SizedBox(height: 2),
                  Text(on ? s.on : s.off,
                      style: TextStyle(fontSize: 14, color: on ? Colors.white70 : RC.muted)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Lays children out two to a row, rows as tall as their tallest tile.
/// Falls back to one column when the text is very large.
class TwoColumnGrid extends StatelessWidget {
  const TwoColumnGrid({super.key, required this.children, this.gap = 12});
  final List<Widget> children;
  final double gap;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, c) {
      final scale = MediaQuery.textScalerOf(context).scale(1);
      final cols = c.maxWidth / scale < 300 ? 1 : 2;
      final rows = <Widget>[];
      for (var i = 0; i < children.length; i += cols) {
        final slice = children.sublist(i, (i + cols).clamp(0, children.length));
        rows.add(Padding(
          padding: EdgeInsets.only(bottom: gap),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var j = 0; j < cols; j++) ...[
                  if (j > 0) SizedBox(width: gap),
                  Expanded(child: j < slice.length ? slice[j] : const SizedBox()),
                ],
              ],
            ),
          ),
        ));
      }
      return Column(children: rows);
    });
  }
}

// ---------------------------------------------------------------------------
// The RideCard itself, drawn like a boarding pass

class RideTicket extends StatelessWidget {
  const RideTicket({
    super.key,
    required this.s,
    required this.profile,
    required this.trip,
    this.full = false,
    this.onTimeTap,
    this.footer,
    this.notchColor = RC.ground,
  });

  final S s;
  final PassengerProfile profile;
  final TripUpdate trip;

  /// Driver version: larger, with mobility aid and communication need.
  final bool full;
  final VoidCallback? onTimeTap;
  final Widget? footer;

  /// Colour of the page behind the ticket, used for the punched notches.
  final Color notchColor;

  @override
  Widget build(BuildContext context) {
    final time = formatTime(trip.pickupHour, trip.pickupMinute);
    final needs = TodayNeed.values.where(trip.needs.contains).toList();

    return Semantics(
      container: true,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(26),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Top: who and when.
            Container(
              color: RC.navy,
              padding: const EdgeInsets.fromLTRB(22, 20, 22, 22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.badge_outlined, color: Colors.white70, size: 18),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(s.rideToday,
                            style: const TextStyle(color: Colors.white70, fontSize: 14)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: Text(profile.firstName,
                            style: display(full ? 40 : 34, color: Colors.white)),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Align(
                          alignment: Alignment.bottomRight,
                          child: _TimeBlock(s: s, time: time, big: full, onTap: onTimeTap),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Padding(
                        padding: EdgeInsets.only(top: 1),
                        child: Icon(Icons.place_rounded, color: Colors.white, size: 20),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text.rich(
                          TextSpan(children: [
                            TextSpan(
                                text: trip.pickupPlace,
                                style: const TextStyle(fontWeight: FontWeight.w700)),
                            TextSpan(
                                text: '\n${trip.pickupDetail}',
                                style: const TextStyle(color: Colors.white70)),
                          ]),
                          style: const TextStyle(color: Colors.white, fontSize: 16, height: 1.35),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            _Perforation(top: RC.navy, bottom: RC.panel, notch: notchColor),
            // Bottom: how to help.
            Container(
              color: RC.panel,
              padding: const EdgeInsets.fromLTRB(18, 6, 18, 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _HelpBand(s: s, help: profile.boardingHelp, big: full),
                  if (full &&
                      (profile.mobilityAid != MobilityAid.none ||
                          profile.communication != CommunicationNeed.none)) ...[
                    const SizedBox(height: 14),
                    if (profile.mobilityAid != MobilityAid.none)
                      _FactRow(
                          icon: aidIcon(profile.mobilityAid),
                          label: s.mobilityAid,
                          value: s.aid(profile.mobilityAid)),
                    if (profile.communication != CommunicationNeed.none)
                      _FactRow(
                          icon: Icons.chat_bubble_outline_rounded,
                          label: s.communicationNeed,
                          value: s.comm(profile.communication)),
                  ],
                  const SizedBox(height: 16),
                  Text(s.todaysNeeds,
                      style: small.copyWith(fontWeight: FontWeight.w700, color: RC.ink)),
                  const SizedBox(height: 10),
                  if (needs.isEmpty)
                    Text(s.noExtraNeeds, style: body)
                  else if (full)
                    _NeedChecklist(s: s, needs: needs)
                  else
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [for (final n in needs) _NeedChip(s: s, need: n, big: full)],
                    ),
                  if (trip.note.trim().isNotEmpty) ...[
                    const SizedBox(height: 16),
                    _NoteBlock(s: s, note: trip.note.trim(), big: full),
                  ],
                  if (footer != null) ...[const SizedBox(height: 14), footer!],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TimeBlock extends StatelessWidget {
  const _TimeBlock({required this.s, required this.time, required this.big, this.onTap});
  final S s;
  final String time;
  final bool big;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(s.pickup, style: const TextStyle(color: Colors.white70, fontSize: 14)),
        // Already the largest text on screen: shrink to fit at huge text sizes.
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(time,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: big ? 40 : 34,
                    fontWeight: FontWeight.w700,
                    height: 1.1,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  )),
              if (onTap != null) ...[
                const SizedBox(width: 6),
                const Icon(Icons.edit_rounded, color: Colors.white70, size: 20),
              ],
            ],
          ),
        ),
      ],
    );
    if (onTap == null) return content;
    return Semantics(
      button: true,
      label: '${s.changeTime}, $time',
      excludeSemantics: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(padding: const EdgeInsets.all(4), child: content),
      ),
    );
  }
}

/// Dashed tear line with punched half-circles at both edges.
class _Perforation extends StatelessWidget {
  const _Perforation({required this.top, required this.bottom, required this.notch});
  final Color top;
  final Color bottom;
  final Color notch;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 28,
      child: CustomPaint(painter: _PerforationPainter(top, bottom, notch)),
    );
  }
}

class _PerforationPainter extends CustomPainter {
  _PerforationPainter(this.top, this.bottom, this.notch);
  final Color top;
  final Color bottom;
  final Color notch;

  @override
  void paint(Canvas canvas, Size size) {
    final mid = size.height / 2;
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, mid), Paint()..color = top);
    canvas.drawRect(Rect.fromLTWH(0, mid, size.width, size.height - mid), Paint()..color = bottom);
    final dash = Paint()
      ..color = Colors.white.withValues(alpha: 0.9)
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    const r = 14.0;
    for (double x = r + 10; x < size.width - r - 10; x += 12) {
      canvas.drawLine(Offset(x, mid), Offset(x + 5, mid), dash);
    }
    final hole = Paint()..color = notch;
    canvas.drawCircle(Offset(0, mid), r, hole);
    canvas.drawCircle(Offset(size.width, mid), r, hole);
  }

  @override
  bool shouldRepaint(_PerforationPainter old) =>
      old.top != top || old.bottom != bottom || old.notch != notch;
}

class _HelpBand extends StatelessWidget {
  const _HelpBand({required this.s, required this.help, required this.big});
  final S s;
  final BoardingHelp help;
  final bool big;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(big ? 18 : 14),
      decoration: BoxDecoration(
        color: RC.greenPanel,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: RC.green.withValues(alpha: 0.35), width: 1.5),
      ),
      child: Row(
        children: [
          Container(
            width: big ? 64 : 52,
            height: big ? 64 : 52,
            decoration: const BoxDecoration(color: RC.green, shape: BoxShape.circle),
            child: Icon(helpIcon(help), color: Colors.white, size: big ? 38 : 30),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(s.help(help), style: display(big ? 28 : 22, color: RC.green)),
                const SizedBox(height: 4),
                Text(s.helpDetail(help), style: body.copyWith(fontSize: big ? 17 : 15)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FactRow extends StatelessWidget {
  const _FactRow({required this.icon, required this.label, required this.value});
  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
            child: Icon(icon, color: RC.navy, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: small),
                Text(value, style: strong.copyWith(fontSize: 17)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Driver version of today's needs: a checklist that reads top to bottom.
class _NeedChecklist extends StatelessWidget {
  const _NeedChecklist({required this.s, required this.needs});
  final S s;
  final List<TodayNeed> needs;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18)),
      child: Column(
        children: [
          for (var i = 0; i < needs.length; i++) ...[
            if (i > 0) const Divider(indent: 66, endIndent: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: const BoxDecoration(color: RC.panel, shape: BoxShape.circle),
                    child: Icon(needIcon(needs[i]), color: RC.navy, size: 24),
                  ),
                  const SizedBox(width: 12),
                  Expanded(child: Text(s.need(needs[i]), style: strong)),
                  const SizedBox(width: 8),
                  const Icon(Icons.check_rounded, color: RC.green, size: 22),
                  const SizedBox(width: 4),
                  Text(s.yes, style: strong.copyWith(color: RC.green, fontSize: 16)),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// The passenger's own note, shown exactly as written.
class _NoteBlock extends StatelessWidget {
  const _NoteBlock({required this.s, required this.note, required this.big});
  final S s;
  final String note;
  final bool big;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: RC.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.format_quote_rounded, color: RC.navy, size: 22),
              const SizedBox(width: 6),
              Expanded(
                child: Text(s.passengerNote,
                    style: small.copyWith(fontWeight: FontWeight.w700, color: RC.ink)),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(note, style: body.copyWith(fontSize: big ? 19 : 17, height: 1.35)),
          const SizedBox(height: 8),
          Text(s.ownWords, style: small.copyWith(fontSize: 13)),
        ],
      ),
    );
  }
}

class _NeedChip extends StatelessWidget {
  const _NeedChip({required this.s, required this.need, required this.big});
  final S s;
  final TodayNeed need;
  final bool big;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: big ? 12 : 10, vertical: big ? 10 : 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(40),
        border: Border.all(color: RC.line),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(needIcon(need), size: big ? 24 : 18, color: RC.navy),
          const SizedBox(width: 6),
          Flexible(
            child: Text(s.need(need),
                style:
                    TextStyle(fontSize: big ? 17 : 14, fontWeight: FontWeight.w700, color: RC.ink)),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Option picker

/// Bottom sheet with large options. Returns the chosen value.
Future<T?> pickOption<T>({
  required BuildContext context,
  required String title,
  required List<T> options,
  required T current,
  required String Function(T) label,
  IconData Function(T)? icon,
  String Function(T)? detail,
}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    shape:
        const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
    builder: (context) => SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Text(title, style: display(26)),
            ),
            for (final o in options)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _OptionTile(
                  selected: o == current,
                  icon: icon?.call(o),
                  title: label(o),
                  detail: detail?.call(o),
                  onTap: () => Navigator.pop(context, o),
                ),
              ),
          ],
        ),
      ),
    ),
  );
}

class _OptionTile extends StatelessWidget {
  const _OptionTile({
    required this.selected,
    required this.title,
    required this.onTap,
    this.icon,
    this.detail,
  });
  final bool selected;
  final String title;
  final String? detail;
  final IconData? icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      selected: selected,
      button: true,
      child: Material(
        color: selected ? RC.panel : Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: selected ? RC.navy : RC.line, width: selected ? 2 : 1.5),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            child: Row(
              children: [
                if (icon != null) ...[
                  Icon(icon, color: RC.navy, size: 28),
                  const SizedBox(width: 14),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: strong),
                      if (detail != null) ...[
                        const SizedBox(height: 2),
                        Text(detail!, style: body.copyWith(fontSize: 15, color: RC.muted)),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Icon(
                  selected ? Icons.radio_button_checked_rounded : Icons.radio_button_off_rounded,
                  color: selected ? RC.navy : RC.muted,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
