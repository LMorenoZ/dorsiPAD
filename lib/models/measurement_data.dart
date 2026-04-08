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

class MeasurementData {
  final String sessionName;
  final String userName;
  final DateTime timestamp;

  final List<double> times;
  final List<double> pressures;
  final List<double> distances;

  MeasurementData({
    required this.sessionName,
    required this.userName,
    required this.timestamp,
    required this.times,
    required this.pressures,
    required this.distances,
  });

  // Getters para datos derivados (se implementarán con las gráficas)
  List<double> get velocities => _calculateVelocities();
  List<double> get powers => _calculatePowers();
  List<double> get works => _calculateWorks();
  List<double> get cumulativeWorks => _calculateCumulativeWorks();

  List<double> _calculateVelocities() {
    List<double> result = [];
    for (int i = 0; i < distances.length; i++) {
      if (i == 0) {
        result.add(0);
      } else {
        double timeChange = times[i] - times[i - 1];
        if (timeChange > 0) {
          result.add((distances[i] - distances[i - 1]) / timeChange);
        } else {
          result.add(0);
        }
      }
    }
    return result;
  }

  List<double> _calculatePowers() {
    // Poder = Presión × Velocidad (simplificado)
    List<double> vels = velocities;
    List<double> result = [];
    for (int i = 0; i < pressures.length; i++) {
      result.add(pressures[i] * (vels[i].abs() + 1));
    }
    return result;
  }

  List<double> _calculateWorks() {
    // Trabajo = Presión × Distancia (simplificado)
    List<double> result = [];
    for (int i = 0; i < pressures.length; i++) {
      result.add(pressures[i] * distances[i] / 1000); // Normalizar
    }
    return result;
  }

  List<double> _calculateCumulativeWorks() {
    List<double> works = this.works;
    List<double> result = [];
    double sum = 0;
    for (double work in works) {
      sum += work;
      result.add(sum);
    }
    return result;
  }

  // Estadísticas
  Map<String, double> getStatistics(List<double> data) {
    if (data.isEmpty) {
      return {
        'max': 0.0,
        'min': 0.0,
        'average': 0.0,
        'standardDeviation': 0.0,
      };
    }

    double max = data.reduce((a, b) => a > b ? a : b);
    double min = data.reduce((a, b) => a < b ? a : b);
    double average = data.fold(0.0, (a, b) => a + b) / data.length;

    double sumSquaredDiff = data.fold(
      0.0,
      (sum, val) => sum + ((val - average) * (val - average)),
    );
    double variance = sumSquaredDiff / data.length;
    double standardDeviation = variance.isNaN ? 0.0 : variance.toDouble();

    return {
      'max': max,
      'min': min,
      'average': average,
      'standardDeviation': standardDeviation,
    };
  }
}
