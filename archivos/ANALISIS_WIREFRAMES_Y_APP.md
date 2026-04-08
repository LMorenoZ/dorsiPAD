# Análisis: ¿QUÉ ES DorsiPAD? Deducción desde Wireframes + Datos

## 🎯 **PROPÓSITO DE LA APP (DEDUCIDO)**

Basándome en:
- **Wireframes** (1.png): múltiples pantallas con gráficas biomecánicas
- **Datos** (LiloStick.xlsx): Time, Pressure, Distance + derivadas (Velocity, Force, Power, Work, Torque)
- **Nombre**: DorsiPAD

### **CONCLUSIÓN: DorsiPAD es un analizador de movimiento de dorsiflexión/plantarflexión**

**¿Qué es?**
Una app que analiza ejercicios de movimiento del pie/tobillo usando un dispositivo sensor que mide:
- **Presión** en la planta del pie (psi)
- **Distancia/Posición** del movimiento (mm)
- **Tiempo** de cada repetición (s)

**¿Para qué?**
- Monitorear ROM (Range of Motion - Rango de Movimiento)
- Evaluar fuerza y potencia del tobillo
- Detectar asimetrías izquierda-derecha
- Seguimiento de rehabilitación o entrenamiento
- Análisis biomecánico de ejercicios repetidos

**¿Quién lo usa?**
- Fisioterapeutas
- Entrenadores deportivos
- Atletas
- Personas en rehabilitación

---

## 📱 **FLUJO DE NAVEGACIÓN PROPUESTO (basado en wireframes)**

```
┌─────────────────────────────────────────────────────────────┐
│ 1. SPLASH SCREEN                                            │
│  • Logo "DorsiPAD"                                          │
│  • Animación de carga                                       │
│  • Duración: 2-3 segundos                                   │
└─────────────────────────────────────────────────────────────┘
                            ↓ (automático)
┌─────────────────────────────────────────────────────────────┐
│ 2. PANTALLA DE BIENVENIDA / SETUP                           │
│                                                              │
│  • Campo de texto: "Nombre del usuario"                     │
│  • Campo de texto: "Nombre de la sesión/prueba"             │
│  • (Opcional) Selector: Pie izquierdo / Pie derecho         │
│                                                              │
│  ┌──────────────────────────────────────────────────────┐   │
│  │ [INICIAR SESIÓN / REGISTRAR DATOS]                  │   │
│  └──────────────────────────────────────────────────────┘   │
└─────────────────────────────────────────────────────────────┘
                            ↓ (usuario presiona botón)
┌─────────────────────────────────────────────────────────────┐
│ 3. PANTALLA PRINCIPAL - MENÚ DE GRÁFICAS                    │
│                                                              │
│  Bienvenida: "Hola, [Nombre]"                               │
│  Sesión: "[Nombre de sesión]"                               │
│                                                              │
│  Opciones (botones):                                        │
│  ┌─────────────────┐ ┌─────────────────┐                   │
│  │ 1. Distancia    │ │ 2. Presión      │                   │
│  │    vs Tiempo    │ │    vs Tiempo    │                   │
│  └─────────────────┘ └─────────────────┘                   │
│                                                              │
│  ┌─────────────────┐ ┌─────────────────┐                   │
│  │ 3. Presión vs   │ │ 4. Potencia     │                   │
│  │    Distancia    │ │    vs Tiempo    │                   │
│  └─────────────────┘ └─────────────────┘                   │
│                                                              │
│  ┌─────────────────┐ ┌─────────────────┐                   │
│  │ 5. Trabajo      │ │ 6. Resumen de   │                   │
│  │    Acumulado    │ │    Métricas     │                   │
│  └─────────────────┘ └─────────────────┘                   │
│                                                              │
│  [CARGAR OTRO ARCHIVO]  [HISTORIAL]                        │
└─────────────────────────────────────────────────────────────┘
                            ↓ (usuario presiona un botón)
┌─────────────────────────────────────────────────────────────┐
│ 4. PANTALLA DE GRÁFICA INDIVIDUAL                           │
│                                                              │
│  ┌─────────────────────────────────────────────────────┐   │
│  │                                                       │   │
│  │          [GRÁFICA LINEAL / SCATTER / ETC]           │   │
│  │                                                       │   │
│  │          Ej: Distancia vs Tiempo                     │   │
│  │                                                       │   │
│  │                                                       │   │
│  └─────────────────────────────────────────────────────┘   │
│                                                              │
│  Estadísticas debajo:                                       │
│  • Máximo: 120 mm                                           │
│  • Mínimo: 5 mm                                             │
│  • Promedio: 65 mm                                          │
│  • Desviación Estándar: 35 mm                               │
│                                                              │
│  [← ATRÁS]  [SIGUIENTE GRÁFICA →]                          │
└─────────────────────────────────────────────────────────────┘
```

---

## 📊 **MAPEO: WIREFRAMES → PANTALLAS → GRÁFICAS**

### **Wireframe 1: Splash & Bienvenida**
- Imagen superior derecha: Logo DorsiPAD
- Pantalla: Splash Screen
- Acción: Navega automáticamente a Pantalla de Bienvenida

### **Wireframe 2-3: Formularios**
- Campos de entrada: Nombre, Sesión
- Pantalla: Pantalla de Bienvenida / Setup
- Acción: Al presionar "Iniciar", carga datos y va a Pantalla Principal

### **Wireframe 4-9: Gráficas Individuales**
Cada wireframe con gráfica lineal corresponde a:

| Wireframe | Título | Gráfica | Datos |
|-----------|--------|---------|-------|
| 4 | Distance Timeline | Línea | Distance vs Time |
| 5 | Pressure Analysis | Línea | Pressure vs Time |
| 6 | Power Output | Línea | Power vs Time |
| 7 | Pressure-Distance Relation | Scatter | Pressure vs Distance |
| 8 | Cumulative Work | Área | Trabajo acumulado vs Time |
| 9 | Performance Metrics | Barras | KPIs (Max, Avg, Total) |

### **Wireframe 10-12: Análisis Comparativos**
- Múltiples métricas juntas
- Comparativa entre ejercicios/sesiones
- Pantalla: Análisis comparativo (Fase 2)

---

## 🎨 **ELEMENTOS VISUALES SEGÚN WIREFRAMES**

### **Elementos Observados:**
1. ✅ **Logo "DorsiPAD"** - Prominente en esquina superior derecha
2. ✅ **Gráficas de línea** - Principal tipo de visualización
3. ✅ **Gráficas de barras** - Para comparativas
4. ✅ **Gráficas de dispersión** - Para relaciones entre variables
5. ✅ **Iconos** - Símbolos representativos para cada métrica
6. ✅ **Etiquetas de texto** - ROM, Velocity, Power, Torque, etc.
7. ✅ **Botones grandes** - Fácil navegación
8. ✅ **Estadísticas resumen** - Bajo cada gráfica
9. ✅ **Paleta de colores**: Verde/Azul/Rojo (según tipo de métrica)

---

## **ESTRUCTURA DE ARCHIVOS SUGERIDA**

```
lib/
├── main.dart                          # Punto de entrada
├── screens/
│   ├── splash_screen.dart             # Pantalla 1: Splash
│   ├── welcome_screen.dart            # Pantalla 2: Bienvenida/Setup
│   ├── home_screen.dart               # Pantalla 3: Menú de gráficas
│   ├── chart_detail_screen.dart       # Pantalla 4: Gráfica individual
│   └── comparison_screen.dart         # (Futuro) Comparativa
├── widgets/
│   ├── charts/
│   │   ├── distance_time_chart.dart
│   │   ├── pressure_time_chart.dart
│   │   ├── power_time_chart.dart
│   │   ├── pressure_distance_chart.dart
│   │   ├── cumulative_work_chart.dart
│   │   └── metrics_summary_chart.dart
│   └── common_widgets.dart            # Componentes reutilizables
├── models/
│   ├── measurement_data.dart          # Modelo de datos
│   ├── session.dart                   # Sesión de ejercicio
│   └── statistics.dart                # Cálculos estadísticos
├── services/
│   ├── excel_loader.dart              # Carga desde Excel
│   ├── database_service.dart          # SQLite (opcional)
│   └── data_processor.dart            # Cálculos y transformaciones
└── theme/
    └── app_theme.dart                 # Colores, fuentes, estilos
```

---

## **PANTALLAS RESUMIDAS**

### **PANTALLA 1: Splash Screen**
- Duración: 2-3 segundos
- Contenido: Logo DorsiPAD, spinner de carga
- Transición: Automática a Pantalla 2

### **PANTALLA 2: Bienvenida / Setup**
- Campos: Nombre usuario, Nombre sesión, (Pie izq/der)
- Botón: "Iniciar Sesión"
- Acción: Carga Excel → Procesa datos → Va a Pantalla 3

### **PANTALLA 3: Home/Menú Principal**
- Saludo: "Hola, [Nombre]"
- Grilla de 6 botones: Una para cada gráfica principal
- Botones secundarios: "Cargar otro archivo", "Ver historial"
- Acción: Al presionar un botón → Pantalla 4

### **PANTALLA 4: Gráfica Detallada**
- Gráfica lineal/scatter/área en 70% de pantalla
- Estadísticas (Max, Min, Avg, StDev) en 20%
- Botones: "← Atrás", "Siguiente →" (navegar entre gráficas)
- Opcional: Pinch to zoom, gestos

---

## **FLUJO DE DATOS**

```
┌─────────────────────────────────┐
│ Excel (LiloStick.xlsx)          │
│ - Time (s)                      │
│ - Pressure (psi)                │
│ - Distance (mm)                 │
└─────────────────────────────────┘
              ↓
┌─────────────────────────────────┐
│ ExcelLoader (excel package)     │
│ Lee primeras 3 columnas (A,B,C) │
└─────────────────────────────────┘
              ↓
┌─────────────────────────────────┐
│ DataProcessor                   │
│ Calcula derivadas:              │
│ - Velocity, Force, Power, etc   │
│ - Estadísticas: Max, Min, Avg   │
│ - Acumulados: Trabajo total     │
└─────────────────────────────────┘
              ↓
┌─────────────────────────────────┐
│ MeasurementData Model           │
│ Estructura con todos los datos  │
└─────────────────────────────────┘
              ↓
┌─────────────────────────────────┐
│ Chart Widgets (fl_chart)        │
│ Renderiza gráficas              │
└─────────────────────────────────┘
```

---

## **PRÓXIMAS PREGUNTAS ANTES DE CODIFICAR**

1. ¿Quieres cargar datos del Excel cada vez que se inicia la app, o guardar en SQLite?
2. ¿Necesitas comparar múltiples sesiones/ejercicios?
3. ¿Quieres exportar resultados (PDF, CSV)?
4. ¿Tema claro u oscuro? (Material Design)
5. ¿Orientación solo portrait o también landscape?

---

¿Este análisis coincide con tu visión de DorsiPAD? ¿Hay algo que ajustar?