import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:dorsipad/models/measurement_data.dart';

/// Carga datos del archivo JSON y los proporciona a la aplicación
class DataLoader {
  /// Carga los datos de Trial 1 desde assets/data/trial_1.json
  static Future<MeasurementData> loadTrial1() async {
    try {
      // Cargar archivo JSON
      final jsonString =
          await rootBundle.loadString('lib/assets/data/trial_1.json');
      final jsonData = jsonDecode(jsonString) as Map<String, dynamic>;

      // Extraer datos
      final sessionName = jsonData['sessionName'] as String;
      final times = List<double>.from(jsonData['times'] as List);
      final pressures = List<double>.from(jsonData['pressures'] as List);
      final distances = List<double>.from(jsonData['distances'] as List);
      final angles = List<double>.from(jsonData['angles'] as List);
      final powers = jsonData.containsKey('powers')
          ? List<double>.from(jsonData['powers'] as List)
          : List<double>.filled(times.length, 0.0);

      // Crear modelo
      return MeasurementData(
        sessionName: sessionName,
        userName: 'Usuario',
        timestamp: DateTime.now(),
        times: times,
        pressures: pressures,
        distances: distances,
        angles: angles,
        rawPowers: powers,
      );
    } catch (e) {
      throw Exception('Error loading Trial 1 data: $e');
    }
  }

  /// Carga los datos de Sheet 2 (si existiera el JSON)
  static Future<MeasurementData> loadSheet2() async {
    try {
      final jsonString =
          await rootBundle.loadString('assets/data/sheet2.json');
      final jsonData = jsonDecode(jsonString) as Map<String, dynamic>;

      final sessionName = jsonData['sessionName'] as String;
      final times = List<double>.from(jsonData['times'] as List);
      final pressures = List<double>.from(jsonData['pressures'] as List);
      final distances = List<double>.from(jsonData['distances'] as List);
      final angles = jsonData.containsKey('angles')
          ? List<double>.from(jsonData['angles'] as List)
          : List<double>.filled(times.length, 0.0);
      final powers = jsonData.containsKey('powers')
          ? List<double>.from(jsonData['powers'] as List)
          : List<double>.filled(times.length, 0.0);

      return MeasurementData(
        sessionName: sessionName,
        userName: 'Usuario',
        timestamp: DateTime.now(),
        times: times,
        pressures: pressures,
        distances: distances,
        angles: angles,
        rawPowers: powers,
      );
    } catch (e) {
      throw Exception('Error loading Sheet 2 data: $e');
    }
  }
}
