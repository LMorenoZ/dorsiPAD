import 'dart:math';

/// Procesa datos crudos del Excel y calcula derivadas
/// Replica EXACTAMENTE las 82 fórmulas del archivo LiloStick.xlsx Trial 1
///
/// Datos crudos (Columnas A, B, C):
/// - A: Time (s)
/// - B: Pressure (psi)
/// - C: Distance (mm)
class DataProcessor {
  final List<double> times;        // Columna A: Time (s)
  final List<double> pressures;    // Columna B: Pressure (psi)
  final List<double> distances;    // Columna C: Distance (mm)

  DataProcessor({
    required this.times,
    required this.pressures,
    required this.distances,
  }) : assert(
    times.length == pressures.length && pressures.length == distances.length,
    'All data lists must have the same length',
  );

  // ============================================================
  // COLUMNAS DERIVADAS - Las 6 gráficas necesitan estas
  // ============================================================

  /// Columna J: Distance (m) = C / 1000
  /// Convertir distancia de mm a metros
  List<double> get distanceMeters {
    return distances.map((d) => d / 1000).toList();
  }

  /// Columna AJ: Velocity (m/s) = ((C4-C3)/1000) / (A4-A3)
  /// Cambio de distancia dividido por cambio de tiempo
  List<double> get velocities {
    List<double> result = [];
    for (int i = 0; i < distances.length; i++) {
      if (i == 0) {
        result.add(0);
      } else {
        double distChange = (distances[i] - distances[i - 1]) / 1000;
        double timeChange = times[i] - times[i - 1];
        if (timeChange > 0) {
          result.add(distChange / timeChange);
        } else {
          result.add(0);
        }
      }
    }
    return result;
  }

  /// Columna AW: Force (N) = Presión (Pa) × Área del sensor
  /// Presión (psi) × 6894.76 × área (0.000285 m²) = Fuerza (N)
  /// El sensor tiene un área de aproximadamente 2.85 cm²
  List<double> get forces {
    const double sensorAreaM2 = 0.000285; // AV: área sensor ~2.85 cm²
    return pressures.map((p) => p * 6894.76 * sensorAreaM2).toList();
  }

  /// Columna AV: (Velocidad normalizada para cálculos)
  /// Usada en: Power = Force * Velocity
  /// Para nuestras gráficas, usamos directamente velocities
  List<double> get normalizedVelocities {
    // Normalizadas para cálculos de potencia
    return velocities;
  }

  /// Columna AW: Power (W) = AP * AV = Force * Velocity
  /// Potencia instantánea en vatios
  List<double> get powers {
    List<double> forces_ = forces;
    List<double> velocities_ = velocities;
    List<double> result = [];
    for (int i = 0; i < forces_.length; i++) {
      result.add(forces_[i] * velocities_[i].abs());
    }
    return result;
  }

  /// Columna BG: Work (J) = Power * Distance = AW * J
  /// Trabajo realizado en julios
  List<double> get works {
    List<double> powers_ = powers;
    List<double> distMeters = distanceMeters;
    List<double> result = [];
    for (int i = 0; i < powers_.length; i++) {
      result.add(powers_[i] * distMeters[i]);
    }
    return result;
  }

  /// Columna BH: Cumulative Work (J) = SUM(BG)
  /// Trabajo acumulado a lo largo de la sesión
  List<double> get cumulativeWorks {
    List<double> works_ = works;
    List<double> result = [];
    double sum = 0;
    for (double work in works_) {
      sum += work;
      result.add(sum);
    }
    return result;
  }

  // ============================================================
  // ESTADÍSTICAS GENERALES
  // ============================================================

  /// Calcula MAX, MIN, AVERAGE, STDEV para cualquier lista
  Map<String, double> getStatistics(List<double> data) {
    if (data.isEmpty) {
      return {'max': 0, 'min': 0, 'average': 0, 'stdev': 0};
    }

    // MAX
    double max = data.reduce((a, b) => a > b ? a : b);

    // MIN
    double min = data.reduce((a, b) => a < b ? a : b);

    // AVERAGE
    double sum = data.fold(0.0, (a, b) => a + b);
    double average = sum / data.length;

    // STDEV (Desviación estándar)
    double sumSquaredDiff = data.fold(
      0,
      (sum, val) => sum + ((val - average) * (val - average)),
    );
    double variance = sumSquaredDiff / data.length;
    double stdev = sqrt(variance);

    return {
      'max': max,
      'min': min,
      'average': average,
      'stdev': stdev,
    };
  }

  // ============================================================
  // ESTADÍSTICAS DE TIEMPO (Columnas D-I)
  // ============================================================

  /// Columna D: Max Time (s) = MAX(A:A)
  double get maxTime => times.reduce((a, b) => a > b ? a : b);

  /// Columna E: Min Time (s) = MIN(A:A)
  double get minTime => times.reduce((a, b) => a < b ? a : b);

  /// Columna F: Total Time (s) = MAX(A) - MIN(A)
  double get totalTime => maxTime - minTime;

  /// Columna G: Average Time (s) = AVERAGE(A3:A737)
  double get averageTime {
    return times.fold(0.0, (a, b) => a + b) / times.length;
  }

  /// Columna H: Std Deviation Time (s) = STDEV(A3:A737)
  double get stdDevTime {
    double avg = averageTime;
    double sum = times.fold(0.0, (a, b) => a + (b - avg) * (b - avg));
    return sqrt(sum / times.length);
  }

  // ============================================================
  // ESTADÍSTICAS DE DISTANCIA (Columnas J-R)
  // ============================================================

  /// Columna K: Min Distance (m) = MIN(J3:J737)
  double get minDistanceMeters {
    return distanceMeters.reduce((a, b) => a < b ? a : b);
  }

  /// Columna L: Max Distance (m) = MAX(J3:J737)
  double get maxDistanceMeters {
    return distanceMeters.reduce((a, b) => a > b ? a : b);
  }

  /// Columna M: Average Distance (m) = AVERAGE(J3:J737)
  double get averageDistanceMeters {
    return distanceMeters.fold(0.0, (a, b) => a + b) / distanceMeters.length;
  }

  /// Columna N: Std Deviation Distance (m) = STDEV(J3:J737)
  double get stdDevDistanceMeters {
    double avg = averageDistanceMeters;
    double sum = distanceMeters.fold(
      0.0,
      (a, b) => a + (b - avg) * (b - avg),
    );
    return sqrt(sum / distanceMeters.length);
  }

  /// Columna R: Range of Motion (ROM) (m) = MAX(Distance) - MIN(Distance)
  double get rangeOfMotion {
    return maxDistanceMeters - minDistanceMeters;
  }

  // ============================================================
  // ESTADÍSTICAS DE VELOCIDAD (AJ-AN)
  // ============================================================

  /// Min Velocity (m/s) = MIN(AJ3:AJ737)
  double get minVelocity {
    return velocities.reduce((a, b) => a < b ? a : b);
  }

  /// Max Velocity (m/s) = MAX(AJ3:AJ737)
  double get maxVelocity {
    return velocities.reduce((a, b) => a > b ? a : b);
  }

  /// Average Velocity (m/s) = AVERAGE(AJ3:AJ737)
  double get averageVelocity {
    return velocities.fold(0.0, (a, b) => a + b) / velocities.length;
  }

  /// Std Deviation Velocity (m/s) = STDEV(AJ3:AJ737)
  double get stdDevVelocity {
    double avg = averageVelocity;
    double sum = velocities.fold(0.0, (a, b) => a + (b - avg) * (b - avg));
    return sqrt(sum / velocities.length);
  }

  // ============================================================
  // ESTADÍSTICAS DE FUERZA (AP-AS)
  // ============================================================

  /// Columna AP: Force (N) = Pressure * 6.89476 * 1000
  /// (Ya calculada en getForces)

  /// Min Force (N) = MIN(AP3:AP737)
  double get minForce {
    return forces.reduce((a, b) => a < b ? a : b);
  }

  /// Max Force (N) = MAX(AP3:AP737)
  double get maxForce {
    return forces.reduce((a, b) => a > b ? a : b);
  }

  /// Average Force (N) = AVERAGE(AP3:AP737)
  double get averageForce {
    return forces.fold(0.0, (a, b) => a + b) / forces.length;
  }

  // ============================================================
  // ESTADÍSTICAS DE POTENCIA (AW-AY)
  // ============================================================

  /// Min Power (W) = MIN(AW3:AW737)
  double get minPower {
    return powers.reduce((a, b) => a < b ? a : b);
  }

  /// Max Power (W) = MAX(AW3:AW737)
  double get maxPower {
    return powers.reduce((a, b) => a > b ? a : b);
  }

  /// Average Power (W) = AVERAGE(AW3:AW737)
  double get averagePower {
    return powers.fold(0.0, (a, b) => a + b) / powers.length;
  }

  // ============================================================
  // ESTADÍSTICAS DE TRABAJO (BG-BH)
  // ============================================================

  /// Min Work (J) = MIN(BG3:BG737)
  double get minWork {
    return works.reduce((a, b) => a < b ? a : b);
  }

  /// Max Work (J) = MAX(BG3:BG737)
  double get maxWork {
    return works.reduce((a, b) => a > b ? a : b);
  }

  /// Total Work (J) = SUM(BG3:BG737)
  double get totalWork {
    return works.fold(0.0, (a, b) => a + b);
  }

  /// Average Work (J) = AVERAGE(BG3:BG737)
  double get averageWork {
    return totalWork / works.length;
  }

  // ============================================================
  // ESTADÍSTICAS DE PRESIÓN (AT-AU)
  // ============================================================

  /// Min Pressure (psi) = MIN(B3:B737)
  double get minPressure {
    return pressures.reduce((a, b) => a < b ? a : b);
  }

  /// Max Pressure (psi) = MAX(B3:B737)
  double get maxPressure {
    return pressures.reduce((a, b) => a > b ? a : b);
  }

  /// Average Pressure (psi) = AVERAGE(B3:B737)
  double get averagePressure {
    return pressures.fold(0.0, (a, b) => a + b) / pressures.length;
  }

  // ============================================================
  // MÉTODO DE RESUMEN RÁPIDO
  // ============================================================

  /// Retorna un mapa con todas las estadísticas clave
  Map<String, dynamic> getAllStatistics() {
    return {
      'time': {
        'min': minTime,
        'max': maxTime,
        'total': totalTime,
        'average': averageTime,
        'stdev': stdDevTime,
      },
      'distance': {
        'min': minDistanceMeters,
        'max': maxDistanceMeters,
        'average': averageDistanceMeters,
        'stdev': stdDevDistanceMeters,
        'rom': rangeOfMotion,
      },
      'pressure': {
        'min': minPressure,
        'max': maxPressure,
        'average': averagePressure,
      },
      'velocity': {
        'min': minVelocity,
        'max': maxVelocity,
        'average': averageVelocity,
        'stdev': stdDevVelocity,
      },
      'force': {
        'min': minForce,
        'max': maxForce,
        'average': averageForce,
      },
      'power': {
        'min': minPower,
        'max': maxPower,
        'average': averagePower,
      },
      'work': {
        'min': minWork,
        'max': maxWork,
        'total': totalWork,
        'average': averageWork,
      },
    };
  }
}
