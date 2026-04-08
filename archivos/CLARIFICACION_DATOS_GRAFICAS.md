# Clarificación: Datos del Excel y Gráficas para Flutter

## PREGUNTA 1: ¿Datos crudos vs Calculados?

### ✅ SÍ, es completamente posible

---

### **A. ESTRUCTURA DEL EXCEL (LiloStick.xlsx - Hoja "Trial 1")**

| Tipo | Columnas | Descripción | Acción |
|------|----------|-------------|--------|
| **Datos Crudos** | **A, B, C** | Sin fórmulas, valores directos del sensor | **EXTRAER DIRECTAMENTE** |
| **Datos Calculados** | **D a CI** (84 columnas) | Fórmulas derivadas de A, B, C | **ADAPTAR FÓRMULAS A DART** |
| **Filas de datos** | 3 a 737 | 735 muestras de mediciones | Usar para cálculos |

---

### **B. LOS 3 DATOS CRUDOS (REALES)**

```
Columna A: Time (s) - TIEMPO
  ├─ Rango: Varía según duración del test
  ├─ Unidad: Segundos
  └─ Significado: Timestamp de cada medición

Columna B: Pressure (psi) - PRESIÓN
  ├─ Rango: Varía según dispositivo
  ├─ Unidad: psi (libras por pulgada cuadrada)
  └─ Significado: Presión medida en cada instante

Columna C: Distance (mm) - DISTANCIA
  ├─ Rango: Varía según movimiento
  ├─ Unidad: Milímetros
  └─ Significado: Desplazamiento/posición en cada instante
```

**Nota**: Estos son datos de un **sensor biomecánico** (probablemente de una máquina/prensa de ejercicio)

**Estrategia en Flutter:**
```dart
// Extraer solo estos 3 valores por fila
List<double> amplitudes = [28.126, 28.146, ...];  // Columna A
List<double> velocities = [5.32, 4.91, ...];      // Columna B
List<double> powers = [250.5, 248.2, ...];        // Columna C
```

---

### **C. LOS DATOS CALCULADOS (Columnas D - CI)**

**Patrón de fórmulas encontradas en el Excel:**

#### Tipo 1: ESTADÍSTICAS AGREGADAS
```excel
AVERAGE(A3:A737)      → Promedio de amplitud
STDEV(A3:A737)        → Desviación estándar
MAX(A3:A737)          → Máximo valor
MIN(A3:A737)          → Mínimo valor
```

**Adaptación a Dart:**
```dart
class Statistics {
  final List<double> data;
  
  double get average => data.fold(0, (a,b) => a+b) / data.length;
  double get max => data.reduce((a,b) => a > b ? a : b);
  double get min => data.reduce((a,b) => a < b ? a : b);
  
  double get standardDeviation {
    final mean = average;
    final variance = data.fold(0, (sum, val) => sum + (val - mean)*(val - mean)) / data.length;
    return sqrt(variance);
  }
}
```

#### Tipo 2: DERIVADAS SIMPLES
```excel
Velocity = Distance / Time
Power = Force * Velocity
Work = Force * Distance
Torque = Force * Radius
```

**Adaptación a Dart:**
```dart
double velocity = distance / time;
double power = force * velocity;
double work = force * distance;
double torque = force * radius;
```

#### Tipo 3: AGREGACIONES EN VENTANA
```excel
Average Velocity (m/s)          → AVERAGE(velocities)
Max Force (N)                   → MAX(forces)
Total Work (J)                  → SUM(works)
Peak Power (W)                  → MAX(powers)
```

**Adaptación a Dart:**
```dart
double avgVelocity = velocities.fold(0, (a,b) => a+b) / velocities.length;
double maxForce = forces.reduce((a,b) => a > b ? a : b);
double totalWork = works.fold(0, (a,b) => a + b);
double peakPower = powers.reduce((a,b) => a > b ? a : b);
```

#### Tipo 4: FUNCIONES TRIGONOMÉTRICAS (Ángulos)
```excel
IFERROR(DEGREES(ASIN(AB3/R3)), 0)
  → Calcular ángulo (radianes → grados) con manejo de errores
```

**Adaptación a Dart:**
```dart
import 'dart:math';

double angle = asin(value) * 180 / pi;  // Radianes → grados
if (angle.isNaN) angle = 0;  // IFERROR
```

---

## **RESUMEN DEL FLUJO: EXCEL → FLUTTER**

```
┌──────────────────────────────────────────────────────────────┐
│ Excel (LiloStick.xlsx)                                       │
├──────────────────────────────────────────────────────────────┤
│ Fila 3-737: A(737 valores), B(737 valores), C(737 valores)   │
└──────────────────────────────────────────────────────────────┘
                              ↓
┌──────────────────────────────────────────────────────────────┐
│ Flutter - ExcelLoader                                        │
├──────────────────────────────────────────────────────────────┤
│ 1. Extraer A, B, C → List<double>                            │
│ 2. Crear modelos de datos                                    │
│ 3. Calcular estadísticas y derivadas en Dart                │
└──────────────────────────────────────────────────────────────┘
                              ↓
┌──────────────────────────────────────────────────────────────┐
│ Clases de Modelos                                            │
├──────────────────────────────────────────────────────────────┤
│ - RawMeasurement (A, B, C)                                   │
│ - Statistics (MAX, MIN, AVG, STDEV)                          │
│ - DerivedMetrics (operaciones, trigonometría)               │
└──────────────────────────────────────────────────────────────┘
                              ↓
┌──────────────────────────────────────────────────────────────┐
│ Gráficas en Flutter (fl_chart)                               │
├──────────────────────────────────────────────────────────────┤
│ ✓ LineChart, BarChart, ScatterChart, AreaChart              │
└──────────────────────────────────────────────────────────────┘
```

---

---

## PREGUNTA 2: ¿Qué Gráficas según los Wireframes?

### ✅ ANÁLISIS DE LOS WIREFRAMES (1.png) + DATOS REALES

Con datos de **Time, Pressure, Distance** y sus **derivadas biomecánicas** (Velocity, Force, Power, Work, Torque), aquí están las gráficas relevantes:

---

### **1️⃣ GRÁFICA DE LÍNEA - Distancia vs Tiempo**
- **Wireframe**: "Workout Tracking" / "Range of Motion"
- **Datos**: Columna C (Distance en mm) vs Columna A (Time en s)
- **Qué muestra**: Cómo varía la posición a lo largo del movimiento
- **Uso**: Ver trayectoria, ROM (Range of Motion), consistencia
- **Tipo en fl_chart**: `LineChart`

```dart
List<FlSpot> spots = [];
for (int i = 0; i < times.length; i++) {
  spots.add(FlSpot(times[i], distances[i]));
}
```

---

### **2️⃣ GRÁFICA DE LÍNEA - Presión vs Tiempo**
- **Wireframe**: "Power Spectrum Results" (pero reinterpretado como presión)
- **Datos**: Columna B (Pressure en psi) vs Columna A (Time en s)
- **Qué muestra**: Evolución de la presión aplicada durante el ejercicio
- **Uso**: Detectar picos, caídas, estabilidad
- **Tipo en fl_chart**: `LineChart`

```dart
List<FlSpot> spots = [];
for (int i = 0; i < times.length; i++) {
  spots.add(FlSpot(times[i], pressures[i]));
}
```

---

### **3️⃣ GRÁFICA DE LÍNEA SUPERPUESTA - Presión + Distancia en Tiempo**
- **Wireframe**: "Time Series Comparison"
- **Datos**: B (Pressure) + C (Distance) ambos vs A (Time)
- **Qué muestra**: Relación temporal entre presión y movimiento
- **Uso**: Ver si presión y distancia están sincronizadas
- **Tipo en fl_chart**: `LineChart` con 2 series

```dart
lineBarsData: [
  LineBarData(spots: pressureSpots, color: Colors.red),
  LineBarData(spots: distanceSpots, color: Colors.blue),
]
```

---

### **4️⃣ GRÁFICA DE DISPERSIÓN - Presión vs Distancia**
- **Wireframe**: "Force vs Velocity" (pero con datos disponibles)
- **Datos**: Columna B (Pressure) vs Columna C (Distance)
- **Qué muestra**: Relación entre presión aplicada y desplazamiento
- **Uso**: Analizar eficiencia (¿Máxima presión en punto específico?)
- **Tipo en fl_chart**: `ScatterChart`

```dart
for (int i = 0; i < minLength; i++) {
  spots.add(FlSpot(distances[i], pressures[i]));
}
```

---

### **5️⃣ GRÁFICA DE LÍNEA - Potencia vs Tiempo**
- **Wireframe**: "Energy Over Time" / "Power Output"
- **Datos**: Columna "Power (W)" (índice 47) vs Columna A (Time)
- **Qué muestra**: Potencia instantánea a lo largo del ejercicio
- **Uso**: Detectar picos de potencia, fatiga
- **Tipo en fl_chart**: `LineChart`

```dart
// Power es una columna calculada (índice 47)
List<FlSpot> spots = [];
for (int i = 0; i < times.length; i++) {
  spots.add(FlSpot(times[i], powers[i]));
}
```

---

### **6️⃣ GRÁFICA DE ÁREA - Trabajo Acumulado**
- **Wireframe**: "Cumulative Energy" / "Total Work"
- **Datos**: Suma progresiva de "Work (J)" (índice 51) vs Time
- **Qué muestra**: Trabajo total acumulado durante la sesión
- **Uso**: Fatiga acumulativa, progresión
- **Tipo en fl_chart**: `AreaChart`

```dart
List<double> cumulativeWork = [];
double sum = 0;
for (double work in works) {
  sum += work;
  cumulativeWork.add(sum);
}
```

---

### **7️⃣ GRÁFICA DE BARRAS - Métricas Resumidas (KPIs)**
- **Wireframe**: "Metrics Summary" / "Performance Dashboard"
- **Datos**: Estadísticas agregadas (Max, Avg, Total)
- **Qué muestra**: Resumen de 8-12 KPIs principales
- **Uso**: Dashboard de una vistazo
- **Tipo en fl_chart**: `BarChart` (horizontal=true)

```dart
// Métricas principales
Map<String, double> kpis = {
  'Max Pressure': maxPressure,
  'Avg Velocity': avgVelocity,
  'Peak Power': peakPower,
  'Total Work': totalWork,
  'Max Force': maxForce,
  'Avg Torque': avgTorque,
};
```

---

### **8️⃣ GRÁFICA DE LÍNEA SUPERPUESTA - Velocidad + Fuerza + Potencia**
- **Wireframe**: "Multi-Metric Analysis"
- **Datos**: 3 series derivadas vs Time
- **Qué muestra**: Cómo se correlacionan velocidad, fuerza y potencia
- **Uso**: Análisis biomecánico completo
- **Tipo en fl_chart**: `LineChart` con 3 series

```dart
lineBarsData: [
  LineBarData(spots: velocitySpots, color: Colors.blue),
  LineBarData(spots: forceSpots, color: Colors.red),
  LineBarData(spots: powerSpots, color: Colors.green),
]
```

---

## **TABLA RESUMEN: WIREFRAMES → DATOS → GRÁFICAS (CORREGIDA)**

| # | Gráfica | Wireframe | Datos (Columnas) | Tipo fl_chart | Complejidad |
|---|---------|-----------|------------------|---------------|-------------|
| 1 | Distancia vs Tiempo | Workout Tracking | C vs A | LineChart | ⭐ |
| 2 | Presión vs Tiempo | Power Results | B vs A | LineChart | ⭐ |
| 3 | Presión + Distancia | Time Series | B+C vs A | LineChart | ⭐⭐ |
| 4 | Presión vs Distancia | Force-Velocity | B vs C (scatter) | ScatterChart | ⭐ |
| 5 | Potencia vs Tiempo | Energy Over Time | Power(W) vs A | LineChart | ⭐ |
| 6 | Trabajo Acumulado | Cumulative Energy | Suma(Work) vs A | AreaChart | ⭐ |
| 7 | KPIs Resumidas | Metrics Summary | Max/Avg/Total | BarChart | ⭐ |
| 8 | Velocidad+Fuerza+Potencia | Multi-Metric | 3 series vs A | LineChart | ⭐⭐ |

---

## **RECOMENDACIÓN: IMPLEMENTAR EN ORDEN**

**Fase 1 (MVP)**: Gráficas 1, 2, 4, 5, 7
- Cobertura de wireframes principales
- Máxima utilidad para análisis biomecánico
- Datos directamente disponibles en Excel
- Tiempo estimado: ~2-3 horas

**Fase 2 (Complementarias)**: Gráficas 3, 6, 8
- Análisis integrado de múltiples variables
- Perspectiva de acumulación y tendencias

**Fase 3 (Opcional)**: Visualizaciones avanzadas
- Gráficas 3D, heatmaps, análisis de comparativa

---

## **PRÓXIMO PASO EN DESARROLLO**

Una vez aprobado este análisis, procederemos con:

1. **Crear estructura de datos en Dart** 
   - Modelo `MeasurementData` con: Time, Pressure, Distance, y derivadas

2. **Cargar datos desde Excel** usando `excel` package
   - Extraer columnas A (Time), B (Pressure), C (Distance)
   - Calcular columnas derivadas (Velocity, Force, Power, Work, Torque)

3. **Crear widgets de gráficas** 
   - `DistanceTimeChart` (LineChart)
   - `PressureTimeChart` (LineChart)
   - `PressureDistanceChart` (ScatterChart)
   - `PowerTimeChart` (LineChart)
   - `CumulativeWorkChart` (AreaChart)
   - `KPIsSummaryChart` (BarChart)

4. **Integrar en pantalla** con TabBar o PageView
   - Mostrar 5-6 gráficas principales

5. **Almacenar en SQLite** (opcional)
   - Para comparar múltiples sesiones/trials

---

¿Hay algo que quieras ajustar o aclarar antes de pasar a la etapa de código? 🚀
