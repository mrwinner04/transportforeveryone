import 'package:flutter/material.dart';

import '../app_state.dart';
import '../models.dart';
import '../strings.dart';
import '../theme.dart';
import '../widgets.dart';

/// Screen 1: permanent passenger profile, set once and reused every trip.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final s = S(state.lang);
    final p = state.profile;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
      children: [
        PageTitle(s.profileTitle, subtitle: s.profileSubtitle),
        _IdentityCard(s: s, state: state),
        SectionTitle(s.yourDetails),
        SettingsGroup(children: [
          SettingsRow(
            icon: aidIcon(p.mobilityAid),
            label: s.mobilityAid,
            value: s.aid(p.mobilityAid),
            onTap: () async {
              final v = await pickOption(
                context: context,
                title: s.mobilityAid,
                options: MobilityAid.values,
                current: p.mobilityAid,
                label: s.aid,
                icon: aidIcon,
              );
              if (v != null) state.edit(() => p.mobilityAid = v);
            },
          ),
          SettingsRow(
            icon: helpIcon(p.boardingHelp),
            label: s.boardingHelp,
            value: s.help(p.boardingHelp),
            detail: s.helpDetail(p.boardingHelp),
            onTap: () async {
              final v = await pickOption(
                context: context,
                title: s.boardingHelp,
                options: BoardingHelp.values,
                current: p.boardingHelp,
                label: s.help,
                detail: s.helpDetail,
                icon: helpIcon,
              );
              if (v != null) state.edit(() => p.boardingHelp = v);
            },
          ),
          SettingsRow(
            icon: Icons.chat_bubble_outline_rounded,
            label: s.communicationNeed,
            value: s.comm(p.communication),
            onTap: () async {
              final v = await pickOption(
                context: context,
                title: s.communicationNeed,
                options: CommunicationNeed.values,
                current: p.communication,
                label: s.comm,
              );
              if (v != null) state.edit(() => p.communication = v);
            },
          ),
          SettingsRow(
            icon: Icons.translate_rounded,
            label: s.language,
            value: s.langName(p.preferredLanguage),
            onTap: () async {
              final v = await pickOption(
                context: context,
                title: s.language,
                options: AppLang.values,
                current: p.preferredLanguage,
                label: s.langName,
              );
              if (v != null) {
                state.edit(() => p.preferredLanguage = v);
                state.setLang(v);
              }
            },
          ),
        ]),
        const SizedBox(height: 16),
        NotePanel(
          icon: Icons.shield_outlined,
          title: s.privacyNote,
          text: s.privacyNoteBody,
        ),
      ],
    );
  }
}

/// Large name card with the passenger's initial; tap to edit the name.
class _IdentityCard extends StatelessWidget {
  const _IdentityCard({required this.s, required this.state});
  final S s;
  final AppState state;

  @override
  Widget build(BuildContext context) {
    final p = state.profile;
    final initial = p.firstName.isEmpty ? '?' : p.firstName.characters.first.toUpperCase();
    return Material(
      color: RC.navy,
      borderRadius: BorderRadius.circular(26),
      child: InkWell(
        borderRadius: BorderRadius.circular(26),
        onTap: () => _editName(context),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              Container(
                width: 68,
                height: 68,
                alignment: Alignment.center,
                decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                child: Text(initial, style: display(34)),
              ),
              const SizedBox(width: 18),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(s.firstName, style: const TextStyle(color: Colors.white70, fontSize: 14)),
                    const SizedBox(height: 2),
                    Text(p.firstName, style: display(32, color: Colors.white)),
                  ],
                ),
              ),
              Semantics(
                label: s.edit,
                child: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.14),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.edit_rounded, color: Colors.white, size: 22),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _editName(BuildContext context) async {
    final controller = TextEditingController(text: state.profile.firstName);
    final name = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
        title: Text(s.firstName, style: display(26)),
        content: TextField(
          controller: controller,
          autofocus: true,
          textCapitalization: TextCapitalization.words,
          style: const TextStyle(fontSize: 20),
          decoration: InputDecoration(
            filled: true,
            fillColor: RC.panel,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide.none,
            ),
          ),
          onSubmitted: (v) => Navigator.pop(context, v),
        ),
        actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text(s.cancel)),
          FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size(110, 52)),
            onPressed: () => Navigator.pop(context, controller.text),
            child: Text(s.save),
          ),
        ],
      ),
    );
    controller.dispose();
    final trimmed = name?.trim() ?? '';
    if (trimmed.isNotEmpty) state.edit(() => state.profile.firstName = trimmed);
  }
}
