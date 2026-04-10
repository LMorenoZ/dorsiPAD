// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appTitle => 'DorsiPAD';

  @override
  String get smartDorsiflexion => 'Smart Dorsiflexion Training';

  @override
  String get welcome => 'Bienvenido';

  @override
  String get enterYourData => 'Ingresa tus datos para comenzar';

  @override
  String get userName => 'Nombre del usuario';

  @override
  String get userNameHint => 'Ej: Juan García';

  @override
  String get userNameError => 'Por favor ingresa tu nombre';

  @override
  String get startSession => 'Iniciar Sesión';

  @override
  String hello(String name) {
    return '¡Hola, $name!';
  }

  @override
  String session(String sessionName) {
    return 'Sesión: $sessionName';
  }

  @override
  String get availableCharts => 'Gráficas Disponibles';

  @override
  String get distanceVsTime => 'Distancia vs Tiempo';

  @override
  String get rangeOfMotion => 'Rango de movimiento';

  @override
  String get forceVsTime => 'Fuerza vs Tiempo';

  @override
  String get forceEvolution => 'Evolución de la fuerza';

  @override
  String get repetitionsVsTime => 'Repeticiones vs Tiempo';

  @override
  String get repProgress => 'Progreso de reps';

  @override
  String get power => 'Potencia';

  @override
  String get powerOfMovement => 'Potencia del movimiento';

  @override
  String get powerVsDistance => 'Potencia vs Distancia';

  @override
  String get powerByFootPosition => 'Potencia por posición del pie';

  @override
  String get description => 'Descripción';

  @override
  String get statistics => 'Estadísticas';

  @override
  String get maximum => 'Máximo';

  @override
  String get minimum => 'Mínimo';

  @override
  String get average => 'Promedio';

  @override
  String get standardDeviation => 'Desv. estándar';

  @override
  String get previous => 'Anterior';

  @override
  String get next => 'Siguiente';

  @override
  String chartProgress(int current, int total) {
    return 'Gráfica $current de $total';
  }

  @override
  String get distanceVsTimeDesc => 'Muestra el rango de movimiento a lo largo del tiempo';

  @override
  String get forceVsTimeDesc => 'Evolución de la fuerza aplicada durante el ejercicio';

  @override
  String get repetitionsVsTimeDesc => 'Número de repeticiones y ángulo alcanzado a lo largo del ejercicio';

  @override
  String get powerDesc => 'Potencia instantánea durante el movimiento (Día 1)';

  @override
  String get powerVsDistanceDesc => 'Potencia en relación a la posición del pie durante el movimiento';

  @override
  String get peak => 'Pico';

  @override
  String get totalDisplacement => 'Desplazamiento Total';

  @override
  String get cumulativeDisplacementUnit => 'Desplazamiento Acumulado (m)';

  @override
  String get powerUnit => 'Potencia (W)';

  @override
  String get distanceUnit => 'Distancia (mm)';

  @override
  String get timeUnit => 'Tiempo (s)';

  @override
  String get forceUnit => 'Fuerza (N)';

  @override
  String get peakForce => 'Fuerza pico';

  @override
  String get minForce => 'Fuerza mínima';

  @override
  String get avgForce => 'Fuerza promedio';

  @override
  String get peakPressure => 'Presión pico';

  @override
  String get avgPressure => 'Presión promedio';

  @override
  String get completedReps => 'Repeticiones completadas';

  @override
  String get maxAngle => 'Ángulo máximo';

  @override
  String get minAngle => 'Ángulo mínimo';

  @override
  String get avgAngle => 'Ángulo promedio';

  @override
  String get angleRange => 'Rango de ángulo';

  @override
  String get totalTime => 'Tiempo total';

  @override
  String get peakPower => 'Potencia pico';

  @override
  String get minPower => 'Potencia mínima';

  @override
  String get avgPower => 'Potencia promedio';

  @override
  String get distanceRange => 'Rango de distancia';

  @override
  String get maxDistance => 'Distancia máxima';

  @override
  String get rom => 'ROM';

  @override
  String get samples => 'Muestras';
}
