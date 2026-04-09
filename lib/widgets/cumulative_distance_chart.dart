import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:dorsipad/models/measurement_data.dart';

/// Gráfica 3: Cumulative Distance (m) vs Time (s) — "Progress over time"
/// Datos: Distancia acumulada (suma progresiva de Columna C) en eje Y,
///        Columna A (Time s) en eje X.
/// Vista 9 del wireframe: gráfica escalonada ascendente que muestra progreso total.
class CumulativeDistanceChart extends StatelessWidget {
  final MeasurementData data;

  const CumulativeDistanceChart({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    final cumulativeDistances = _buildCumulativeDistances();
    final spots = _buildSpots(cumulativeDistances);
    final maxDistance = cumulativeDistances.last;
    final minDistance = cumulativeDistances.first;

    // Alinear min/max a intervalo para evitar solapamiento
    const double yInterval = 20.0; // metros
    final double minY = (minDistance / yInterval).floor() * yInterval;
    final double maxY = (maxDistance / yInterval).ceil() * yInterval;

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
                    'Distancia Acumulada (m)',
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
                    reservedSize: 40,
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
                  isCurved: false, // Escalones, no curva suave
                  color: const Color(0xFF7B1FA2),
                  barWidth: 2,
                  isStrokeCapRound: true,
                  dotData: const FlDotData(show: false),
                  belowBarData: BarAreaData(
                    show: true,
                    color: const Color(0xFF7B1FA2).withValues(alpha: 0.08),
                  ),
                ),
              ],
              lineTouchData: LineTouchData(
                touchTooltipData: LineTouchTooltipData(
                  getTooltipItems: (touchedSpots) {
                    return touchedSpots.map((spot) {
                      return LineTooltipItem(
                        'T: ${spot.x.toStringAsFixed(2)}s\nD: ${spot.y.toStringAsFixed(1)} m',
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
            _StatChip(
              label: 'Inicio',
              value: '${minDistance.toStringAsFixed(1)} m',
            ),
            _StatChip(
              label: 'Final',
              value: '${maxDistance.toStringAsFixed(1)} m',
            ),
            _StatChip(
              label: 'Total',
              value: '${(maxDistance - minDistance).toStringAsFixed(1)} m',
            ),
            _StatChip(
              label: 'Progreso',
              value: '${((maxDistance - minDistance) / data.times.length * 1000).toStringAsFixed(2)} mm/s',
            ),
          ],
        ),
      ],
    );
  }

  List<double> _buildCumulativeDistances() {
    final List<double> cumulative = [];
    double sum = 0;
    for (double distance in data.distances) {
      sum += distance / 1000; // Convertir mm a metros
      cumulative.add(sum);
    }
    return cumulative;
  }

  List<FlSpot> _buildSpots(List<double> cumulativeDistances) {
    final List<FlSpot> spots = [];
    final step = data.times.length > 300 ? (data.times.length ~/ 300) : 1;
    for (int i = 0; i < data.times.length; i += step) {
      spots.add(FlSpot(data.times[i], cumulativeDistances[i]));
    }
    if (spots.last.x != data.times.last) {
      spots.add(FlSpot(data.times.last, cumulativeDistances.last));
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
            color: Color(0xFF7B1FA2),
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
