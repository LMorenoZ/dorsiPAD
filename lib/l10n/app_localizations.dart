import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_es.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates = <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('es')
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'DorsiPAD'**
  String get appTitle;

  /// No description provided for @smartDorsiflexion.
  ///
  /// In en, this message translates to:
  /// **'Smart Dorsiflexion Training'**
  String get smartDorsiflexion;

  /// No description provided for @welcome.
  ///
  /// In en, this message translates to:
  /// **'Welcome'**
  String get welcome;

  /// No description provided for @enterYourData.
  ///
  /// In en, this message translates to:
  /// **'Enter your data to get started'**
  String get enterYourData;

  /// No description provided for @userName.
  ///
  /// In en, this message translates to:
  /// **'User Name'**
  String get userName;

  /// No description provided for @userNameHint.
  ///
  /// In en, this message translates to:
  /// **'E.g: John Doe'**
  String get userNameHint;

  /// No description provided for @userNameError.
  ///
  /// In en, this message translates to:
  /// **'Please enter your name'**
  String get userNameError;

  /// No description provided for @startSession.
  ///
  /// In en, this message translates to:
  /// **'Start Session'**
  String get startSession;

  /// Personalized greeting with user name
  ///
  /// In en, this message translates to:
  /// **'Hello, {name}!'**
  String hello(String name);

  /// Session name
  ///
  /// In en, this message translates to:
  /// **'Session: {sessionName}'**
  String session(String sessionName);

  /// No description provided for @availableCharts.
  ///
  /// In en, this message translates to:
  /// **'Available Charts'**
  String get availableCharts;

  /// No description provided for @distanceVsTime.
  ///
  /// In en, this message translates to:
  /// **'Distance vs Time'**
  String get distanceVsTime;

  /// No description provided for @rangeOfMotion.
  ///
  /// In en, this message translates to:
  /// **'Range of Motion'**
  String get rangeOfMotion;

  /// No description provided for @forceVsTime.
  ///
  /// In en, this message translates to:
  /// **'Force vs Time'**
  String get forceVsTime;

  /// No description provided for @forceEvolution.
  ///
  /// In en, this message translates to:
  /// **'Force Evolution'**
  String get forceEvolution;

  /// No description provided for @repetitionsVsTime.
  ///
  /// In en, this message translates to:
  /// **'Repetitions vs Time'**
  String get repetitionsVsTime;

  /// No description provided for @repProgress.
  ///
  /// In en, this message translates to:
  /// **'Reps Progress'**
  String get repProgress;

  /// No description provided for @power.
  ///
  /// In en, this message translates to:
  /// **'Power'**
  String get power;

  /// No description provided for @powerOfMovement.
  ///
  /// In en, this message translates to:
  /// **'Movement Power'**
  String get powerOfMovement;

  /// No description provided for @powerVsDistance.
  ///
  /// In en, this message translates to:
  /// **'Power vs Distance'**
  String get powerVsDistance;

  /// No description provided for @powerByFootPosition.
  ///
  /// In en, this message translates to:
  /// **'Power by Foot Position'**
  String get powerByFootPosition;

  /// No description provided for @description.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get description;

  /// No description provided for @statistics.
  ///
  /// In en, this message translates to:
  /// **'Statistics'**
  String get statistics;

  /// No description provided for @maximum.
  ///
  /// In en, this message translates to:
  /// **'Maximum'**
  String get maximum;

  /// No description provided for @minimum.
  ///
  /// In en, this message translates to:
  /// **'Minimum'**
  String get minimum;

  /// No description provided for @average.
  ///
  /// In en, this message translates to:
  /// **'Average'**
  String get average;

  /// No description provided for @standardDeviation.
  ///
  /// In en, this message translates to:
  /// **'Standard Deviation'**
  String get standardDeviation;

  /// No description provided for @previous.
  ///
  /// In en, this message translates to:
  /// **'Previous'**
  String get previous;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// Progress indicator between charts
  ///
  /// In en, this message translates to:
  /// **'Chart {current} of {total}'**
  String chartProgress(int current, int total);

  /// No description provided for @distanceVsTimeDesc.
  ///
  /// In en, this message translates to:
  /// **'Shows the range of motion over time'**
  String get distanceVsTimeDesc;

  /// No description provided for @forceVsTimeDesc.
  ///
  /// In en, this message translates to:
  /// **'Evolution of the force applied during the exercise'**
  String get forceVsTimeDesc;

  /// No description provided for @repetitionsVsTimeDesc.
  ///
  /// In en, this message translates to:
  /// **'Number of repetitions and angle reached throughout the exercise'**
  String get repetitionsVsTimeDesc;

  /// No description provided for @powerDesc.
  ///
  /// In en, this message translates to:
  /// **'Instantaneous power during movement (Day 1)'**
  String get powerDesc;

  /// No description provided for @powerVsDistanceDesc.
  ///
  /// In en, this message translates to:
  /// **'Power in relation to the foot position during movement'**
  String get powerVsDistanceDesc;

  /// No description provided for @peak.
  ///
  /// In en, this message translates to:
  /// **'Peak'**
  String get peak;

  /// No description provided for @totalDisplacement.
  ///
  /// In en, this message translates to:
  /// **'Total Displacement'**
  String get totalDisplacement;

  /// No description provided for @cumulativeDisplacementUnit.
  ///
  /// In en, this message translates to:
  /// **'Cumulative Displacement (m)'**
  String get cumulativeDisplacementUnit;

  /// No description provided for @powerUnit.
  ///
  /// In en, this message translates to:
  /// **'Power (W)'**
  String get powerUnit;

  /// No description provided for @distanceUnit.
  ///
  /// In en, this message translates to:
  /// **'Distance (mm)'**
  String get distanceUnit;

  /// No description provided for @timeUnit.
  ///
  /// In en, this message translates to:
  /// **'Time (s)'**
  String get timeUnit;

  /// No description provided for @forceUnit.
  ///
  /// In en, this message translates to:
  /// **'Force (N)'**
  String get forceUnit;

  /// No description provided for @peakForce.
  ///
  /// In en, this message translates to:
  /// **'Peak Force'**
  String get peakForce;

  /// No description provided for @minForce.
  ///
  /// In en, this message translates to:
  /// **'Minimum Force'**
  String get minForce;

  /// No description provided for @avgForce.
  ///
  /// In en, this message translates to:
  /// **'Average Force'**
  String get avgForce;

  /// No description provided for @peakPressure.
  ///
  /// In en, this message translates to:
  /// **'Peak Pressure'**
  String get peakPressure;

  /// No description provided for @avgPressure.
  ///
  /// In en, this message translates to:
  /// **'Average Pressure'**
  String get avgPressure;

  /// No description provided for @completedReps.
  ///
  /// In en, this message translates to:
  /// **'Completed Reps'**
  String get completedReps;

  /// No description provided for @maxAngle.
  ///
  /// In en, this message translates to:
  /// **'Maximum Angle'**
  String get maxAngle;

  /// No description provided for @minAngle.
  ///
  /// In en, this message translates to:
  /// **'Minimum Angle'**
  String get minAngle;

  /// No description provided for @avgAngle.
  ///
  /// In en, this message translates to:
  /// **'Average Angle'**
  String get avgAngle;

  /// No description provided for @angleRange.
  ///
  /// In en, this message translates to:
  /// **'Angle Range'**
  String get angleRange;

  /// No description provided for @totalTime.
  ///
  /// In en, this message translates to:
  /// **'Total Time'**
  String get totalTime;

  /// No description provided for @peakPower.
  ///
  /// In en, this message translates to:
  /// **'Peak Power'**
  String get peakPower;

  /// No description provided for @minPower.
  ///
  /// In en, this message translates to:
  /// **'Minimum Power'**
  String get minPower;

  /// No description provided for @avgPower.
  ///
  /// In en, this message translates to:
  /// **'Average Power'**
  String get avgPower;

  /// No description provided for @distanceRange.
  ///
  /// In en, this message translates to:
  /// **'Distance Range'**
  String get distanceRange;

  /// No description provided for @maxDistance.
  ///
  /// In en, this message translates to:
  /// **'Maximum Distance'**
  String get maxDistance;

  /// No description provided for @rom.
  ///
  /// In en, this message translates to:
  /// **'ROM'**
  String get rom;

  /// No description provided for @samples.
  ///
  /// In en, this message translates to:
  /// **'Samples'**
  String get samples;
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['en', 'es'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {


  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en': return AppLocalizationsEn();
    case 'es': return AppLocalizationsEs();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.'
  );
}
