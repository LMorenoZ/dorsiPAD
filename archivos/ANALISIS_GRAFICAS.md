# Analisis: Datos Excel → Graficas Flutter

## Resumen de Datos (LiloStick.xlsx)

**Hoja: Trial 1**
- **735 muestras** (filas de datos)
- **87 columnas** (canales/sensores)
- **Tipos**: Valores numéricos decimales (probablemente análisis FFT o sensor de movimiento)

### Columnas Identificadas:

| Columna | Rango | Promedio | Tipo | Uso |
|---------|-------|----------|------|-----|
| **0** | 28.13 - 42.81 | 35.47 | Amplitud/Posición | Eje Y para gráfica de línea |
| **1** | 0.5329 - 18.28 | 12.98 | Velocidad/Frecuencia | Eje X o serie temporal |
| **2** | 187 - 317 | 247.12 | Potencia/Magnitud | Altura de barras |
| **3-87** | -193 a 126,017 | Variables | Espectro/FFT | Datos espectrales para espectrograma |

---

## Wireframes Identificados y sus Gráficas

Del archivo 1.png, identifiqué estas pantallas con gráficas:

### 1. **Power Spectrum Results** (Pantalla superior derecha)
   - Muestra: **Gráfica de Barras Vertical**
   - Datos: Columnas 3-87 (espectro de potencia)
   - Frecuencias en eje X, Magnitud en eje Y
   - Ideal para mostrar "picos" de potencia en diferentes frecuencias

### 2. **Workout Tracking / Rep Analysis** (Centro)
   - Muestra: **Gráfica de Línea**
   - Datos: Columna 0 vs Índice de muestra (tiempo)
   - Tendencia de movimiento a lo largo del tiempo
   - Útil para ver consistencia de repeticiones

### 3. **Force vs Velocity** (Esquina inferior derecha)
   - Muestra: **Gráfica de Dispersión/Scatter**
   - Datos: Columna 0 (amplitud) vs Columna 2 (potencia)
   - Relación entre fuerza y velocidad
   - Típico en análisis biomecánico

### 4. **Energy Over Time** (Otros)
   - Muestra: **Gráfica de Área**
   - Datos: Suma progresiva de energía de todas las columnas
   - Muestra fatiga o aumento de esfuerzo

---

## Construccion en Flutter - Guía Paso a Paso

### Paso 1: Elegir Librería de Gráficas

**Recomendación: `fl_chart`** (más popular y estable)

```yaml
# pubspec.yaml
dependencies:
  fl_chart: ^0.65.0
```

### Paso 2: Modelo de Datos para las Mediciones

```dart
// lib/models/measurement_data.dart
class MeasurementData {
  final int id;
  final List<double> timeSeries;        // Columna 0
  final List<double> velocity;          // Columna 1
  final List<double> power;             // Columna 2
  final List<List<double>> spectrum;    // Columnas 3-87
  final DateTime timestamp;
  final String trialName;

  MeasurementData({
    required this.id,
    required this.timeSeries,
    required this.velocity,
    required this.power,
    required this.spectrum,
    required this.timestamp,
    required this.trialName,
  });

  // Parsear desde Excel
  factory MeasurementData.fromExcelRow(
    List<dynamic> row, 
    int rowIndex,
    String trialName
  ) {
    return MeasurementData(
      id: rowIndex,
      timeSeries: [double.parse(row[0].toString())],
      velocity: [double.parse(row[1].toString())],
      power: [double.parse(row[2].toString())],
      spectrum: [
        List<double>.from(
          row.sublist(3, 87).map((v) => double.parse(v.toString()))
        )
      ],
      timestamp: DateTime.now(),
      trialName: trialName,
    );
  }
}
```

### Paso 3: Grafica 1 - LINEA (Amplitud vs Tiempo)

```dart
// lib/widgets/amplitude_timeline_chart.dart
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

class AmplitudeTimelineChart extends StatelessWidget {
  final List<double> amplitudes; // Columna 0
  final String title;

  const AmplitudeTimelineChart({
    required this.amplitudes,
    this.title = 'Amplitud en el Tiempo',
  });

  @override
  Widget build(BuildContext context) {
    // Generar puntos para la gráfica
    List<FlSpot> spots = [];
    for (int i = 0; i < amplitudes.length; i++) {
      spots.add(FlSpot(i.toDouble(), amplitudes[i]));
    }

    return Card(
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            SizedBox(height: 16),
            SizedBox(
              height: 300,
              child: LineChart(
                LineChartData(
                  gridData: FlGridData(show: true),
                  titlesData: FlTitlesData(
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        interval: (amplitudes.length / 10).ceil().toDouble(),
                      ),
                    ),
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(showTitles: true),
                    ),
                  ),
                  borderData: FlBorderData(show: true),
                  lineBarsData: [
                    LineBarData(
                      spots: spots,
                      isCurved: true,
                      color: Colors.cyan,
                      barWidth: 2,
                      dotData: FlDotData(show: false),
                      belowBarData: BarAreaData(show: true),
                    ),
                  ],
                  minY: amplitudes.reduce((a, b) => a < b ? a : b) - 5,
                  maxY: amplitudes.reduce((a, b) => a > b ? a : b) + 5,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
```

**Uso en pantalla:**
```dart
AmplitudeTimelineChart(
  amplitudes: measurementData.timeSeries,
  title: 'Amplitud de Movimiento',
)
```

---

### Paso 4: Grafica 2 - BARRAS (Espectro de Potencia)

```dart
// lib/widgets/power_spectrum_chart.dart
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

class PowerSpectrumChart extends StatelessWidget {
  final List<double> spectrum; // Una fila de columnas 3-87 (85 valores)
  final String title;

  const PowerSpectrumChart({
    required this.spectrum,
    this.title = 'Espectro de Potencia',
  });

  @override
  Widget build(BuildContext context) {
    // Normalizar valores grandes para mejor visualización
    double maxValue = spectrum.reduce((a, b) => a.abs() > b.abs() ? a : b).abs();
    
    List<BarChartGroupData> barGroups = [];
    for (int i = 0; i < spectrum.length; i++) {
      double normalizedValue = (spectrum[i].abs() / maxValue) * 100;
      
      barGroups.add(
        BarChartGroupData(
          x: i,
          barRods: [
            BarChartRodData(
              toY: normalizedValue.isNaN ? 0 : normalizedValue,
              color: _getColor(normalizedValue),
              width: 2,
            ),
          ],
        ),
      );
    }

    return Card(
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            SizedBox(height: 16),
            SizedBox(
              height: 300,
              child: BarChart(
                BarChartData(
                  barGroups: barGroups,
                  titlesData: FlTitlesData(
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        interval: 10,
                        getTitlesWidget: (value, meta) {
                          return Text('${value.toInt()}');
                        },
                      ),
                    ),
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) {
                          return Text('${value.toInt()}%');
                        },
                      ),
                    ),
                  ),
                  borderData: FlBorderData(show: true),
                  gridData: FlGridData(show: true),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _getColor(double value) {
    if (value < 30) return Colors.blue;
    if (value < 60) return Colors.cyan;
    if (value < 80) return Colors.orange;
    return Colors.red;
  }
}
```

**Uso en pantalla:**
```dart
PowerSpectrumChart(
  spectrum: measurementData.spectrum[0], // Primera muestra
  title: 'Análisis de Frecuencias',
)
```

---

### Paso 5: Grafica 3 - SCATTER (Fuerza vs Velocidad)

```dart
// lib/widgets/force_velocity_chart.dart
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

class ForceVelocityChart extends StatelessWidget {
  final List<double> amplitudes;  // Columna 0 (Fuerza)
  final List<double> powers;      // Columna 2 (Potencia/Velocidad)
  final String title;

  const ForceVelocityChart({
    required this.amplitudes,
    required this.powers,
    this.title = 'Fuerza vs Potencia',
  });

  @override
  Widget build(BuildContext context) {
    // Generar puntos
    List<FlSpot> spots = [];
    int minLength = amplitudes.length < powers.length ? amplitudes.length : powers.length;
    
    for (int i = 0; i < minLength; i++) {
      spots.add(FlSpot(amplitudes[i], powers[i]));
    }

    return Card(
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            SizedBox(height: 16),
            SizedBox(
              height: 300,
              child: ScatterChart(
                ScatterChartData(
                  scatterSpots: spots
                      .map((spot) => ScatterSpot(spot.x, spot.y))
                      .toList(),
                  titlesData: FlTitlesData(
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(showTitles: true),
                    ),
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(showTitles: true),
                    ),
                  ),
                  borderData: FlBorderData(show: true),
                  gridData: FlGridData(show: true),
                  showingTooltipIndicators: [],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
```

**Uso:**
```dart
ForceVelocityChart(
  amplitudes: measurementData.timeSeries,
  powers: measurementData.power,
)
```

---

### Paso 6: Pantalla de Resultados Completa

```dart
// lib/screens/power_spectrum_results_screen.dart
import 'package:flutter/material.dart';
import 'package:my_app/models/measurement_data.dart';
import 'package:my_app/widgets/amplitude_timeline_chart.dart';
import 'package:my_app/widgets/power_spectrum_chart.dart';
import 'package:my_app/widgets/force_velocity_chart.dart';
import 'package:my_app/theme.dart';

class PowerSpectrumResultsScreen extends StatelessWidget {
  final MeasurementData measurementData;

  const PowerSpectrumResultsScreen({required this.measurementData});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('Resultados - ${measurementData.trialName}'),
        backgroundColor: AppColors.surface,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
          spacing: 24,
          children: [
            // Grafica 1: Timeline de Amplitud
            AmplitudeTimelineChart(
              amplitudes: measurementData.timeSeries,
              title: 'Amplitud de Movimiento',
            ),
            
            // Grafica 2: Espectro de Potencia
            if (measurementData.spectrum.isNotEmpty)
              PowerSpectrumChart(
                spectrum: measurementData.spectrum[0],
                title: 'Análisis de Frecuencias',
              ),
            
            // Grafica 3: Fuerza vs Velocidad
            ForceVelocityChart(
              amplitudes: measurementData.timeSeries,
              powers: measurementData.power,
              title: 'Relación Fuerza-Potencia',
            ),
            
            // Resumen de Métricas
            Card(
              color: AppColors.surface,
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Métricas Clave',
                      style: AppTextStyles.subtitle,
                    ),
                    SizedBox(height: 16),
                    _MetricRow(
                      label: 'Amplitud Max',
                      value: '${measurementData.timeSeries.reduce((a, b) => a > b ? a : b).toStringAsFixed(2)} mm',
                    ),
                    _MetricRow(
                      label: 'Velocidad Prom',
                      value: '${(measurementData.velocity.reduce((a, b) => a + b) / measurementData.velocity.length).toStringAsFixed(2)} m/s',
                    ),
                    _MetricRow(
                      label: 'Potencia Max',
                      value: '${measurementData.power.reduce((a, b) => a > b ? a : b).toStringAsFixed(0)} W',
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MetricRow extends StatelessWidget {
  final String label;
  final String value;

  const _MetricRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: AppTextStyles.body),
          Text(value, style: AppTextStyles.metric),
        ],
      ),
    );
  }
}
```

---

## Importar Datos desde Excel

Para cargar los datos del Excel en la app:

```dart
// lib/services/excel_loader.dart
import 'package:excel/excel.dart';
import 'package:flutter/services.dart';
import 'package:my_app/models/measurement_data.dart';

class ExcelLoader {
  static Future<List<MeasurementData>> loadFromAssets(String filePath) async {
    try {
      final fileData = await rootBundle.load(filePath);
      final bytes = fileData.buffer.asUint8List();
      
      var excel = Excel.decodeBytes(bytes);
      var sheet = excel.tables['Trial 1'];
      
      List<MeasurementData> measurements = [];
      
      for (int row = 1; row < sheet!.maxRows; row++) {
        final rowData = sheet.row(row);
        if (rowData.isNotEmpty) {
          measurements.add(
            MeasurementData.fromExcelRow(rowData, row, 'Trial 1')
          );
        }
      }
      
      return measurements;
    } catch (e) {
      print('Error loading Excel: $e');
      return [];
    }
  }
}
```

**Agregar a pubspec.yaml:**
```yaml
dependencies:
  excel: ^3.0.0
```

---

## Resumen de Implementación

| Gráfica | Tipo | Datos | Pantalla | Librería |
|---------|------|-------|----------|----------|
| **Amplitud en Tiempo** | Línea | Col 0 | Workout Tracking | fl_chart |
| **Espectro de Potencia** | Barras | Col 3-87 | Power Spectrum Results | fl_chart |
| **Fuerza vs Potencia** | Scatter | Col 0 vs 2 | Analysis Results | fl_chart |
| **Energía Acumulada** | Área | Suma progresiva | Progress Screen | fl_chart |

---

## Flujo de Datos en la App

```
Excel (LiloStick.xlsx)
    ↓
ExcelLoader.loadFromAssets()
    ↓
List<MeasurementData>
    ↓
PowerSpectrumResultsScreen
    ├── AmplitudeTimelineChart
    ├── PowerSpectrumChart
    ├── ForceVelocityChart
    └── Métricas resumen
```

---

## Próximos Pasos Recomendados

1. **Instalar fl_chart y excel** en pubspec.yaml
2. **Crear la carpeta assets/** y copiar LiloStick.xlsx
3. **Implementar MeasurementData model**
4. **Crear cada widget de gráfica** (timeline, spectrum, scatter)
5. **Integrar ExcelLoader** en la pantalla de resultados
6. **Ajustar escalas y colores** según tema DorsiPAD
7. **Agregar filtros/selección** de qué datos mostrar
