// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'DorsiPAD';

  @override
  String get smartDorsiflexion => 'Smart Dorsiflexion Training';

  @override
  String get welcome => 'Welcome';

  @override
  String get enterYourData => 'Enter your data to get started';

  @override
  String get userName => 'User Name';

  @override
  String get userNameHint => 'E.g: John Doe';

  @override
  String get userNameError => 'Please enter your name';

  @override
  String get startSession => 'Start Session';

  @override
  String hello(String name) {
    return 'Hello, $name!';
  }

  @override
  String session(String sessionName) {
    return 'Session: $sessionName';
  }

  @override
  String get availableCharts => 'Available Charts';

  @override
  String get distanceVsTime => 'Distance vs Time';

  @override
  String get rangeOfMotion => 'Range of Motion';

  @override
  String get forceVsTime => 'Force vs Time';

  @override
  String get forceEvolution => 'Force Evolution';

  @override
  String get repetitionsVsTime => 'Repetitions vs Time';

  @override
  String get repProgress => 'Reps Progress';

  @override
  String get power => 'Power';

  @override
  String get powerOfMovement => 'Movement Power';

  @override
  String get powerVsDistance => 'Power vs Distance';

  @override
  String get powerByFootPosition => 'Power by Foot Position';

  @override
  String get description => 'Description';

  @override
  String get statistics => 'Statistics';

  @override
  String get maximum => 'Maximum';

  @override
  String get minimum => 'Minimum';

  @override
  String get average => 'Average';

  @override
  String get standardDeviation => 'Standard Deviation';

  @override
  String get previous => 'Previous';

  @override
  String get next => 'Next';

  @override
  String chartProgress(int current, int total) {
    return 'Chart $current of $total';
  }

  @override
  String get distanceVsTimeDesc => 'Shows the range of motion over time';

  @override
  String get forceVsTimeDesc => 'Evolution of the force applied during the exercise';

  @override
  String get repetitionsVsTimeDesc => 'Number of repetitions and angle reached throughout the exercise';

  @override
  String get powerDesc => 'Instantaneous power during movement (Day 1)';

  @override
  String get powerVsDistanceDesc => 'Power in relation to the foot position during movement';

  @override
  String get peak => 'Peak';

  @override
  String get totalDisplacement => 'Total Displacement';

  @override
  String get cumulativeDisplacementUnit => 'Cumulative Displacement (m)';

  @override
  String get powerUnit => 'Power (W)';

  @override
  String get distanceUnit => 'Distance (mm)';

  @override
  String get timeUnit => 'Time (s)';

  @override
  String get forceUnit => 'Force (N)';

  @override
  String get peakForce => 'Peak Force';

  @override
  String get minForce => 'Minimum Force';

  @override
  String get avgForce => 'Average Force';

  @override
  String get peakPressure => 'Peak Pressure';

  @override
  String get avgPressure => 'Average Pressure';

  @override
  String get completedReps => 'Completed Reps';

  @override
  String get maxAngle => 'Maximum Angle';

  @override
  String get minAngle => 'Minimum Angle';

  @override
  String get avgAngle => 'Average Angle';

  @override
  String get angleRange => 'Angle Range';

  @override
  String get totalTime => 'Total Time';

  @override
  String get peakPower => 'Peak Power';

  @override
  String get minPower => 'Minimum Power';

  @override
  String get avgPower => 'Average Power';

  @override
  String get distanceRange => 'Distance Range';

  @override
  String get maxDistance => 'Maximum Distance';

  @override
  String get rom => 'ROM';

  @override
  String get samples => 'Samples';
}
