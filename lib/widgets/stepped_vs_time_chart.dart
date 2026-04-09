import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:dorsipad/models/measurement_data.dart';

/// Gráfica 3: Stepped vs Time — Repetitions and Angle over time
/// Datos:
///   - Left axis: Repetition count (1-10) from time intervals
///   - Right axis: Angle (degrees, 0-90°) from Columna W
///   - X axis: Time (s) from Columna A
/// Shows a stepped curve that rises as repetitions increase, with angle variation
class SteppedVsTimeChart extends StatelessWidget {
  final MeasurementData data;

  const SteppedVsTimeChart({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    final reps = _calculateRepetitions();
    final spots = _buildSpots(reps);
    final maxRep = reps.reduce((a, b) => a > b ? a : b);
    final maxAngle = data.angles.reduce((a, b) => a > b ? a : b);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: 280,
          child: LineChart(
            LineChartData(
              gridData: FlGridData(
                show: true,
                drawVerticalLine: true,
                horizontalInterval: 1.0, // Repetition intervals
                verticalInterval: 2,
                getDrawingHorizontalLine: (value) => const FlLine(
                  color: Color(0xFFE0E0E0),
                  strokeWidth: 0.8,
                ),
                getDrawingVerticalLine: (value) => const FlLine(
                  color: Color(0xFFE0E0E0),
                  strokeWidth: 0.8,
                ),
              ),
              titlesData: FlTitlesData(
                topTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
                bottomTitles: AxisTitles(
                  axisNameWidget: const Text(
                    'Tiempo (s)',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF666666),
                    ),
                  ),
                  axisNameSize: 22,
                  sideTitles: SideTitles(
                    showTitles: true,
                    interval: 2,
                    reservedSize: 28,
                    getTitlesWidget: (value, meta) => SideTitleWidget(
                      axisSide: meta.axisSide,
                      child: Text(
                        value.toStringAsFixed(0),
                        style: const TextStyle(
                          fontSize: 10,
                          color: Color(0xFF999999),
                        ),
                      ),
                    ),
                  ),
                ),
                leftTitles: AxisTitles(
                  axisNameWidget: const Text(
                    'Repeticiones',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF2D6A4F),
                    ),
                  ),
                  axisNameSize: 22,
                  sideTitles: SideTitles(
                    showTitles: true,
                    interval: 1.0,
                    reservedSize: 40,
                    getTitlesWidget: (value, meta) => SideTitleWidget(
                      axisSide: meta.axisSide,
                      child: Text(
                        value.toStringAsFixed(0),
                        style: const TextStyle(
                          fontSize: 10,
                          color: Color(0xFF2D6A4F),
                        ),
                      ),
                    ),
                  ),
                ),
                rightTitles: AxisTitles(
                  axisNameWidget: const Text(
                    'Ángulo (°)',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF7B1FA2),
                    ),
                  ),
                  axisNameSize: 22,
                  sideTitles: SideTitles(
                    showTitles: true,
                    interval: (maxAngle / 3).ceilToDouble(),
                    reservedSize: 40,
                    getTitlesWidget: (value, meta) => SideTitleWidget(
                      axisSide: meta.axisSide,
                      child: Text(
                        value.toStringAsFixed(0),
                        style: const TextStyle(
                          fontSize: 10,
                          color: Color(0xFF7B1FA2),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              borderData: FlBorderData(
                show: true,
                border: Border.all(color: const Color(0xFFE0E0E0)),
              ),
              lineBarsData: [
                LineChartBarData(
                  spots: spots,
                  isCurved: false, // Escalones, no curva suave
                  color: const Color(0xFF2D6A4F),
                  barWidth: 2,
                  isStrokeCapRound: true,
                  dotData: const FlDotData(show: false),
                  belowBarData: BarAreaData(
                    show: true,
                    color: const Color(0xFF2D6A4F).withValues(alpha: 0.08),
                  ),
                ),
              ],
              lineTouchData: LineTouchData(
                touchTooltipData: LineTouchTooltipData(
                  getTooltipItems: (touchedSpots) {
                    return touchedSpots.map((spot) {
                      return LineTooltipItem(
                        'T: ${spot.x.toStringAsFixed(2)}s\nRep: ${spot.y.toStringAsFixed(1)}',
                        const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      );
                    }).toList();
                  },
                ),
              ),
              minY: 0,
              maxY: (maxRep + 1).ceilToDouble(),
            ),
          ),
        ),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _StatChip(
              label: 'Reps completadas',
              value: '${maxRep.toStringAsFixed(0)}',
              color: const Color(0xFF2D6A4F),
            ),
            _StatChip(
              label: 'Ángulo máximo',
              value: '${maxAngle.toStringAsFixed(1)}°',
              color: const Color(0xFF7B1FA2),
            ),
            _StatChip(
              label: 'Tiempo total',
              value: '${data.totalTime.toStringAsFixed(2)}s',
              color: const Color(0xFF666666),
            ),
          ],
        ),
      ],
    );
  }

  /// Calcula el número de repetición basado en intervalos de tiempo (~1.47s por rep, máx 10)
  List<double> _calculateRepetitions() {
    final List<double> repetitions = [];
    const double repInterval = 1.47; // Segundos aproximados por repetición
    const int maxReps = 10;
    final double minTime = data.times.first;

    for (double time in data.times) {
      final elapsedTime = time - minTime; // Tiempo relativo desde el inicio
      final rep = (elapsedTime / repInterval).ceilToDouble();
      final clampedRep = rep > maxReps ? maxReps.toDouble() : rep;
      repetitions.add(clampedRep);
    }

    return repetitions;
  }

  /// Construye los puntos para la gráfica, muestreando si es necesario
  List<FlSpot> _buildSpots(List<double> repetitions) {
    final List<FlSpot> spots = [];
    final step = data.times.length > 300 ? (data.times.length ~/ 300) : 1;

    for (int i = 0; i < data.times.length; i += step) {
      spots.add(FlSpot(data.times[i], repetitions[i]));
    }

    // Asegurar que el último punto esté incluido
    if (spots.isEmpty || spots.last.x != data.times.last) {
      spots.add(FlSpot(data.times.last, repetitions.last));
    }

    return spots;
  }
}

class _StatChip extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _StatChip({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 11,
            color: Color(0xFF999999),
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: TextStyle(
            fontSize: 13,
            color: color,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}