import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:dorsipad/models/measurement_data.dart';

/// Gráfica 4: Potencia vs Tiempo — Potencia instantánea a lo largo del ejercicio
/// Datos: Potencia en Watts (W) desde Columna BC en eje Y,
///        Columna A (Time s) en eje X.
/// Formato: LineChart mostrando picos de potencia con positivos (verde) y negativos (rojo)
class PowerTimeChart extends StatelessWidget {
  final MeasurementData data;

  const PowerTimeChart({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    final powers = data.rawPowers;
    final spots = _buildSpots(powers);
    final maxPower = powers.reduce((a, b) => a > b ? a : b);
    final minPower = powers.reduce((a, b) => a < b ? a : b);

    // Align min/max to intervals for proper display
    const double yInterval = 20.0; // Watts
    final double minY = (minPower / yInterval).floor() * yInterval;
    final double maxY = (maxPower / yInterval).ceil() * yInterval;

    // Get time range for X-axis labels
    final minTime = data.times.first;
    final maxTime = data.times.last;
    final midTime = (minTime + maxTime) / 2;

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
                getDrawingHorizontalLine: (value) => FlLine(
                  color: value == 0 ? const Color(0xFF999999) : const Color(0xFFE0E0E0),
                  strokeWidth: value == 0 ? 1.5 : 0.8,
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
                    getTitlesWidget: (value, meta) {
                      if ((value - minTime).abs() < 0.5) {
                        return SideTitleWidget(
                          axisSide: meta.axisSide,
                          child: Text(
                            '${minTime.toStringAsFixed(1)}s',
                            style: const TextStyle(
                              fontSize: 9,
                              color: Color(0xFF999999),
                            ),
                          ),
                        );
                      } else if ((value - midTime).abs() < 0.5) {
                        return SideTitleWidget(
                          axisSide: meta.axisSide,
                          child: Text(
                            '${midTime.toStringAsFixed(1)}s',
                            style: const TextStyle(
                              fontSize: 9,
                              color: Color(0xFF999999),
                            ),
                          ),
                        );
                      } else if ((value - maxTime).abs() < 0.5) {
                        return SideTitleWidget(
                          axisSide: meta.axisSide,
                          child: Text(
                            '${maxTime.toStringAsFixed(1)}s',
                            style: const TextStyle(
                              fontSize: 9,
                              color: Color(0xFF999999),
                            ),
                          ),
                        );
                      }
                      return const SizedBox.shrink();
                    },
                    reservedSize: 32,
                  ),
                ),
                leftTitles: AxisTitles(
                  axisNameWidget: const Text(
                    'Potencia (W)',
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
                  isCurved: false,
                  color: const Color(0xFF2196F3),
                  barWidth: 2.5,
                  isStrokeCapRound: true,
                  dotData: const FlDotData(show: false),
                  belowBarData: BarAreaData(
                    show: true,
                    color: const Color(0xFF2196F3).withValues(alpha: 0.12),
                  ),
                ),
              ],
              lineTouchData: LineTouchData(
                touchTooltipData: LineTouchTooltipData(
                  getTooltipItems: (touchedSpots) {
                    return touchedSpots.map((spot) {
                      final power = spot.y;
                      final bgColor = power >= 0
                          ? const Color(0xFF4CAF50)
                          : const Color(0xFFFF6B6B);
                      return LineTooltipItem(
                        'T: ${spot.x.toStringAsFixed(2)}s\nP: ${power.toStringAsFixed(1)}W',
                        TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          backgroundColor: bgColor,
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
              label: 'Pico',
              value: '${maxPower.toStringAsFixed(1)}W',
              color: const Color(0xFF4CAF50),
            ),
            _StatChip(
              label: 'Mínimo',
              value: '${minPower.toStringAsFixed(1)}W',
              color: minPower < 0 ? const Color(0xFFFF6B6B) : const Color(0xFF4CAF50),
            ),
            _StatChip(
              label: 'Promedio',
              value: '${_calculateAverage(data.rawPowers).toStringAsFixed(1)}W',
              color: const Color(0xFF2196F3),
            ),
          ],
        ),
      ],
    );
  }

  List<FlSpot> _buildSpots(List<double> powers) {
    final List<FlSpot> spots = [];
    // Sample every 3rd point to show clear peaks without overcrowding
    final step = 3;

    for (int i = 0; i < data.powers.length; i += step) {
      spots.add(FlSpot(data.times[i], powers[i]));
    }

    // Ensure last point is included
    if (spots.isEmpty || spots.last.x != data.times.last) {
      spots.add(FlSpot(data.times.last, powers.last));
    }

    return spots;
  }

  double _calculateAverage(List<double> values) {
    if (values.isEmpty) return 0;
    return values.reduce((a, b) => a + b) / values.length;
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