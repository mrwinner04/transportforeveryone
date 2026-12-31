/// Data model for RideCard.
///
/// Privacy by design: we store what help is needed, never the medical
/// condition. Every value here is a practical assistance need.
library;

enum AppLang { en, nl }

enum MobilityAid { none, walkingStick, rollator, manualWheelchair, electricWheelchair }

/// Boarding help levels, from none to escort from door to vehicle.
enum BoardingHelp { none, armSupport, physicalHelp, doorEscort }

enum CommunicationNeed { none, shortSentences, speakSlowly, hardOfHearing }

/// Quick toggles for today's trip update.
enum TodayNeed {
  physicalHelp,
  wheelchairAccessible,
  quietEnvironment,
  extraTime,
  tiredToday,
  balanceWorse,
}

class PassengerProfile {
  String firstName;
  MobilityAid mobilityAid;
  BoardingHelp boardingHelp;
  CommunicationNeed communication;
  AppLang preferredLanguage;

  PassengerProfile({
    required this.firstName,
    required this.mobilityAid,
    required this.boardingHelp,
    required this.communication,
    required this.preferredLanguage,
  });

  PassengerProfile copy() => PassengerProfile(
        firstName: firstName,
        mobilityAid: mobilityAid,
        boardingHelp: boardingHelp,
        communication: communication,
        preferredLanguage: preferredLanguage,
      );
}

class TripUpdate {
  String pickupPlace;
  String pickupDetail;
  int pickupHour;
  int pickupMinute;

  /// Optional note in the passenger's own words. Shown to the driver as
  /// written: never machine-translated.
  String note;
  final Set<TodayNeed> needs;

  TripUpdate({
    required this.pickupPlace,
    required this.pickupDetail,
    required this.pickupHour,
    required this.pickupMinute,
    this.note = '',
    required this.needs,
  });

  TripUpdate copy() => TripUpdate(
        pickupPlace: pickupPlace,
        pickupDetail: pickupDetail,
        pickupHour: pickupHour,
        pickupMinute: pickupMinute,
        note: note,
        needs: {...needs},
      );
}

/// Status of the card for today's trip.
enum CardStatus { draft, sent, seen }
