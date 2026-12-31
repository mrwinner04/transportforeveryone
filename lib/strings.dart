import 'models.dart';

/// All UI text in English and Dutch. Short, pre-verified phrases only:
/// no free-text machine translation (see the roadmap, step 4).
class S {
  const S(this.lang);
  final AppLang lang;

  bool get _nl => lang == AppLang.nl;
  String _t(String en, String nl) => _nl ? nl : en;

  /// BCP-47 code for text-to-speech.
  String get ttsLocale => _nl ? 'nl-NL' : 'en-US';

  // App bar
  String get appSubtitle => _t('Accessible transport', 'Toegankelijk vervoer');
  String get passenger => _t('Passenger', 'Passagier');
  String get driver => _t('Driver', 'Chauffeur');
  String get switchLanguage => _t('Switch to Dutch', 'Wissel naar Engels');
  String get resetDemo => _t('Reset demo data', 'Demogegevens herstellen');
  String get resetDone => _t('Demo data restored', 'Demogegevens hersteld');

  // Bottom navigation
  String get tabProfile => _t('Profile', 'Profiel');
  String get tabToday => _t('Today', 'Vandaag');
  String get tabStatus => _t('Status', 'Status');

  // Screen 1: profile
  String get profileTitle => _t('Passenger profile', 'Passagiersprofiel');
  String get profileSubtitle =>
      _t('Set once. Used for every trip.', 'Eén keer invullen. Voor elke rit.');
  String get firstName => _t('First name', 'Voornaam');
  String get mobilityAid => _t('Mobility aid', 'Hulpmiddel');
  String get boardingHelp => _t('Boarding help', 'Hulp bij instappen');
  String get communicationNeed => _t('Communication need', 'Communicatie');
  String get language => _t('Language', 'Taal');
  String get privacyNote => _t('Privacy note', 'Privacy');
  String get privacyNoteBody => _t(
        'We store what help you need, not your medical condition. '
            'This is shared only with your driver for today\'s trip.',
        'We bewaren welke hulp je nodig hebt, niet je aandoening. '
            'Dit ziet alleen je chauffeur, alleen voor de rit van vandaag.',
      );
  String get save => _t('Save', 'Opslaan');
  String get cancel => _t('Cancel', 'Annuleren');
  String get edit => _t('Edit', 'Wijzigen');

  String aid(MobilityAid a) => switch (a) {
        MobilityAid.none => _t('None', 'Geen'),
        MobilityAid.walkingStick => _t('Walking stick', 'Wandelstok'),
        MobilityAid.rollator => _t('Rollator', 'Rollator'),
        MobilityAid.manualWheelchair => _t('Manual wheelchair', 'Handbewogen rolstoel'),
        MobilityAid.electricWheelchair => _t('Electric wheelchair', 'Elektrische rolstoel'),
      };

  String help(BoardingHelp h) => switch (h) {
        BoardingHelp.none => _t('No help needed', 'Geen hulp nodig'),
        BoardingHelp.armSupport => _t('Arm to lean on', 'Arm om op te steunen'),
        BoardingHelp.physicalHelp => _t('Physical help', 'Lichamelijke hulp'),
        BoardingHelp.doorEscort => _t('Escort from door', 'Begeleiden vanaf deur'),
      };

  String helpDetail(BoardingHelp h) => switch (h) {
        BoardingHelp.none => _t('Passenger boards on their own.', 'Passagier stapt zelf in.'),
        BoardingHelp.armSupport =>
          _t('Offer an arm when boarding.', 'Bied een arm aan bij het instappen.'),
        BoardingHelp.physicalHelp => _t('Passenger needs help boarding and exiting.',
            'Passagier heeft hulp nodig bij in- en uitstappen.'),
        BoardingHelp.doorEscort => _t('Walk with the passenger from the front door to the vehicle.',
            'Loop mee van de voordeur naar het voertuig.'),
      };

  String comm(CommunicationNeed c) => switch (c) {
        CommunicationNeed.none => _t('No special need', 'Geen bijzonderheden'),
        CommunicationNeed.shortSentences => _t('Prefer short sentences', 'Liever korte zinnen'),
        CommunicationNeed.speakSlowly => _t('Please speak slowly', 'Graag langzaam praten'),
        CommunicationNeed.hardOfHearing => _t('Hard of hearing', 'Slechthorend'),
      };

  String langName(AppLang l) => switch (l) {
        AppLang.en => 'English',
        AppLang.nl => 'Nederlands',
      };

  // Screen 2: today's trip
  String get todayTitle => _t('Today\'s trip', 'Rit van vandaag');
  String get todaySubtitle =>
      _t('Update your needs for today.', 'Geef je wensen voor vandaag door.');
  String get pickupLocation => _t('Pickup location', 'Ophaaladres');
  String get plannedPickup => _t('Planned pickup time', 'Geplande ophaaltijd');
  String get needsToday => _t('My needs today', 'Mijn wensen vandaag');
  String get needsTodayHint =>
      _t('Tap to change. Shared with your driver.', 'Tik om te wijzigen. Je chauffeur ziet dit.');
  String get yes => _t('Yes', 'Ja');
  String get no => _t('No', 'Nee');
  String get sendToDriver => _t('Send to driver', 'Stuur naar chauffeur');
  String get sendAgain => _t('Send update to driver', 'Stuur wijziging naar chauffeur');
  String get alreadySent => _t('Sent. Nothing changed since.', 'Verstuurd. Niets gewijzigd.');
  String get changedSinceSent =>
      _t('You changed something. Send it again.', 'Je hebt iets gewijzigd. Stuur het opnieuw.');

  String need(TodayNeed n) => switch (n) {
        TodayNeed.physicalHelp => _t('Physical help', 'Lichamelijke hulp'),
        TodayNeed.wheelchairAccessible => _t('Wheelchair accessible', 'Rolstoeltoegankelijk'),
        TodayNeed.quietEnvironment => _t('Quiet environment', 'Rustige omgeving'),
        TodayNeed.extraTime => _t('Extra time needed', 'Extra tijd nodig'),
        TodayNeed.tiredToday => _t('Tired today', 'Vandaag vermoeid'),
        TodayNeed.balanceWorse => _t('Balance is worse today', 'Evenwicht slechter vandaag'),
      };

  // Card and redesign copy
  String get yourCard => _t('Your RideCard', 'Jouw RideCard');
  String get livePreview =>
      _t('Live preview of what your driver sees.', 'Zo ziet je chauffeur het, live.');
  String get rideToday => _t('Ride today', 'Rit vandaag');
  String get howToday => _t('How are you today?', 'Hoe gaat het vandaag?');
  String get changeTime => _t('Change time', 'Tijd wijzigen');
  String get whatDriverGot => _t('What your driver received', 'Wat je chauffeur heeft gekregen');
  String get on => _t('On', 'Aan');
  String get off => _t('Off', 'Uit');
  String get pickup => _t('Pickup', 'Ophalen');
  String get yourDetails => _t('Your details', 'Jouw gegevens');

  // Note for the driver, with speech-to-text
  String get noteTitle => _t('Note for your driver', 'Bericht voor je chauffeur');
  String get noteHint => _t('Optional. Type or tap the microphone and speak.',
      'Optioneel. Typ of tik op de microfoon en spreek.');
  String get notePlaceholder => _t('For example: I\'m waiting inside by the lift.',
      'Bijvoorbeeld: Ik wacht binnen bij de lift.');
  String get speak => _t('Speak', 'Inspreken');
  String get listening => _t('Listening… tap to stop', 'Luistert… tik om te stoppen');
  String get clearNote => _t('Clear note', 'Bericht wissen');
  String get micUnavailable => _t(
        'Speech input is not available here. You can still type.',
        'Spraakinvoer werkt hier niet. Je kunt wel typen.',
      );
  String get micDenied => _t(
        'Microphone access was not allowed. You can still type.',
        'Geen toegang tot de microfoon. Je kunt wel typen.',
      );
  String get micNoBrowser => _t(
        'This browser can\'t turn speech into text. Use Chrome on Android or Safari on iPhone, or type.',
        'Deze browser zet spraak niet om in tekst. Gebruik Chrome op Android of Safari op iPhone, of typ.',
      );
  String get micNoDevice => _t(
        'No microphone found. You can still type.',
        'Geen microfoon gevonden. Je kunt wel typen.',
      );
  String get micNoNetwork => _t(
        'Speech input needs an internet connection. You can still type.',
        'Spraakinvoer heeft internet nodig. Je kunt wel typen.',
      );
  String get micNoLanguage => _t(
        'Speech input in this language isn\'t available here. Try switching EN/NL, or type.',
        'Spraakinvoer in deze taal werkt hier niet. Wissel EN/NL of typ.',
      );
  String get passengerNote => _t('Passenger\'s note', 'Bericht van de passagier');
  String get ownWords => _t('Own words, not translated', 'Eigen woorden, niet vertaald');

  // Screen 3: driver view
  String get todaysPassenger => _t('Today\'s passenger', 'Passagier van vandaag');
  String get noCardYet => _t('No card yet', 'Nog geen kaart');
  String get noCardYetBody => _t(
        'The passenger has not sent today\'s card yet.',
        'De passagier heeft de kaart van vandaag nog niet gestuurd.',
      );
  String get todaysNeeds => _t('Today\'s needs', 'Wensen vandaag');
  String get noExtraNeeds => _t('No extra needs today', 'Geen extra wensen vandaag');
  String get readAloud => _t('Read aloud', 'Voorlezen');
  String get stopReading => _t('Stop', 'Stop');
  String get gotIt => _t('Got it', 'Begrepen');
  String confirmedAt(String time) => _t('Confirmed at $time', 'Bevestigd om $time');
  String get newVersionPending => _t(
        'The passenger is changing the card. Wait for the update.',
        'De passagier past de kaart aan. Wacht op de wijziging.',
      );

  // Screen 4: status
  String get statusTitle => _t('Passenger status', 'Status');
  String get statusSubtitle =>
      _t('See whether your driver has your card.', 'Zie of je chauffeur je kaart heeft.');
  String get sent => _t('Sent', 'Verstuurd');
  String get notSentYet => _t('Not sent yet', 'Nog niet verstuurd');
  String get sentBody =>
      _t('Your card has been sent to your driver.', 'Je kaart is naar je chauffeur gestuurd.');
  String get notSentBody => _t(
      'Go to Today and tap "Send to driver".', 'Ga naar Vandaag en tik op "Stuur naar chauffeur".');
  String get driverSawIt => _t('Driver saw it', 'Chauffeur heeft het gezien');
  String get waitingForDriver => _t('Waiting for driver', 'Wacht op chauffeur');
  String get waitingBody => _t('You will see the time here when the driver confirms.',
      'Hier zie je de tijd zodra de chauffeur bevestigt.');
  String get today => _t('Today', 'Vandaag');
  String get privacyMatters => _t('Your privacy matters', 'Je privacy telt');
  String get privacyMattersBody => _t(
        'Your information is shared only with your driver for today\'s trip.',
        'Je gegevens zijn alleen zichtbaar voor je chauffeur, voor de rit van vandaag.',
      );
  String get goToToday => _t('Go to Today', 'Naar Vandaag');

  /// Text the driver's phone reads aloud.
  String speech(PassengerProfile p, TripUpdate t, String time) {
    final needs = t.needs.map(need).join('. ');
    final parts = <String>[
      _t('Passenger ${p.firstName}, pickup at $time.',
          'Passagier ${p.firstName}, ophalen om $time.'),
      helpDetail(p.boardingHelp),
      if (p.mobilityAid != MobilityAid.none) '$mobilityAid: ${aid(p.mobilityAid)}.',
      if (p.communication != CommunicationNeed.none) '${comm(p.communication)}.',
      if (t.needs.isNotEmpty) '$todaysNeeds: $needs.' else '$noExtraNeeds.',
      if (t.note.trim().isNotEmpty) '$passengerNote: ${t.note.trim()}',
    ];
    return parts.join(' ');
  }
}
