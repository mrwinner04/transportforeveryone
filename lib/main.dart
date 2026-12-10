import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app_state.dart';
import 'models.dart';
import 'screens/driver_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/status_screen.dart';
import 'screens/today_screen.dart';
import 'strings.dart';
import 'theme.dart';

void main() {
  runApp(RideCardApp(state: AppState()));
}

class RideCardApp extends StatelessWidget {
  const RideCardApp({super.key, required this.state});
  final AppState state;

  @override
  Widget build(BuildContext context) {
    return AppScope(
      state: state,
      child: MaterialApp(
        title: 'RideCard',
        debugShowCheckedModeBanner: false,
        theme: buildTheme(),
        home: const HomeShell(),
      ),
    );
  }
}

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _tab = 0; // 0 profile, 1 today, 2 status

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final s = S(state.lang);

    final Widget body;
    if (state.driverMode) {
      body = const DriverScreen(key: ValueKey('driver'));
    } else {
      body = switch (_tab) {
        0 => const ProfileScreen(key: ValueKey('profile')),
        1 => TodayScreen(key: const ValueKey('today'), onSent: () => setState(() => _tab = 2)),
        _ =>
          StatusScreen(key: const ValueKey('status'), onGoToToday: () => setState(() => _tab = 1)),
      };
    }

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: RC.ground,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        body: Column(
          children: [
            // Chrome is capped at 1.3x text so the content keeps the screen;
            // the content itself scrolls and follows the full system text size.
            MediaQuery.withClampedTextScaling(
              maxScaleFactor: 1.3,
              child: _Header(state: state, s: s),
            ),
            Expanded(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                child: body,
              ),
            ),
          ],
        ),
        bottomNavigationBar: state.driverMode
            ? null
            : MediaQuery.withClampedTextScaling(
                maxScaleFactor: 1.3,
                child: DecoratedBox(
                  decoration: const BoxDecoration(
                    border: Border(top: BorderSide(color: RC.line)),
                  ),
                  child: NavigationBar(
                    selectedIndex: _tab,
                    onDestinationSelected: (i) => setState(() => _tab = i),
                    destinations: [
                      NavigationDestination(
                        icon: const Icon(Icons.person_outline_rounded),
                        selectedIcon: const Icon(Icons.person_rounded),
                        label: s.tabProfile,
                      ),
                      NavigationDestination(
                        icon: const Icon(Icons.event_outlined),
                        selectedIcon: const Icon(Icons.event_rounded),
                        label: s.tabToday,
                      ),
                      NavigationDestination(
                        icon: Badge(
                          isLabelVisible: state.status == CardStatus.seen,
                          backgroundColor: RC.green,
                          smallSize: 10,
                          child: const Icon(Icons.info_outline_rounded),
                        ),
                        selectedIcon: const Icon(Icons.info_rounded),
                        label: s.tabStatus,
                      ),
                    ],
                  ),
                ),
              ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.state, required this.s});
  final AppState state;
  final S s;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: RC.navy,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 10, 8, 18),
          child: Column(
            children: [
              Row(
                children: [
                  const _LogoMark(),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('RideCard', style: display(26, color: Colors.white)),
                        Text(s.appSubtitle,
                            style: const TextStyle(color: Colors.white70, fontSize: 14)),
                      ],
                    ),
                  ),
                  _LangPill(state: state, s: s),
                  PopupMenuButton<String>(
                    icon: const Icon(Icons.more_vert_rounded, color: Colors.white),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    color: RC.ground,
                    onSelected: (_) {
                      state.reset();
                      ScaffoldMessenger.of(context)
                          .showSnackBar(SnackBar(content: Text(s.resetDone)));
                    },
                    itemBuilder: (_) => [
                      PopupMenuItem(
                        value: 'reset',
                        child: Row(
                          children: [
                            const Icon(Icons.restart_alt_rounded, color: RC.navy),
                            const SizedBox(width: 10),
                            Text(s.resetDemo),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Padding(
                padding: const EdgeInsets.only(right: 12),
                child: _RoleSwitch(state: state, s: s),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A small card with a check: the RideCard mark.
class _LogoMark extends StatelessWidget {
  const _LogoMark();

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Container(
        width: 42,
        height: 42,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Icon(Icons.badge_rounded, color: RC.navy, size: 26),
      ),
    );
  }
}

/// EN / NL switch. The active language is bold and underlined, so it is not
/// shown by colour alone.
class _LangPill extends StatelessWidget {
  const _LangPill({required this.state, required this.s});
  final AppState state;
  final S s;

  @override
  Widget build(BuildContext context) {
    Widget part(String text, bool active) => Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: active ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            text,
            style: TextStyle(
              color: active ? RC.navy : Colors.white,
              fontWeight: active ? FontWeight.w700 : FontWeight.w400,
              decoration: active ? TextDecoration.underline : null,
              decorationColor: RC.navy,
              fontSize: 15,
            ),
          ),
        );

    return Semantics(
      button: true,
      label: s.switchLanguage,
      excludeSemantics: true,
      child: Material(
        color: Colors.white.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(24),
        child: InkWell(
          borderRadius: BorderRadius.circular(24),
          onTap: state.toggleLang,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 44),
            child: Padding(
              padding: const EdgeInsets.all(4),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  part('EN', state.lang == AppLang.en),
                  part('NL', state.lang == AppLang.nl),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Passenger / Driver switch with a sliding thumb. In the prototype both
/// roles share one device.
class _RoleSwitch extends StatelessWidget {
  const _RoleSwitch({required this.state, required this.s});
  final AppState state;
  final S s;

  @override
  Widget build(BuildContext context) {
    final driver = state.driverMode;
    Widget option(bool value, IconData icon, String text) {
      final active = driver == value;
      return Expanded(
        child: Semantics(
          button: true,
          selected: active,
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: () => state.setDriverMode(value),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(icon, size: 22, color: active ? RC.navy : Colors.white),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      text,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: active ? RC.navy : Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: AnimatedAlign(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOutCubic,
              alignment: driver ? Alignment.centerRight : Alignment.centerLeft,
              child: FractionallySizedBox(
                widthFactor: 0.5,
                heightFactor: 1,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
            ),
          ),
          Material(
            color: Colors.transparent,
            child: Row(
              children: [
                option(false, Icons.person_rounded, s.passenger),
                option(true, Icons.directions_car_rounded, s.driver),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
