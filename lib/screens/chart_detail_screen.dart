import 'package:flutter/material.dart';
import 'package:dorsipad/l10n/app_localizations.dart';
import 'package:dorsipad/models/measurement_data.dart';
import 'package:dorsipad/services/data_loader.dart';
import 'package:dorsipad/widgets/distance_time_chart.dart';
import 'package:dorsipad/widgets/pressure_time_chart.dart';
import 'package:dorsipad/widgets/stepped_vs_time_chart.dart';
import 'package:dorsipad/widgets/power_time_chart.dart';
import 'package:dorsipad/widgets/power_distance_chart.dart';

class ChartDetailScreen extends StatefulWidget {
  final int chartIndex;
  final String userName;
  final String sessionName;

  const ChartDetailScreen({
    super.key,
    required this.chartIndex,
    required this.userName,
    required this.sessionName,
  });

  @override
  State<ChartDetailScreen> createState() => _ChartDetailScreenState();
}

class _ChartDetailScreenState extends State<ChartDetailScreen> {
  late int _currentIndex;
  MeasurementData? _data;
  bool _loading = true;
  String? _error;

  List<Map<String, String>> _getChartData(AppLocalizations l10n) => [
        {
          'title': l10n.distanceVsTime,
          'description': l10n.distanceVsTimeDesc,
          'yAxis': l10n.distanceUnit,
          'xAxis': l10n.timeUnit,
        },
        {
          'title': l10n.forceVsTime,
          'description': l10n.forceVsTimeDesc,
          'yAxis': l10n.forceUnit,
          'xAxis': l10n.timeUnit,
        },
        {
          'title': l10n.repetitionsVsTime,
          'description': l10n.repetitionsVsTimeDesc,
          'yAxis': 'Repeticiones / Ángulo (°)',
          'xAxis': l10n.timeUnit,
        },
        {
          'title': l10n.power,
          'description': l10n.powerDesc,
          'yAxis': l10n.powerUnit,
          'xAxis': l10n.timeUnit,
        },
        {
          'title': l10n.powerVsDistance,
          'description': l10n.powerVsDistanceDesc,
          'yAxis': l10n.powerUnit,
          'xAxis': 'Distancia (m)',
        },
      ];

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.chartIndex;
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      final data = await DataLoader.loadTrial1();
      setState(() {
        _data = data;
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  void _goToPreviousChart() {
    if (_currentIndex > 0) {
      setState(() {
        _currentIndex--;
      });
    }
  }

  void _goToNextChart(int chartDataLength) {
    if (_currentIndex < chartDataLength - 1) {
      setState(() {
        _currentIndex++;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final chartData = _getChartData(l10n);
    final chart = chartData[_currentIndex];

    return Scaffold(
      appBar: AppBar(
        title: Text(chart['title']!),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Área de la gráfica
              Card(
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: _buildChartArea(chartData),
                ),
              ),
              const SizedBox(height: 24),

              // Descripción
              Text(
                l10n.description,
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF333333),
                    ),
              ),
              const SizedBox(height: 8),
              Text(
                chart['description']!,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: const Color(0xFF666666),
                      height: 1.6,
                    ),
              ),
              const SizedBox(height: 24),

              // Estadísticas (gráficas 0, 1, 2, 3, 4 con datos reales)
              if (_data != null &&
                  (_currentIndex == 0 ||
                      _currentIndex == 1 ||
                      _currentIndex == 2 ||
                      _currentIndex == 3 ||
                      _currentIndex == 4))
                _buildRealStatistics(l10n)
              else
                _buildPlaceholderStatistics(l10n),

              const SizedBox(height: 32),

              // Botones de navegación
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _currentIndex > 0 ? _goToPreviousChart : null,
                      icon: const Icon(Icons.arrow_back),
                      label: Text(l10n.previous),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: _currentIndex < chartData.length - 1
                          ? () => _goToNextChart(chartData.length)
                          : null,
                      icon: const Icon(Icons.arrow_forward),
                      label: Text(l10n.next),
                    ),
                  )
                ],
              ),
              const SizedBox(height: 16),

              // Indicador de posición
              Center(
                child: Text(
                  l10n.chartProgress(
                    _currentIndex + 1,
                    chartData.length,
                  ),
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: const Color(0xFF999999),
                      ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildChartArea(List<Map<String, String>> chartData) {
    if (_loading) {
      return const SizedBox(
        height: 300,
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (_error != null) {
      return SizedBox(
        height: 300,
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 48, color: Colors.red),
              const SizedBox(height: 12),
              Text('Error cargando datos:\n$_error',
                  textAlign: TextAlign.center),
            ],
          ),
        ),
      );
    }

    // Gráficas reales para índices 0, 1, 2, 3, 4; placeholders para el resto
    if (_currentIndex == 0 && _data != null) {
      return DistanceTimeChart(data: _data!);
    }

    if (_currentIndex == 1 && _data != null) {
      return PressureTimeChart(data: _data!);
    }

    if (_currentIndex == 2 && _data != null) {
      return SteppedVsTimeChart(data: _data!);
    }

    if (_currentIndex == 3 && _data != null) {
      return PowerTimeChart(data: _data!);
    }

    if (_currentIndex == 4 && _data != null) {
      return PowerDistanceChart(data: _data!);
    }

    return _buildPlaceholderChart(chartData);
  }

  Widget _buildPlaceholderChart(List<Map<String, String>> chartData) {
    final chart = chartData[_currentIndex];
    return Container(
      width: double.infinity,
      height: 300,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: const Color(0xFFF5F5F5),
        border: Border.all(
          color: const Color(0xFFE0E0E0),
          width: 1,
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.show_chart_outlined,
            size: 64,
            color: const Color(0xFFCCCCCC),
          ),
          const SizedBox(height: 16),
          Text(
            'Gráfica ${_currentIndex + 1} - Próximamente',
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: const Color(0xFF999999),
                  fontWeight: FontWeight.w500,
                ),
          ),
          const SizedBox(height: 8),
          Text(
            '${chart['title']!}\n${chart['yAxis']!} vs ${chart['xAxis']!}',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: const Color(0xFFCCCCCC),
                ),
          ),
        ],
      ),
    );
  }

  Widget _buildRealStatistics(AppLocalizations l10n) {
    final rows = _currentIndex == 0
        ? _distanceStatRows(l10n)
        : _currentIndex == 1
            ? _forceStatRows(l10n)
            : _currentIndex == 2
                ? _cumulativeDistanceStatRows(l10n)
                : _currentIndex == 3
                    ? _powerStatRows(l10n)
                    : _powerDistanceStatRows(l10n);

    return Card(
      elevation: 1,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.statistics,
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF333333),
                  ),
            ),
            const SizedBox(height: 16),
            ...rows,
          ],
        ),
      ),
    );
  }

  List<Widget> _distanceStatRows(AppLocalizations l10n) {
    final s = _data!.getStatistics(_data!.distances);
    return [
      _buildStatisticRow(l10n.maximum, '${s['max']!.toStringAsFixed(1)} mm'),
      const SizedBox(height: 12),
      _buildStatisticRow(l10n.minimum, '${s['min']!.toStringAsFixed(1)} mm'),
      const SizedBox(height: 12),
      _buildStatisticRow(
          l10n.average, '${s['average']!.toStringAsFixed(1)} mm'),
      const SizedBox(height: 12),
      _buildStatisticRow(
          l10n.standardDeviation, '${s['stdev']!.toStringAsFixed(2)} mm'),
      const SizedBox(height: 12),
      _buildStatisticRow(
          l10n.rom, '${(s['max']! - s['min']!).toStringAsFixed(1)} mm'),
      const SizedBox(height: 12),
      _buildStatisticRow(l10n.samples, '${_data!.times.length}'),
      const SizedBox(height: 12),
      _buildStatisticRow(
          l10n.totalTime, '${_data!.totalTime.toStringAsFixed(2)} s'),
    ];
  }

  List<Widget> _forceStatRows(AppLocalizations l10n) {
    final s = _data!.getStatistics(_data!.forces);
    String fmt(double v) => '${v.toStringAsFixed(2)} N';
    return [
      _buildStatisticRow(l10n.peakForce, fmt(s['max']!)),
      const SizedBox(height: 12),
      _buildStatisticRow(l10n.minForce, fmt(s['min']!)),
      const SizedBox(height: 12),
      _buildStatisticRow(l10n.avgForce, fmt(s['average']!)),
      const SizedBox(height: 12),
      _buildStatisticRow(l10n.standardDeviation, fmt(s['stdev']!)),
      const SizedBox(height: 12),
      _buildStatisticRow(
          l10n.peakPressure, '${_data!.maxPressure.toStringAsFixed(2)} psi'),
      const SizedBox(height: 12),
      _buildStatisticRow(
          l10n.avgPressure, '${_data!.averagePressure.toStringAsFixed(2)} psi'),
    ];
  }

  List<Widget> _cumulativeDistanceStatRows(AppLocalizations l10n) {
    // Estadísticas para Stepped vs Time: Repeticiones y Ángulo
    const double repInterval = 1.47; // Segundos por repetición
    const int maxReps = 10;
    final maxTime = _data!.times.last;
    final completedReps = ((maxTime / repInterval).ceilToDouble() > maxReps
            ? maxReps
            : (maxTime / repInterval).ceilToDouble())
        .toInt();

    final angleStats = _data!.getStatistics(_data!.angles);
    final minAngle = angleStats['min']!;
    final maxAngle = angleStats['max']!;
    final avgAngle = angleStats['average']!;

    return [
      _buildStatisticRow(l10n.completedReps, '$completedReps/$maxReps'),
      const SizedBox(height: 12),
      _buildStatisticRow(l10n.maxAngle, '${maxAngle.toStringAsFixed(1)}°'),
      const SizedBox(height: 12),
      _buildStatisticRow(l10n.minAngle, '${minAngle.toStringAsFixed(1)}°'),
      const SizedBox(height: 12),
      _buildStatisticRow(l10n.avgAngle, '${avgAngle.toStringAsFixed(1)}°'),
      const SizedBox(height: 12),
      _buildStatisticRow(
          l10n.angleRange, '${(maxAngle - minAngle).toStringAsFixed(1)}°'),
      const SizedBox(height: 12),
      _buildStatisticRow(
          l10n.totalTime, '${_data!.totalTime.toStringAsFixed(2)} s'),
    ];
  }

  List<Widget> _powerStatRows(AppLocalizations l10n) {
    final s = _data!.getStatistics(_data!.powers);
    String fmt(double v) => '${v.toStringAsFixed(2)} W';
    return [
      _buildStatisticRow(l10n.peakPower, fmt(s['max']!)),
      const SizedBox(height: 12),
      _buildStatisticRow(l10n.minPower, fmt(s['min']!)),
      const SizedBox(height: 12),
      _buildStatisticRow(l10n.avgPower, fmt(s['average']!)),
      const SizedBox(height: 12),
      _buildStatisticRow(l10n.standardDeviation, fmt(s['stdev']!)),
      const SizedBox(height: 12),
      _buildStatisticRow(
          l10n.totalTime, '${_data!.totalTime.toStringAsFixed(2)} s'),
    ];
  }

  List<Widget> _powerDistanceStatRows(AppLocalizations l10n) {
    final distanceStat = _data!.getStatistics(_data!.distanceMeters);
    final powerStat = _data!.getStatistics(_data!.rawPowers);

    return [
      _buildStatisticRow(
          l10n.peakPower, '${powerStat['max']!.toStringAsFixed(2)} W'),
      const SizedBox(height: 12),
      _buildStatisticRow(
          l10n.minPower, '${powerStat['min']!.toStringAsFixed(2)} W'),
      const SizedBox(height: 12),
      _buildStatisticRow(
          l10n.avgPower, '${powerStat['average']!.toStringAsFixed(2)} W'),
      const SizedBox(height: 12),
      _buildStatisticRow(l10n.distanceRange,
          '${(distanceStat['max']! - distanceStat['min']!).toStringAsFixed(3)} m'),
      const SizedBox(height: 12),
      _buildStatisticRow(
          l10n.maxDistance, '${distanceStat['max']!.toStringAsFixed(3)} m'),
    ];
  }

  Widget _buildPlaceholderStatistics(AppLocalizations l10n) {
    return Card(
      elevation: 1,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.statistics,
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF333333),
                  ),
            ),
            const SizedBox(height: 16),
            _buildStatisticRow(l10n.maximum, '---'),
            const SizedBox(height: 12),
            _buildStatisticRow(l10n.minimum, '---'),
            const SizedBox(height: 12),
            _buildStatisticRow(l10n.average, '---'),
            const SizedBox(height: 12),
            _buildStatisticRow(l10n.standardDeviation, '---'),
          ],
        ),
      ),
    );
  }

  Widget _buildStatisticRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: const Color(0xFF666666),
              ),
        ),
        Text(
          value,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: const Color(0xFF2D6A4F),
              ),
        ),
      ],
    );
  }
}
