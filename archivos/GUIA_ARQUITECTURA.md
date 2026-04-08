# Guía de Arquitectura: Datos → App Flutter

## PREGUNTA 1: ¿Tengo acceso al contexto completo de la app?

**SÍ, tengo acceso completo.** Puedo ver:

```
c:\Users\luisj\Desktop\Claude Playground\my_app/
├── lib/
│   ├── main.dart (entrada de la app)
│   ├── theme.dart (diseño centralizado)
│   ├── screens/ (todas las pantallas)
│   │   ├── home_screen.dart
│   │   ├── power_spectrum_results_screen.dart (CLAVE para gráficas)
│   │   ├── one_rm_screen.dart
│   │   ├── rep_tracking_screen.dart
│   │   └── ...otras pantallas
│   └── widgets/
│       └── common_widgets.dart (componentes reutilizables)
├── pubspec.yaml (dependencias)
├── CLAUDE.md (guía del proyecto - YA LEÍDO)
└── archivos/
    ├── LiloStick.xlsx (datos)
    ├── 1.png (wireframes)
    └── ANALISIS_GRAFICAS.md (mi análisis anterior)
```

**Esto significa que puedo:**
- ✅ Leer el código existente para mantener consistencia
- ✅ Usar los colores y estilos definidos en `theme.dart`
- ✅ Reutilizar widgets de `common_widgets.dart`
- ✅ Integrar nuevas gráficas en las pantallas existentes
- ✅ Mantener el flujo de navegación actual

---

## PREGUNTA 2: ¿Tabs u otras vistas para diferentes gráficas?

**SÍ, es totalmente posible.** Aquí están las 3 opciones mejores:

### Opción A: TabBar (Recomendado para esta app)

```dart
// power_spectrum_results_screen.dart
class PowerSpectrumResultsScreen extends StatefulWidget {
  @override
  State<PowerSpectrumResultsScreen> createState() => _PowerSpectrumResultsScreenState();
}

class _PowerSpectrumResultsScreenState extends State<PowerSpectrumResultsScreen> 
    with SingleTickerProviderStateMixin {
  
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Power Spectrum Results'),
        bottom: TabBar(
          controller: _tabController,
          tabs: [
            Tab(text: 'Timeline'),
            Tab(text: 'Spectrum'),
            Tab(text: 'Force-Velocity'),
            Tab(text: 'Métricas'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          AmplitudeTimelineChart(...),      // Tab 1
          PowerSpectrumChart(...),           // Tab 2
          ForceVelocityChart(...),          // Tab 3
          MetricsSummaryView(...),          // Tab 4
        ],
      ),
    );
  }
}
```

**Ventajas:**
- Interfaz estándar en Flutter
- Consistente con Material Design
- Fácil de navegar

---

### Opción B: PageView (Swipeable)

```dart
PageView(
  controller: _pageController,
  children: [
    AmplitudeTimelineChart(...),
    PowerSpectrumChart(...),
    ForceVelocityChart(...),
    MetricsSummaryView(...),
  ],
)
```

**Ventajas:**
- Deslizar entre gráficas (más intuitivo)
- Mejor para mobile

---

### Opción C: ListView vertical (Scroll por defecto)

```dart
SingleChildScrollView(
  child: Column(
    children: [
      AmplitudeTimelineChart(...),
      PowerSpectrumChart(...),
      ForceVelocityChart(...),
      MetricsSummaryView(...),
    ],
  ),
)
```

**Ventajas:**
- Simplicidad
- Ver todas las gráficas (contexto completo)

---

**RECOMENDACIÓN PARA TU APP:**
Usa **Opción A (TabBar)** porque:
1. Cada gráfica necesita espacio vertical
2. Coincide con el estilo Material de tu app
3. Es lo que ven en los wireframes (tabs mostrados en varias pantallas)

---

## PREGUNTA 3: Datos crudos vs. Calculados - ¿Cómo extraer?

### Análisis del Excel

El archivo LiloStick.xlsx contiene:

| Tipo | Datos | Ubicación | Estrategia |
|------|-------|-----------|-----------|
| **Crudos** | Valores base de sensores/mediciones | Columnas A-? (primeras columnas) | Extraer directamente |
| **Calculados** | MAX, MIN, AVERAGE, STDEV, etc. | Resto de columnas | Replicar fórmulas en Dart |

**Formulas encontradas:**
- `MAX(A:A)` → máximo de amplitud
- `MIN(A:A)` → mínimo de amplitud
- `AVERAGE(A3:A737)` → promedio
- `STDEV(A3:A737)` → desviación estándar

---

### Estrategia Recomendada: DATOS CRUDOS + CÓDIGO DART

**NO recomiendo extraer también los datos calculados.** En su lugar:

1. **Extraer solo los datos crudos** del Excel
2. **Recrear las fórmulas** en Dart (es más limpio y mantenible)

#### Ventajas:
- Datos más ligeros (menos columnas)
- Cálculos bajo control de la app
- Fácil de actualizar sin editar Excel
- Garantiza consistencia (mismo código = mismos resultados)

---

### Implementación: Clase de Estadísticas

```dart
// lib/models/statistics.dart
class MeasurementStatistics {
  final List<double> rawData;  // Datos crudos del Excel
  
  MeasurementStatistics({required this.rawData});
  
  // Cálculos derivados (reemplazando fórmulas Excel)
  double get max => rawData.reduce((a, b) => a > b ? a : b);
  double get min => rawData.reduce((a, b) => a < b ? a : b);
  double get range => max - min;
  
  double get average => rawData.fold(0, (a, b) => a + b) / rawData.length;
  
  double get standardDeviation {
    final mean = average;
    final variance = rawData.fold(0, (sum, val) => sum + pow(val - mean, 2)) / rawData.length;
    return sqrt(variance);
  }
  
  double get percentile(double p) {
    final sorted = List<double>.from(rawData)..sort();
    final index = (p / 100 * (sorted.length - 1)).toInt();
    return sorted[index];
  }
}
```

**Uso:**
```dart
// Extraer solo columna A del Excel
List<double> rawData = [28.126, 28.146, 28.166, ...];

// Crear estadísticas
var stats = MeasurementStatistics(rawData: rawData);

// Usar en la UI
Text('Max: ${stats.max.toStringAsFixed(2)}')
Text('Promedio: ${stats.average.toStringAsFixed(2)}')
Text('Desv. Estándar: ${stats.standardDeviation.toStringAsFixed(3)}')
```

---

### Cuál dato extraer: Diagrama de decisión

```
¿Es una medición directa del sensor?
├─ SÍ → EXTRAER (dato crudo)
└─ NO
   └─ ¿Es una agregación (MAX, MIN, AVG, STDEV)?
      ├─ SÍ → CALCULAR EN DART
      └─ NO
         └─ ¿Es una derivación especial (índices, ratios)?
            ├─ SÍ → CALCULAR EN DART
            └─ NO → REVISAR FÓRMULA EXCEL
```

---

## PREGUNTA 4: ¿Cómo guardar los datos? (Assets vs. Base de Datos)

### Comparativa de opciones

| Opción | Almacenamiento | Ventajas | Desventajas | Ideal Para |
|--------|---|---|---|---|
| **Assets (Excel en app)** | Embebido en APK | Offline, simple | Archivo pesado, sin actualizaciones | Datos estáticos de prueba |
| **SQLite Local** | Base de datos local | Rápido, queries complejas | Sincronización manual | Datos del usuario, histórico |
| **Firebase** | Cloud | Sincronización automática | Requiere internet | Múltiples dispositivos |
| **CSV en Assets** | Archivo de texto | Ligero, fácil de leer | Menos flexible que SQL | Datos simples, estáticos |

---

### Recomendación para tu app: SQLITE LOCAL

**Estructura de Base de Datos:**

```sql
-- trials.db

-- Tabla: sessions (sesiones de prueba)
CREATE TABLE sessions (
  id INTEGER PRIMARY KEY,
  trial_name TEXT NOT NULL,
  date_time TIMESTAMP,
  test_type TEXT,  -- '1RM', 'Power', etc.
  user_id INTEGER,
  notes TEXT
);

-- Tabla: measurements (mediciones de sensores)
CREATE TABLE measurements (
  id INTEGER PRIMARY KEY,
  session_id INTEGER NOT NULL,
  sample_index INTEGER,           -- 0-735
  amplitude REAL,                 -- Columna 0 del Excel
  velocity REAL,                  -- Columna 1 del Excel
  power REAL,                      -- Columna 2 del Excel
  -- ... resto de columnas crudas
  FOREIGN KEY(session_id) REFERENCES sessions(id)
);

-- Tabla: spectrum_data (datos espectrales por muestra)
CREATE TABLE spectrum_data (
  id INTEGER PRIMARY KEY,
  measurement_id INTEGER NOT NULL,
  frequency_bin INTEGER,          -- 0-86 (las 87 columnas)
  magnitude REAL,
  FOREIGN KEY(measurement_id) REFERENCES measurements(id)
);

-- Tabla: calculated_stats (estadísticas pre-calculadas)
CREATE TABLE calculated_stats (
  id INTEGER PRIMARY KEY,
  session_id INTEGER NOT NULL,
  metric_name TEXT,               -- 'max_amplitude', 'avg_velocity', etc.
  value REAL,
  FOREIGN KEY(session_id) REFERENCES sessions(id)
);
```

---

### Implementación con sqflite

**pubspec.yaml:**
```yaml
dependencies:
  sqflite: ^2.3.0
  path: ^1.8.3
```

**Código:**
```dart
// lib/services/database_service.dart
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseService {
  static final DatabaseService _instance = DatabaseService._internal();
  static Database? _database;

  factory DatabaseService() {
    return _instance;
  }

  DatabaseService._internal();

  Future<Database> get database async {
    _database ??= await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'trials.db');

    return openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE sessions (
            id INTEGER PRIMARY KEY,
            trial_name TEXT NOT NULL,
            date_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
            test_type TEXT,
            notes TEXT
          )
        ''');

        await db.execute('''
          CREATE TABLE measurements (
            id INTEGER PRIMARY KEY,
            session_id INTEGER NOT NULL,
            sample_index INTEGER,
            amplitude REAL,
            velocity REAL,
            power REAL,
            FOREIGN KEY(session_id) REFERENCES sessions(id)
          )
        ''');

        await db.execute('''
          CREATE TABLE spectrum_data (
            id INTEGER PRIMARY KEY,
            measurement_id INTEGER NOT NULL,
            frequency_bin INTEGER,
            magnitude REAL,
            FOREIGN KEY(measurement_id) REFERENCES measurements(id)
          )
        ''');

        await db.execute('''
          CREATE TABLE calculated_stats (
            id INTEGER PRIMARY KEY,
            session_id INTEGER NOT NULL,
            metric_name TEXT,
            value REAL,
            FOREIGN KEY(session_id) REFERENCES sessions(id)
          )
        ''');
      },
    );
  }

  // Insertar una sesión completa
  Future<int> insertSession(String trialName, String testType) async {
    final db = await database;
    return db.insert('sessions', {
      'trial_name': trialName,
      'test_type': testType,
      'date_time': DateTime.now().toIso8601String(),
    });
  }

  // Insertar mediciones en batch (más rápido)
  Future<void> insertMeasurements(
    int sessionId,
    List<List<double>> data,
  ) async {
    final db = await database;
    
    await db.transaction((txn) async {
      for (int i = 0; i < data.length; i++) {
        final row = data[i];
        
        // Insertar medición principal
        final measurementId = await txn.insert('measurements', {
          'session_id': sessionId,
          'sample_index': i,
          'amplitude': row[0],
          'velocity': row[1],
          'power': row[2],
        });
        
        // Insertar datos espectrales (columnas 3-87)
        for (int j = 3; j < row.length; j++) {
          await txn.insert('spectrum_data', {
            'measurement_id': measurementId,
            'frequency_bin': j - 3,
            'magnitude': row[j],
          });
        }
      }
    });
  }

  // Recuperar todas las mediciones de una sesión
  Future<List<Map>> getMeasurements(int sessionId) async {
    final db = await database;
    return db.query(
      'measurements',
      where: 'session_id = ?',
      whereArgs: [sessionId],
      orderBy: 'sample_index ASC',
    );
  }

  // Recuperar espectro completo de una muestra
  Future<List<double>> getSpectrum(int measurementId) async {
    final db = await database;
    final results = await db.query(
      'spectrum_data',
      where: 'measurement_id = ?',
      whereArgs: [measurementId],
      orderBy: 'frequency_bin ASC',
    );
    
    return results.map((r) => r['magnitude'] as double).toList();
  }
}
```

---

### Flujo: Excel → SQLite → Charts

```
Opción 1: Importar una sola vez
┌─────────────────────────────────────────┐
│ Excel (LiloStick.xlsx)                  │
├─────────────────────────────────────────┤
│  ↓ ExcelLoader.loadFromAssets()         │
├─────────────────────────────────────────┤
│ List<List<double>> rawData              │
├─────────────────────────────────────────┤
│  ↓ DatabaseService.insertMeasurements() │
├─────────────────────────────────────────┤
│ SQLite (trials.db) ✓                    │
├─────────────────────────────────────────┤
│  ↓ getDatabaseSessions()                │
├─────────────────────────────────────────┤
│ Charts rendering                        │
└─────────────────────────────────────────┘

Opción 2: Usuario ingresa datos en vivo
┌─────────────────────────────────────────┐
│ Usuario realiza prueba                  │
├─────────────────────────────────────────┤
│  ↓ Sensor transmite datos               │
├─────────────────────────────────────────┤
│ App recibe bytes                        │
├─────────────────────────────────────────┤
│  ↓ Parsear + DatabaseService.insert()  │
├─────────────────────────────────────────┤
│ SQLite (trials.db) ✓                    │
├─────────────────────────────────────────┤
│  ↓ Charts rendering                     │
└─────────────────────────────────────────┘
```

---

### Ventajas SQLite para esta app:

1. **Histórico**: Guardar múltiples sesiones
2. **Comparación**: Ver progreso en el tiempo
3. **Offline**: No requiere internet
4. **Queries eficientes**: `SELECT * WHERE session_id = 5 AND amplitude > 35`
5. **Escalabilidad**: Miles de mediciones sin problema
6. **Sincronización**: Puedes sincronizar con API después

---

## RESUMEN: Decisiones Arquitectónicas

| Decisión | Recomendación | Razón |
|----------|---|---|
| **Acceso contexto** | ✅ Tengo acceso completo | Puedo ver código existente, mantener consistencia |
| **Vistas múltiples** | TabBar + 4 tabs | Material Design, fácil nav, wireframes así lo muestran |
| **Datos crudos vs calc** | Extraer crudos, calcular en Dart | Más limpio, sin duplicar fórmulas Excel |
| **Almacenamiento** | SQLite local | Offline, histórico, queries, escalable |
| **Flujo datos** | Excel → SQLite → Charts | Una importación inicial, luego datos vivos del usuario |

---

## Próximos Pasos (en orden)

1. **Definir estructura SQLite** (tablas exactas que necesitas)
2. **Implementar DatabaseService** con sqflite
3. **Crear loaders** (Excel → DB, o Sensor → DB)
4. **Implementar gráficas** (Chart widgets con datos del DB)
5. **Integrar en PowerSpectrumResultsScreen** con TabBar
6. **Pruebas** con datos reales

¿Quieres que proceda con la implementación de alguno de estos pasos?
