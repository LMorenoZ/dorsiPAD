import 'package:flutter/material.dart';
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

  static const List<Map<String, String>> chartData = [
    {
      'title': 'Distancia vs Tiempo',
      'description': 'Muestra el rango de movimiento a lo largo del tiempo',
      'yAxis': 'Distancia (mm)',
      'xAxis': 'Tiempo (s)',
    },
    {
      'title': 'Fuerza vs Tiempo',
      'description': 'Evolución de la fuerza aplicada durante el ejercicio',
      'yAxis': 'Fuerza (N)',
      'xAxis': 'Tiempo (s)',
    },
    {
      'title': 'Repeticiones vs Tiempo',
      'description': 'Número de repeticiones y ángulo alcanzado a lo largo del ejercicio',
      'yAxis': 'Repeticiones / Ángulo (°)',
      'xAxis': 'Tiempo (s)',
    },
    {
      'title': 'Potencia',
      'description': 'Potencia instantánea durante el movimiento (Día 1)',
      'yAxis': 'Potencia (W)',
      'xAxis': 'Tiempo (s)',
    },
    {
      'title': 'Potencia vs Distancia',
      'description': 'Potencia en relación a la posición del pie durante el movimiento',
      'yAxis': 'Potencia (W)',
      'xAxis': 'Distancia (m)',
    },
    // {
    //   'title': 'Trabajo Acumulado',
    //   'description': 'Trabajo total acumulado durante la sesión',
    //   'yAxis': 'Trabajo (J)',
    //   'xAxis': 'Tiempo (s)',
    // },
    // {
    //   'title': 'Métricas Resumidas',
    //   'description': 'Resumen de métricas clave del ejercicio',
    //   'yAxis': 'Valor',
    //   'xAxis': 'Métrica',
    // },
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

  void _goToNextChart() {
    if (_currentIndex < chartData.length - 1) {
      setState(() {
        _currentIndex++;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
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
                  child: _buildChartArea(),
                ),
              ),
              const SizedBox(height: 24),

              // Descripción
              Text(
                'Descripción',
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
              if (_data != null && (_currentIndex == 0 || _currentIndex == 1 || _currentIndex == 2 || _currentIndex == 3 || _currentIndex == 4))
                _buildRealStatistics()
              else
                _buildPlaceholderStatistics(),

              const SizedBox(height: 32),

              // Botones de navegación
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _currentIndex > 0 ? _goToPreviousChart : null,
                      icon: const Icon(Icons.arrow_back),
                      label: const Text('Anterior'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed:
                          _currentIndex < chartData.length - 1
                              ? _goToNextChart
                              : null,
                      icon: const Icon(Icons.arrow_forward),
                      label: const Text('Siguiente'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Indicador de posición
              Center(
                child: Text(
                  'Gráfica ${_currentIndex + 1} de ${chartData.length}',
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

  Widget _buildChartArea() {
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

    return _buildPlaceholderChart();
  }

  Widget _buildPlaceholderChart() {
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

  Widget _buildRealStatistics() {
    final rows = _currentIndex == 0
        ? _distanceStatRows()
        : _currentIndex == 1
            ? _forceStatRows()
            : _currentIndex == 2
                ? _cumulativeDistanceStatRows()
                : _currentIndex == 3
                    ? _powerStatRows()
                    : _powerDistanceStatRows();

    return Card(
      elevation: 1,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Estadísticas',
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

  List<Widget> _distanceStatRows() {
    final s = _data!.getStatistics(_data!.distances);
    return [
      _buildStatisticRow('Máximo', '${s['max']!.toStringAsFixed(1)} mm'),
      const SizedBox(height: 12),
      _buildStatisticRow('Mínimo', '${s['min']!.toStringAsFixed(1)} mm'),
      const SizedBox(height: 12),
      _buildStatisticRow('Promedio', '${s['average']!.toStringAsFixed(1)} mm'),
      const SizedBox(height: 12),
      _buildStatisticRow('Desv. estándar', '${s['stdev']!.toStringAsFixed(2)} mm'),
      const SizedBox(height: 12),
      _buildStatisticRow('ROM', '${(s['max']! - s['min']!).toStringAsFixed(1)} mm'),
      const SizedBox(height: 12),
      _buildStatisticRow('Muestras', '${_data!.times.length}'),
      const SizedBox(height: 12),
      _buildStatisticRow('Tiempo total', '${_data!.totalTime.toStringAsFixed(2)} s'),
    ];
  }

  List<Widget> _forceStatRows() {
    final s = _data!.getStatistics(_data!.forces);
    String fmt(double v) => '${v.toStringAsFixed(2)} N';
    return [
      _buildStatisticRow('Fuerza pico', fmt(s['max']!)),
      const SizedBox(height: 12),
      _buildStatisticRow('Fuerza mínima', fmt(s['min']!)),
      const SizedBox(height: 12),
      _buildStatisticRow('Fuerza promedio', fmt(s['average']!)),
      const SizedBox(height: 12),
      _buildStatisticRow('Desv. estándar', fmt(s['stdev']!)),
      const SizedBox(height: 12),
      _buildStatisticRow('Presión pico', '${_data!.maxPressure.toStringAsFixed(2)} psi'),
      const SizedBox(height: 12),
      _buildStatisticRow('Presión promedio', '${_data!.averagePressure.toStringAsFixed(2)} psi'),
    ];
  }

  List<Widget> _cumulativeDistanceStatRows() {
    // Estadísticas para Stepped vs Time: Repeticiones y Ángulo
    const double repInterval = 1.47; // Segundos por repetición
    const int maxReps = 10;
    final maxTime = _data!.times.last;
    final completedReps = ((maxTime / repInterval).ceilToDouble() > maxReps
        ? maxReps
        : (maxTime / repInterval).ceilToDouble()).toInt();

    final angleStats = _data!.getStatistics(_data!.angles);
    final minAngle = angleStats['min']!;
    final maxAngle = angleStats['max']!;
    final avgAngle = angleStats['average']!;

    return [
      _buildStatisticRow('Repeticiones completadas', '$completedReps/$maxReps'),
      const SizedBox(height: 12),
      _buildStatisticRow('Ángulo máximo', '${maxAngle.toStringAsFixed(1)}°'),
      const SizedBox(height: 12),
      _buildStatisticRow('Ángulo mínimo', '${minAngle.toStringAsFixed(1)}°'),
      const SizedBox(height: 12),
      _buildStatisticRow('Ángulo promedio', '${avgAngle.toStringAsFixed(1)}°'),
      const SizedBox(height: 12),
      _buildStatisticRow('Rango de ángulo', '${(maxAngle - minAngle).toStringAsFixed(1)}°'),
      const SizedBox(height: 12),
      _buildStatisticRow('Tiempo total', '${_data!.totalTime.toStringAsFixed(2)} s'),
    ];
  }

  List<Widget> _powerStatRows() {
    final s = _data!.getStatistics(_data!.powers);
    String fmt(double v) => '${v.toStringAsFixed(2)} W';
    return [
      _buildStatisticRow('Potencia pico', fmt(s['max']!)),
      const SizedBox(height: 12),
      _buildStatisticRow('Potencia mínima', fmt(s['min']!)),
      const SizedBox(height: 12),
      _buildStatisticRow('Potencia promedio', fmt(s['average']!)),
      const SizedBox(height: 12),
      _buildStatisticRow('Desv. estándar', fmt(s['stdev']!)),
      const SizedBox(height: 12),
      _buildStatisticRow('Tiempo total', '${_data!.totalTime.toStringAsFixed(2)} s'),
    ];
  }

  List<Widget> _powerDistanceStatRows() {
    final distanceStat = _data!.getStatistics(_data!.distanceMeters);
    final powerStat = _data!.getStatistics(_data!.rawPowers);

    return [
      _buildStatisticRow('Potencia pico', '${powerStat['max']!.toStringAsFixed(2)} W'),
      const SizedBox(height: 12),
      _buildStatisticRow('Potencia mínima', '${powerStat['min']!.toStringAsFixed(2)} W'),
      const SizedBox(height: 12),
      _buildStatisticRow('Potencia promedio', '${powerStat['average']!.toStringAsFixed(2)} W'),
      const SizedBox(height: 12),
      _buildStatisticRow('Rango de distancia', '${(distanceStat['max']! - distanceStat['min']!).toStringAsFixed(3)} m'),
      const SizedBox(height: 12),
      _buildStatisticRow('Distancia máxima', '${distanceStat['max']!.toStringAsFixed(3)} m'),
    ];
  }

  Widget _buildPlaceholderStatistics() {
    return Card(
      elevation: 1,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Estadísticas',
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF333333),
                  ),
            ),
            const SizedBox(height: 16),
            _buildStatisticRow('Máximo', '---'),
            const SizedBox(height: 12),
            _buildStatisticRow('Mínimo', '---'),
            const SizedBox(height: 12),
            _buildStatisticRow('Promedio', '---'),
            const SizedBox(height: 12),
            _buildStatisticRow('Desviación Estándar', '---'),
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
