import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:dorsipad/l10n/app_localizations.dart';
import 'package:dorsipad/models/measurement_data.dart';

/// Gráfica 5: Potencia vs Desplazamiento Acumulado
/// Datos: Potencia en Watts (W) desde Columna BC en eje Y,
///        Desplazamiento acumulado en metros en eje X.
/// Muestra: Cómo varía la potencia a lo largo del movimiento total acumulado (monotónico)
class PowerDistanceChart extends StatelessWidget {
  final MeasurementData data;

  const PowerDistanceChart({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cumulativeDisplacements = _calculateCumulativeDisplacement();
    final spots = _buildSpots(cumulativeDisplacements);
    final maxPower = data.rawPowers.reduce((a, b) => a > b ? a : b);
    final minPower = data.rawPowers.reduce((a, b) => a < b ? a : b);
    final maxDisplacement =
        cumulativeDisplacements.isNotEmpty ? cumulativeDisplacements.last : 0.0;

    // Align min/max to intervals for proper display
    const double yInterval = 20.0; // Watts
    const double xInterval = 0.2; // Metros
    final double minY = (minPower / yInterval).floor() * yInterval;
    final double maxY = (maxPower / yInterval).ceil() * yInterval;
    final double maxX = (maxDisplacement / xInterval).ceil() * xInterval;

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
                verticalInterval: xInterval,
                getDrawingHorizontalLine: (value) => FlLine(
                  color: value == 0
                      ? const Color(0xFF999999)
                      : const Color(0xFFE0E0E0),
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
                  axisNameWidget: Text(
                    l10n.cumulativeDisplacementUnit,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF666666),
                    ),
                  ),
                  axisNameSize: 22,
                  sideTitles: SideTitles(
                    showTitles: true,
                    getTitlesWidget: (value, meta) {
                      if (value == 0 || (value - maxDisplacement).abs() < 0.1) {
                        final label = value == 0
                            ? '0.0m'
                            : '${maxDisplacement.toStringAsFixed(2)}m';
                        return SideTitleWidget(
                          axisSide: meta.axisSide,
                          child: Text(
                            label,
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
                  axisNameWidget: Text(
                    l10n.powerUnit,
                    style: const TextStyle(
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
                  isCurved: true,
                  color: const Color(0xFFFF9800),
                  barWidth: 2.5,
                  isStrokeCapRound: true,
                  dotData: const FlDotData(show: false),
                  belowBarData: BarAreaData(
                    show: true,
                    color: const Color(0xFFFF9800).withValues(alpha: 0.12),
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
                        'Despl: ${spot.x.toStringAsFixed(3)}m\nP: ${power.toStringAsFixed(1)}W',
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
              minX: 0,
              maxX: maxX,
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
              label: l10n.peak,
              value: '${maxPower.toStringAsFixed(1)}W',
              color: const Color(0xFF4CAF50),
            ),
            _StatChip(
              label: l10n.totalDisplacement,
              value: '${maxDisplacement.toStringAsFixed(2)}m',
              color: const Color(0xFFFF9800),
            ),
            _StatChip(
              label: l10n.average,
              value: '${_calculateAverage(data.rawPowers).toStringAsFixed(1)}W',
              color: const Color(0xFF2196F3),
            ),
          ],
        ),
      ],
    );
  }

  /// Calcula el desplazamiento acumulado (suma absoluta de cambios de distancia)
  List<double> _calculateCumulativeDisplacement() {
    final List<double> cumulative = [];
    double total = 0.0;

    for (int i = 0; i < data.distanceMeters.length; i++) {
      if (i == 0) {
        cumulative.add(0.0);
      } else {
        final delta =
            (data.distanceMeters[i] - data.distanceMeters[i - 1]).abs();
        total += delta;
        cumulative.add(total);
      }
    }

    return cumulative;
  }

  /// Construye los puntos para la gráfica
  List<FlSpot> _buildSpots(List<double> cumulativeDisplacements) {
    final List<FlSpot> spots = [];
    final step = 3; // Sample every 3rd point

    for (int i = 0; i < cumulativeDisplacements.length; i += step) {
      spots.add(FlSpot(cumulativeDisplacements[i], data.rawPowers[i]));
    }

    // Ensure last point is included
    if (spots.isEmpty || (spots.last.x != cumulativeDisplacements.last)) {
      spots.add(FlSpot(cumulativeDisplacements.last, data.rawPowers.last));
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
