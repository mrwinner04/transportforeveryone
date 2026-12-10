import 'package:flutter/widgets.dart';

import 'models.dart';

/// Holds everything in memory. Both roles (passenger and driver) share this
/// state on one device: that is how the prototype simulates the loop.
/// Nothing is saved: the mock data reloads on every launch.
class AppState extends ChangeNotifier {
  AppState() {
    reset();
  }

  AppLang lang = AppLang.en;
  bool driverMode = false;

  late PassengerProfile profile;
  late TripUpdate trip;

  /// What the driver sees: a copy taken when the passenger taps Send.
  PassengerProfile? sentProfile;
  TripUpdate? sentTrip;

  CardStatus status = CardStatus.draft;
  DateTime? sentAt;
  DateTime? seenAt;

  /// True when the passenger changed something after the card was sent.
  bool get hasUnsentChanges => _dirtyAfterSend;
  bool _dirtyAfterSend = false;

  void reset() {
    profile = PassengerProfile(
      firstName: 'Sara',
      mobilityAid: MobilityAid.manualWheelchair,
      boardingHelp: BoardingHelp.physicalHelp,
      communication: CommunicationNeed.shortSentences,
      preferredLanguage: AppLang.en,
    );
    trip = TripUpdate(
      pickupPlace: 'Eindhoven University',
      pickupDetail: 'Laplace building, Main entrance',
      pickupHour: 14,
      pickupMinute: 30,
      needs: {
        TodayNeed.physicalHelp,
        TodayNeed.wheelchairAccessible,
        TodayNeed.quietEnvironment,
        TodayNeed.extraTime,
      },
    );
    sentProfile = null;
    sentTrip = null;
    status = CardStatus.draft;
    sentAt = null;
    seenAt = null;
    _dirtyAfterSend = false;
    notifyListeners();
  }

  void setLang(AppLang value) {
    lang = value;
    notifyListeners();
  }

  void toggleLang() => setLang(lang == AppLang.en ? AppLang.nl : AppLang.en);

  void setDriverMode(bool value) {
    driverMode = value;
    notifyListeners();
  }

  /// Apply a change to the profile or trip. If the card was already sent,
  /// the driver's confirmation no longer covers it, so it must be resent.
  void edit(VoidCallback change) {
    change();
    if (status != CardStatus.draft) {
      _dirtyAfterSend = true;
    }
    notifyListeners();
  }

  void toggleNeed(TodayNeed need) => edit(() {
        if (!trip.needs.remove(need)) trip.needs.add(need);
      });

  void sendCard() {
    sentProfile = profile.copy();
    sentTrip = trip.copy();
    status = CardStatus.sent;
    sentAt = DateTime.now();
    seenAt = null;
    _dirtyAfterSend = false;
    notifyListeners();
  }

  void driverConfirm() {
    if (status == CardStatus.draft) return;
    status = CardStatus.seen;
    seenAt = DateTime.now();
    notifyListeners();
  }
}

/// Makes [AppState] available to the widget tree and rebuilds dependents.
class AppScope extends InheritedNotifier<AppState> {
  const AppScope({super.key, required AppState state, required super.child})
      : super(notifier: state);

  static AppState of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppScope>()!.notifier!;
}
