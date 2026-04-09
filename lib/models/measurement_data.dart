import 'package:dorsipad/services/data_processor.dart';

class Session {
  final String userName;
  final String sessionName;
  final DateTime timestamp;

  Session({
    required this.userName,
    required this.sessionName,
    required this.timestamp,
  });
}

/// Modelo de datos de medición
/// Contiene datos crudos (Time, Pressure, Distance) y acceso a datos derivados
/// mediante DataProcessor
class MeasurementData {
  final String sessionName;
  final String userName;
  final DateTime timestamp;

  final List<double> times;       // Columna A: Time (s)
  final List<double> pressures;   // Columna B: Pressure (psi)
  final List<double> distances;   // Columna C: Distance (mm)
  final List<double> angles;      // Columna W: Angle (degrees)
  final List<double> rawPowers;   // Columna BC: Power (W) - datos reales del Excel

  // Procesador de datos (lazy initialization)
  late final DataProcessor _processor;

  MeasurementData({
    required this.sessionName,
    required this.userName,
    required this.timestamp,
    required this.times,
    required this.pressures,
    required this.distances,
    required this.angles,
    required this.rawPowers,
  }) {
    _processor = DataProcessor(
      times: times,
      pressures: pressures,
      distances: distances,
    );
  }

  // ============================================================
  // ACCESO A DATOS DERIVADOS
  // ============================================================

  /// Velocidad en m/s = ((Distance[i] - Distance[i-1]) / 1000) / (Time[i] - Time[i-1])
  List<double> get velocities => _processor.velocities;

  /// Distancia en metros = Distance / 1000
  List<double> get distanceMeters => _processor.distanceMeters;

  /// Fuerza en Newton = Pressure * 6.89476 * 1000
  List<double> get forces => _processor.forces;

  /// Potencia en vatios = Fuerza * Velocidad
  List<double> get powers => _processor.powers;

  /// Trabajo en julios = Potencia * Distancia
  List<double> get works => _processor.works;

  /// Trabajo acumulado a lo largo de la sesión
  List<double> get cumulativeWorks => _processor.cumulativeWorks;

  // ============================================================
  // ESTADÍSTICAS RÁPIDAS
  // ============================================================

  Map<String, double> getStatistics(List<double> data) {
    return _processor.getStatistics(data);
  }

  /// Retorna todas las estadísticas clave
  Map<String, dynamic> getAllStatistics() {
    return _processor.getAllStatistics();
  }

  // ============================================================
  // ESTADÍSTICAS POR TIPO DE DATO
  // ============================================================

  // Tiempo
  double get maxTime => _processor.maxTime;
  double get minTime => _processor.minTime;
  double get totalTime => _processor.totalTime;
  double get averageTime => _processor.averageTime;

  // Distancia
  double get maxDistance => _processor.maxDistanceMeters;
  double get minDistance => _processor.minDistanceMeters;
  double get rangeOfMotion => _processor.rangeOfMotion;

  // Presión
  double get maxPressure => _processor.maxPressure;
  double get minPressure => _processor.minPressure;
  double get averagePressure => _processor.averagePressure;

  // Velocidad
  double get maxVelocity => _processor.maxVelocity;
  double get minVelocity => _processor.minVelocity;
  double get averageVelocity => _processor.averageVelocity;

  // Fuerza
  double get maxForce => _processor.maxForce;
  double get minForce => _processor.minForce;
  double get averageForce => _processor.averageForce;

  // Potencia
  double get maxPower => _processor.maxPower;
  double get minPower => _processor.minPower;
  double get averagePower => _processor.averagePower;

  // Trabajo
  double get totalWork => _processor.totalWork;
  double get maxWork => _processor.maxWork;
  double get minWork => _processor.minWork;
  double get averageWork => _processor.averageWork;
}
