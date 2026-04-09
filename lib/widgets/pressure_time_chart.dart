import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:dorsipad/models/measurement_data.dart';

/// Gráfica 2: Fuerza (N) vs Time (s) — "Pressure During Exercise"
/// Datos: Columna AW (Fuerza en N) en eje Y,
///        Columna A (Time s) en eje X.
/// La fuerza se calcula desde Presión: psi × 6894.76 × 0.000285 m² = N
class PressureTimeChart extends StatelessWidget {
  final MeasurementData data;

  const PressureTimeChart({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    final forces = data.forces;
    final spots = _buildSpots(forces);
    final stats = data.getStatistics(forces);

    const double yInterval = 5.0; // N: rango 1–36 → intervalo de 5
    final double minY = (stats['min']! / yInterval).floor() * yInterval;
    final double maxY = (stats['max']! / yInterval).ceil() * yInterval;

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
                horizontalInterval: yInterval,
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
                rightTitles: const AxisTitles(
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
                    'Fuerza (N)',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF666666),
                    ),
                  ),
                  axisNameSize: 22,
                  sideTitles: SideTitles(
                    showTitles: true,
                    interval: yInterval,
                    reservedSize: 35,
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
              ),
              borderData: FlBorderData(
                show: true,
                border: Border.all(color: const Color(0xFFE0E0E0)),
              ),
              lineBarsData: [
                LineChartBarData(
                  spots: spots,
                  isCurved: true,
                  curveSmoothness: 0.3,
                  color: const Color(0xFF1565C0),
                  barWidth: 2,
                  isStrokeCapRound: true,
                  dotData: const FlDotData(show: false),
                  belowBarData: BarAreaData(
                    show: true,
                    color: const Color(0xFF1565C0).withValues(alpha: 0.08),
                  ),
                ),
              ],
              lineTouchData: LineTouchData(
                touchTooltipData: LineTouchTooltipData(
                  getTooltipItems: (touchedSpots) {
                    return touchedSpots.map((spot) {
                      return LineTooltipItem(
                        'T: ${spot.x.toStringAsFixed(2)}s\nF: ${spot.y.toStringAsFixed(2)} N',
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
              minY: minY,
              maxY: maxY,
            ),
          ),
        ),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _StatChip(label: 'Mín',  value: '${stats['min']!.toStringAsFixed(2)} N'),
            _StatChip(label: 'Máx',  value: '${stats['max']!.toStringAsFixed(2)} N'),
            _StatChip(label: 'Prom', value: '${stats['average']!.toStringAsFixed(2)} N'),
            _StatChip(label: 'Pico', value: '${data.maxForce.toStringAsFixed(2)} N'),
          ],
        ),
      ],
    );
  }

  List<FlSpot> _buildSpots(List<double> forces) {
    final List<FlSpot> spots = [];
    final step = data.times.length > 300 ? (data.times.length ~/ 300) : 1;
    for (int i = 0; i < data.times.length; i += step) {
      spots.add(FlSpot(data.times[i], forces[i]));
    }
    if (spots.last.x != data.times.last) {
      spots.add(FlSpot(data.times.last, forces.last));
    }
    return spots;
  }


}

class _StatChip extends StatelessWidget {
  final String label;
  final String value;

  const _StatChip({required this.label, required this.value});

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
          style: const TextStyle(
            fontSize: 13,
            color: Color(0xFF1565C0),
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
