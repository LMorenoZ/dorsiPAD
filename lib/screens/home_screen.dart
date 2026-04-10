import 'package:flutter/material.dart';
import 'package:dorsipad/l10n/app_localizations.dart';

class HomeScreen extends StatefulWidget {
  final String userName;
  final String sessionName;

  const HomeScreen({
    super.key,
    required this.userName,
    required this.sessionName,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Map<String, dynamic>> _getCharts(AppLocalizations l10n) => [
        {
          'title': l10n.distanceVsTime,
          'icon': Icons.trending_up,
          'color': const Color(0xFF2D6A4F),
          'description': l10n.rangeOfMotion,
          'route': '/chart',
          'chartIndex': 0,
        },
        {
          'title': l10n.forceVsTime,
          'icon': Icons.fitness_center,
          'color': const Color(0xFF1565C0),
          'description': l10n.forceEvolution,
          'route': '/chart',
          'chartIndex': 1,
        },
        {
          'title': l10n.repetitionsVsTime,
          'icon': Icons.repeat,
          'color': const Color(0xFF6A4C93),
          'description': l10n.repProgress,
          'route': '/chart',
          'chartIndex': 2,
        },
        {
          'title': l10n.power,
          'icon': Icons.bolt,
          'color': const Color(0xFFF57C00),
          'description': l10n.powerOfMovement,
          'route': '/chart',
          'chartIndex': 3,
        },
        {
          'title': l10n.powerVsDistance,
          'icon': Icons.show_chart,
          'color': const Color(0xFFE91E63),
          'description': l10n.powerByFootPosition,
          'route': '/chart',
          'chartIndex': 4,
        },
        // {
        //   'title': 'Trabajo Acumulado',
        //   'icon': Icons.assessment,
        //   'color': Color(0xFF00897B),
        //   'description': 'Fatiga acumulativa',
        //   'route': '/chart',
        //   'chartIndex': 5,
        // },
        // {
        //   'title': 'Métricas Resumidas',
        //   'icon': Icons.dashboard,
        //   'color': Color(0xFF5E35B1),
        //   'description': 'Dashboard de KPIs',
        //   'route': '/chart',
        //   'chartIndex': 6,
        // },
      ];

  void _navigateToChart(int index) {
    Navigator.of(context).pushNamed(
      '/chart',
      arguments: {
        'chartIndex': index,
        'userName': widget.userName,
        'sessionName': widget.sessionName,
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final charts = _getCharts(l10n);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.appTitle),
        elevation: 0,
        // actions: [
        //   PopupMenuButton(
        //     itemBuilder: (context) => [
        //       PopupMenuItem(
        //         child: const Text('Cargar archivo'),
        //         onTap: () {
        //           ScaffoldMessenger.of(context).showSnackBar(
        //             const SnackBar(
        //               content: Text('Funcionalidad en desarrollo'),
        //             ),
        //           );
        //         },
        //       ),
        //       PopupMenuItem(
        //         child: const Text('Historial'),
        //         onTap: () {
        //           ScaffoldMessenger.of(context).showSnackBar(
        //             const SnackBar(
        //               content: Text('Funcionalidad en desarrollo'),
        //             ),
        //           );
        //         },
        //       ),
        //     ],
        //   ),
        // ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Encabezado con saludo
              Text(
                l10n.hello(widget.userName),
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF2D6A4F),
                    ),
              ),
              const SizedBox(height: 4),
              Text(
                l10n.session(widget.sessionName),
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: const Color(0xFF666666),
                    ),
              ),
              const SizedBox(height: 32),

              // Título de sección
              Text(
                l10n.availableCharts,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF333333),
                    ),
              ),
              const SizedBox(height: 16),

              // Grid de gráficas
              GridView.builder(
                physics: const NeverScrollableScrollPhysics(),
                shrinkWrap: true,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 1,
                ),
                itemCount: charts.length,
                itemBuilder: (context, index) {
                  final chart = charts[index];
                  return ChartButton(
                    title: chart['title'],
                    description: chart['description'],
                    icon: chart['icon'],
                    color: chart['color'],
                    onTap: () => _navigateToChart(index),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class ChartButton extends StatelessWidget {
  final String title;
  final String description;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const ChartButton({
    super.key,
    required this.title,
    required this.description,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 1,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  icon,
                  color: color,
                  size: 28,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                title,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF333333),
                    ),
              ),
              const SizedBox(height: 4),
              Text(
                description,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: const Color(0xFF999999),
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
