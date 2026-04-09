import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:dorsipad/models/measurement_data.dart';

/// Gráfica 1: Distance (mm) vs Time (s)
/// Datos: Columna C (Distance) en eje Y, Columna A (Time) en eje X
/// Corresponde a la vista 7 del wireframe ("Distance vs Time Range")
class DistanceTimeChart extends StatelessWidget {
  final MeasurementData data;

  const DistanceTimeChart({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    final spots = _buildSpots();
    final stats = data.getStatistics(data.distances);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Gráfica
        SizedBox(
          height: 280,
          child: LineChart(
            LineChartData(
              gridData: FlGridData(
                show: true,
                drawVerticalLine: true,
                horizontalInterval: 20,
                verticalInterval: 2,
                getDrawingHorizontalLine: (value) => FlLine(
                  color: const Color(0xFFE0E0E0),
                  strokeWidth: 0.8,
                ),
                getDrawingVerticalLine: (value) => FlLine(
                  color: const Color(0xFFE0E0E0),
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
                    getTitlesWidget: (value, meta) {
                      return SideTitleWidget(
                        axisSide: meta.axisSide,
                        child: Text(
                          value.toStringAsFixed(0),
                          style: const TextStyle(
                            fontSize: 10,
                            color: Color(0xFF999999),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                leftTitles: AxisTitles(
                  axisNameWidget: const Text(
                    'Distancia (mm)',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF666666),
                    ),
                  ),
                  axisNameSize: 22,
                  sideTitles: SideTitles(
                    showTitles: true,
                    interval: 20,
                    reservedSize: 40,
                    getTitlesWidget: (value, meta) {
                      return SideTitleWidget(
                        axisSide: meta.axisSide,
                        child: Text(
                          value.toStringAsFixed(0),
                          style: const TextStyle(
                            fontSize: 10,
                            color: Color(0xFF999999),
                          ),
                        ),
                      );
                    },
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
                  curveSmoothness: 0.2,
                  color: const Color(0xFF2D6A4F),
                  barWidth: 2,
                  isStrokeCapRound: true,
                  dotData: const FlDotData(show: false),
                  belowBarData: BarAreaData(
                    show: true,
                    color: const Color(0xFF2D6A4F).withValues(alpha: 0.1),
                  ),
                ),
              ],
              lineTouchData: LineTouchData(
                touchTooltipData: LineTouchTooltipData(
                  getTooltipItems: (touchedSpots) {
                    return touchedSpots.map((spot) {
                      return LineTooltipItem(
                        'T: ${spot.x.toStringAsFixed(2)}s\nD: ${spot.y.toStringAsFixed(1)} mm',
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
              // Alinear min/max al intervalo para evitar etiquetas solapadas
              minY: (stats['min']! / 20).floor() * 20.0,
              maxY: (stats['max']! / 20).ceil() * 20.0,
            ),
          ),
        ),
        const SizedBox(height: 16),
        // Estadísticas rápidas debajo de la gráfica
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _StatChip(label: 'Mín', value: '${stats['min']!.toStringAsFixed(1)} mm'),
            _StatChip(label: 'Máx', value: '${stats['max']!.toStringAsFixed(1)} mm'),
            _StatChip(label: 'Prom', value: '${stats['average']!.toStringAsFixed(1)} mm'),
            _StatChip(
              label: 'ROM',
              value: '${(stats['max']! - stats['min']!).toStringAsFixed(1)} mm',
            ),
          ],
        ),
      ],
    );
  }

  List<FlSpot> _buildSpots() {
    final List<FlSpot> spots = [];
    // Tomar cada N puntos para rendimiento (735 puntos puede ser mucho)
    final step = data.times.length > 300 ? (data.times.length ~/ 300) : 1;
    for (int i = 0; i < data.times.length; i += step) {
      spots.add(FlSpot(data.times[i], data.distances[i]));
    }
    // Asegurar el último punto
    if (spots.last.x != data.times.last) {
      spots.add(FlSpot(data.times.last, data.distances.last));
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
            color: Color(0xFF2D6A4F),
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
