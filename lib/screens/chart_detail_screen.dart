import 'package:flutter/material.dart';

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

  static const List<Map<String, String>> chartData = [
    {
      'title': 'Distancia vs Tiempo',
      'description': 'Muestra el rango de movimiento a lo largo del tiempo',
      'yAxis': 'Distancia (mm)',
      'xAxis': 'Tiempo (s)',
    },
    {
      'title': 'Presión vs Tiempo',
      'description': 'Evolución de la presión aplicada durante el ejercicio',
      'yAxis': 'Presión (psi)',
      'xAxis': 'Tiempo (s)',
    },
    {
      'title': 'Presión vs Distancia',
      'description': 'Relación entre la presión aplicada y el desplazamiento',
      'yAxis': 'Distancia (mm)',
      'xAxis': 'Presión (psi)',
    },
    {
      'title': 'Potencia vs Tiempo',
      'description': 'Potencia instantánea a lo largo del ejercicio',
      'yAxis': 'Potencia (W)',
      'xAxis': 'Tiempo (s)',
    },
    {
      'title': 'Trabajo Acumulado',
      'description': 'Trabajo total acumulado durante la sesión',
      'yAxis': 'Trabajo (J)',
      'xAxis': 'Tiempo (s)',
    },
    {
      'title': 'Métricas Resumidas',
      'description': 'Resumen de métricas clave del ejercicio',
      'yAxis': 'Valor',
      'xAxis': 'Métrica',
    },
  ];

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.chartIndex;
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
                child: Container(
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
                        'Gráfica ${_currentIndex + 1} aquí',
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

              // Estadísticas
              Card(
                elevation: 1,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Estadísticas',
                        style:
                            Theme.of(context).textTheme.labelLarge?.copyWith(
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
              ),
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
