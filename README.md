# 🏦 Framework de Análisis Comparativo Bancario

## 📋 Descripción

Este proyecto es un **framework de testing híbrido** que realiza análisis comparativos automáticos de sitios web bancarios utilizando tanto **Desktop (Selenium)** como **Mobile (Appium con dispositivo Android real)**. El sistema evalúa la experiencia del usuario a través de diferentes sectores bancarios y genera reportes ejecutivos profesionales.

## 🎯 Objetivo

Comparar la experiencia digital entre **desktop** y **mobile** de los principales bancos argentinos (BBVA, Galicia, Santander) en tres sectores críticos:
- 🏠 **Páginas Home** - Primera impresión del cliente
- 🏢 **Sector Empresarial** - Experiencia B2B  
- 💻 **Banca Online** - Transacciones críticas

## ⚙️ Arquitectura del Sistema

### 🔧 Tecnologías Utilizadas
- **Robot Framework 7.4.1** - Framework principal de testing
- **SeleniumLibrary** - Automatización web desktop
- **AppiumLibrary 3.2.1** - Automatización móvil Android
- **Python 3.x** - Lenguaje base
- **Chrome Browser** - Navegador para desktop y mobile

### 📱 Configuración de Dispositivos
- **Desktop**: Chrome maximizado (1920x1080)
- **Mobile**: Dispositivo Android real (ZY22FMB5FM) con Chrome
- **Appium Server**: localhost:4723 (v3.x compatible)

## 📁 Estructura del Proyecto

```
NuevoProyectoIA/
├── TestConsolidado.robot         # Test principal - Ejecuta todos los análisis
├── TestHome.robot                # Análisis de páginas home
├── TestEmpresas.robot            # Análisis sector empresarial  
├── TestBancaOnline.robot         # Análisis banca transaccional
├── Urls.csv                      # URLs a analizar por banco y tipo
├── .venv/                        # Entorno virtual Python
├── ReporteEjecutivoCliente.html  # Reporte limpio para presentaciones
├── ReporteEjecutivoConsolidado.html # Reporte técnico detallado
├── log.html                      # Log detallado de ejecución
├── report.html                   # Reporte Robot Framework
└── README.md                     # Esta documentación
```

## 🚀 Instalación y Configuración

### Prerrequisitos
1. **Python 3.7+** instalado
2. **Node.js** para Appium
3. **Android Studio** y **ADB** configurado
4. **Dispositivo Android** conectado con depuración USB activada

### Instalación
```bash
# 1. Clonar o descargar el proyecto
cd NuevoProyectoIA

# 2. Activar entorno virtual
.\.venv\Scripts\activate

# 3. Instalar dependencias (si es necesario)
pip install robotframework
pip install robotframework-seleniumlibrary  
pip install robotframework-appiumlibrary

# 4. Verificar Appium
appium --version

# 5. Verificar dispositivo Android
adb devices
```

### Configuración de URLs
Editar `Urls.csv` con las URLs a analizar:
```csv
url,tipo,criticidad
https://www.bbva.com.ar,home,alta
https://empresas.bbva.com.ar,empresas,media
https://onlinebanking.bbva.com.ar,banca,alta
# ... más URLs
```

## 🔄 Ejecución

### Análisis Completo (Recomendado)
```bash
.\.venv\Scripts\robot.exe TestConsolidado.robot
```
Ejecuta todos los tests en secuencia y genera reportes consolidados.

### Tests Individuales
```bash
# Solo páginas home
.\.venv\Scripts\robot.exe TestHome.robot

# Solo sector empresarial  
.\.venv\Scripts\robot.exe TestEmpresas.robot

# Solo banca online
.\.venv\Scripts\robot.exe TestBancaOnline.robot
```

## 📊 Reportes Generados

### 1. 🎯 Reporte Ejecutivo para Clientes
**Archivo**: `ReporteEjecutivoCliente.html`
- Diseño limpio y profesional
- Dashboard con métricas clave
- Análisis sectorial visual
- Recomendaciones estratégicas por plazos
- Listo para presentaciones ejecutivas

### 2. 📋 Reporte Técnico Consolidado  
**Archivo**: `ReporteEjecutivoConsolidado.html`
- Detalles técnicos completos
- Logs de ejecución
- Métricas detalladas por test

### 3. 📈 Reportes Robot Framework
- `log.html` - Log detallado de ejecución
- `report.html` - Reporte estándar Robot Framework
- `output.xml` - Datos estructurados XML

## 🔍 Funcionalidades Clave

### 🎨 Análisis Inteligente
- **Comparación banco vs banco**: BBVA vs Galicia vs Santander
- **Detección de brechas**: Mobile vs Desktop automática
- **Clasificación de problemas**: Críticos, moderados, bajos
- **Reportes en lenguaje natural**: Explicaciones ejecutivas

### 🧹 Gestión Automática de Archivos
- Limpieza automática de reportes anteriores
- Generación de screenshots como evidencia
- Organización automática de resultados

### 📱 Testing Híbrido Real
- Desktop con resolución empresarial estándar
- Mobile con dispositivo Android físico real
- Comparaciones auténticas entre plataformas

## 📊 Métricas y KPIs

### Dashboard Ejecutivo
- **Tasa de Éxito Global**: % de tests exitosos
- **Sectores Analizados**: Cantidad completada
- **Cobertura**: % de segmentos evaluados  
- **Bancos Evaluados**: BBVA, Galicia, Santander

### Clasificación por Criticidad
- 🔴 **ALTA**: Home y Banca Online (primera impresión + transacciones)
- 🟡 **MEDIA**: Empresas (segmento B2B especializado)

## 🛠️ Solución de Problemas

### Problemas Comunes

**❌ Error de conexión Appium**
```bash
# Verificar dispositivo conectado
adb devices

# Reiniciar Appium server
appium --address 127.0.0.1 --port 4723
```

**❌ Error de timeout en Banca Online**
- Timeout configurado en 5 minutos
- Sitios de banca online pueden ser lentos
- Verificar conectividad de red

**❌ Screenshots no se generan**
- Verificar permisos de escritura
- Comprobar que los directorios existen

### Logs de Debug
Revisar `log.html` para detalles completos de ejecución y errores específicos.

## 📈 Roadmap y Recomendaciones

### Corto Plazo (1-3 meses)
- ✅ Revisar reportes detallados generados
- ✅ Optimizar configuraciones de timeout  
- ✅ Implementar monitoreo continuo

### Mediano Plazo (3-6 meses)
- 🔄 Desarrollar estrategia omnicanal
- 🔄 Establecer SLAs diferenciados
- 🔄 Implementar Progressive Web Apps

### Largo Plazo (6-12 meses)
- 🚀 Centro de excelencia para testing
- 🚀 Métricas de competitividad vs otros bancos
- 🚀 Inteligencia artificial para análisis predictivo

## 👥 Contribución

Para contribuir al proyecto:
1. Hacer fork del repositorio
2. Crear rama para nueva funcionalidad
3. Implementar mejoras con tests
4. Enviar Pull Request

## 📝 Licencia

Este proyecto está bajo licencia MIT. Ver archivo `LICENSE` para más detalles.

## 🆘 Soporte

Para soporte técnico o consultas:
- Revisar `log.html` para detalles de errores
- Verificar configuración de dispositivos Android
- Comprobar conectividad de Appium server

---

**🏆 Análisis Integral Completado Exitosamente**  
*Framework de Testing Híbrido Desktop + Mobile | Bancos: BBVA, Galicia, Santander*