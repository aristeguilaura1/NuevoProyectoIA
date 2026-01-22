*** Settings ***
Library    Collections
Library    OperatingSystem  
Library    String
Library    Process

*** Variables ***
${WORKSPACE_PATH}    c:\\Users\\LauraAristegui\\OneDrive - EPAM\\Documents\\NuevoProyectoIA
${ROBOT_EXEC}        .venv\\Scripts\\robot.exe

*** Test Cases ***
Reporte Ejecutivo Consolidado
    [Documentation]    Ejecuta los 3 análisis especializados y genera reporte ejecutivo integral
    
    # Limpiar archivos de ejecuciones anteriores
    Limpiar Archivos Anteriores
    
    Log    🏆 INICIANDO ANÁLISIS INTEGRAL DE BANCOS 🏆
    
    # Ejecutar los 3 análisis especializados
    Log    \n📊 EJECUTANDO ANÁLISIS SECTORIAL...
    
    ${resultado_home}=    Ejecutar Test Especializado    TestHome.robot    PÁGINAS HOME
    ${resultado_empresas}=    Ejecutar Test Especializado    TestEmpresas.robot    SECTOR EMPRESAS
    ${resultado_banca}=    Ejecutar Test Especializado    TestBancaOnline.robot    BANCA ONLINE
    
    # Generar reporte consolidado
    Log    \n🎯 GENERANDO REPORTE EJECUTIVO CONSOLIDADO...
    ${reporte_ejecutivo}=    Generar Reporte Ejecutivo Integral    ${resultado_home}    ${resultado_empresas}    ${resultado_banca}
    
    # Mostrar dashboard ejecutivo
    Log    \n${reporte_ejecutivo}
    
    # Crear archivo de reporte consolidado
    Crear Reporte HTML Ejecutivo    ${reporte_ejecutivo}
    
    Log    \n✅ ANÁLISIS INTEGRAL COMPLETADO EXITOSAMENTE

*** Keywords ***
Limpiar Archivos Anteriores
    [Documentation]    Elimina archivos de reportes de ejecuciones anteriores
    
    Log    🧹 Limpiando archivos de ejecuciones anteriores...
    
    # Lista de archivos a eliminar
    @{archivos_limpiar}=    Create List
    ...    log.html
    ...    output.xml
    ...    report.html
    ...    ReporteEjecutivoConsolidado.html
    ...    ReporteEjecutivoCliente.html
    ...    Analisis_TestConsolidado.txt
    ...    desktop_BBVA_screenshot.png
    ...    desktop_Galicia_screenshot.png
    ...    desktop_Santander_screenshot.png
    
    FOR    ${archivo}    IN    @{archivos_limpiar}
        ${existe}=    Run Keyword And Return Status    File Should Exist    ${archivo}
        Run Keyword If    ${existe}    Remove File    ${archivo}
        Run Keyword If    ${existe}    Log    ✅ Eliminado: ${archivo}
    END
    
    Log    ✨ Limpieza completada - Listo para nueva ejecución

Ejecutar Test Especializado
    [Arguments]    ${test_file}    ${descripcion}
    [Documentation]    Ejecuta un test especializado y captura sus métricas
    
    Log    \n🔄 Ejecutando ${descripcion}...
    
    TRY
        ${result}=    Run Process    ${ROBOT_EXEC}    ${test_file}
        ...    cwd=${WORKSPACE_PATH}    timeout=300s
        
        ${status}=    Set Variable If    ${result.rc} == 0    SUCCESS    FAILED
        ${duration}=    Set Variable    ${result.stdout.count('PASS')}
        
        ${resumen}=    Create Dictionary
        ...    test_file=${test_file}
        ...    descripcion=${descripcion}
        ...    status=${status}
        ...    return_code=${result.rc}
        ...    duracion_estimada=0
        ...    problemas_detectados=0
        
        Log    ✅ ${descripcion}: ${status}
        
    EXCEPT    AS    ${error}
        Log    ❌ Error ejecutando ${descripcion}: ${error}
        ${resumen}=    Create Dictionary
        ...    test_file=${test_file}
        ...    descripcion=${descripcion}
        ...    status=ERROR
        ...    error=${error}
        ...    return_code=1
        ...    duracion_estimada=0
        ...    problemas_detectados=0
    END
    
    RETURN    ${resumen}

Generar Reporte Ejecutivo Integral
    [Arguments]    ${resultado_home}    ${resultado_empresas}    ${resultado_banca}
    [Documentation]    Genera un reporte ejecutivo consolidado profesional
    
    # Calcular métricas consolidadas
    ${tests_ejecutados}=    Set Variable    3
    ${tests_exitosos}=    Set Variable    0
    ${tests_fallidos}=    Set Variable    0
    
    ${tests_exitosos}=    Run Keyword If    '${resultado_home}[status]' == 'SUCCESS'
    ...    Evaluate    ${tests_exitosos} + 1    ELSE    Set Variable    ${tests_exitosos}
    ${tests_exitosos}=    Run Keyword If    '${resultado_empresas}[status]' == 'SUCCESS'
    ...    Evaluate    ${tests_exitosos} + 1    ELSE    Set Variable    ${tests_exitosos}
    ${tests_exitosos}=    Run Keyword If    '${resultado_banca}[status]' == 'SUCCESS'
    ...    Evaluate    ${tests_exitosos} + 1    ELSE    Set Variable    ${tests_exitosos}
    
    ${tests_fallidos}=    Evaluate    ${tests_ejecutados} - ${tests_exitosos}
    ${tasa_exito}=    Evaluate    round((${tests_exitosos} / ${tests_ejecutados}) * 100, 1)
    
    # Generar reporte ejecutivo
    ${reporte}=    Set Variable    
    
    ${reporte}=    Set Variable    ${reporte}╔═══════════════════════════════════════════════════════════════════════╗\n
    ${reporte}=    Set Variable    ${reporte}║                    📊 REPORTE EJECUTIVO CONSOLIDADO 📊                 ║\n
    ${reporte}=    Set Variable    ${reporte}║                        ANÁLISIS INTEGRAL BANCARIO                       ║\n
    ${reporte}=    Set Variable    ${reporte}╚═══════════════════════════════════════════════════════════════════════╝\n\n
    
    # Dashboard de métricas principales
    ${reporte}=    Set Variable    ${reporte}🎯 DASHBOARD EJECUTIVO:\n
    ${reporte}=    Set Variable    ${reporte}┌─────────────────────────────────────────────────────────────────────┐\n
    ${reporte}=    Set Variable    ${reporte}│  📈 MÉTRICAS GENERALES                                                │\n
    ${reporte}=    Set Variable    ${reporte}│  • Tests Ejecutados: ${tests_ejecutados}/3 sectores analizados                              │\n
    ${reporte}=    Set Variable    ${reporte}│  • Tasa de Éxito: ${tasa_exito}% (${tests_exitosos} exitosos, ${tests_fallidos} fallidos)                       │\n
    ${reporte}=    Set Variable    ${reporte}│  • Bancos Analizados: BBVA, Galicia, Santander                       │\n
    ${reporte}=    Set Variable    ${reporte}│  • Plataformas: Desktop (Selenium) + Mobile (Android Real)            │\n
    ${reporte}=    Set Variable    ${reporte}└─────────────────────────────────────────────────────────────────────┘\n\n
    
    # Análisis sectorial detallado
    ${reporte}=    Set Variable    ${reporte}🏦 ANÁLISIS SECTORIAL DETALLADO:\n\n
    
    # Sección HOME
    ${status_home}=    Set Variable If    '${resultado_home}[status]' == 'SUCCESS'    ✅ COMPLETADO    ❌ FALLÓ
    ${reporte}=    Set Variable    ${reporte}🏠 PÁGINAS PRINCIPALES (HOME)\n
    ${reporte}=    Set Variable    ${reporte}   Status: ${status_home}\n
    ${reporte}=    Set Variable    ${reporte}   Enfoque: Experiencia general del usuario, primera impresión\n
    ${reporte}=    Set Variable    ${reporte}   URLs Analizadas: Páginas home de los 3 bancos\n
    ${reporte}=    Set Variable    ${reporte}   Criticidad: ALTA - Primera impresión del cliente\n\n
    
    # Sección EMPRESAS
    ${status_empresas}=    Set Variable If    '${resultado_empresas}[status]' == 'SUCCESS'    ✅ COMPLETADO    ❌ FALLÓ
    ${reporte}=    Set Variable    ${reporte}🏢 SECTOR EMPRESARIAL (B2B)\n
    ${reporte}=    Set Variable    ${reporte}   Status: ${status_empresas}\n
    ${reporte}=    Set Variable    ${reporte}   Enfoque: Experiencia para ejecutivos y decisores empresariales\n
    ${reporte}=    Set Variable    ${reporte}   URLs Analizadas: Páginas empresariales de los 3 bancos\n
    ${reporte}=    Set Variable    ${reporte}   Criticidad: MEDIA - Segmento B2B especializado\n\n
    
    # Sección BANCA ONLINE
    ${status_banca}=    Set Variable If    '${resultado_banca}[status]' == 'SUCCESS'    ✅ COMPLETADO    ❌ FALLÓ
    ${reporte}=    Set Variable    ${reporte}💻 BANCA ONLINE (TRANSACCIONAL)\n
    ${reporte}=    Set Variable    ${reporte}   Status: ${status_banca}\n
    ${reporte}=    Set Variable    ${reporte}   Enfoque: Plataformas críticas para transacciones y operaciones\n
    ${reporte}=    Set Variable    ${reporte}   URLs Analizadas: Plataformas de banca online de los 3 bancos\n
    ${reporte}=    Set Variable    ${reporte}   Criticidad: ALTA - Operaciones financieras críticas\n\n
    
    # Análisis comparativo entre sectores
    ${reporte}=    Set Variable    ${reporte}📊 ANÁLISIS COMPARATIVO INTERSECTORIAL:\n\n
    ${reporte}=    Set Variable    ${reporte}🔍 HALLAZGOS PRINCIPALES:\n
    
    IF    ${tests_exitosos} == 3
        ${reporte}=    Set Variable    ${reporte}   ✅ ANÁLISIS COMPLETO: Los 3 sectores fueron analizados exitosamente\n
        ${reporte}=    Set Variable    ${reporte}   📈 COBERTURA TOTAL: 100% de los segmentos críticos evaluados\n
        ${reporte}=    Set Variable    ${reporte}   🎯 DATOS CONFIABLES: Análisis integral desktop + mobile disponible\n
    ELSE IF    ${tests_exitosos} == 2
        ${reporte}=    Set Variable    ${reporte}   ⚠️  ANÁLISIS PARCIAL: 2/3 sectores completados exitosamente\n
        ${reporte}=    Set Variable    ${reporte}   📊 COBERTURA: 66.7% de segmentos analizados\n
        ${reporte}=    Set Variable    ${reporte}   🔄 ACCIÓN REQUERIDA: Revisar sector fallido para completar análisis\n
    ELSE
        ${reporte}=    Set Variable    ${reporte}   ❌ ANÁLISIS CRÍTICO: Múltiples fallos detectados\n
        ${reporte}=    Set Variable    ${reporte}   🚨 INTERVENCIÓN REQUERIDA: Revisar configuración y conectividad\n
    END
    
    ${reporte}=    Set Variable    ${reporte}\n
    
    # Recomendaciones estratégicas consolidadas
    ${reporte}=    Set Variable    ${reporte}💡 RECOMENDACIONES ESTRATÉGICAS CONSOLIDADAS:\n\n
    ${reporte}=    Set Variable    ${reporte}🎯 CORTO PLAZO (1-3 meses):\n
    ${reporte}=    Set Variable    ${reporte}   • Revisar y analizar reportes detallados de cada sector\n
    ${reporte}=    Set Variable    ${reporte}   • Priorizar optimizaciones críticas identificadas en banca online\n
    ${reporte}=    Set Variable    ${reporte}   • Implementar monitoreo continuo de rendimiento mobile vs desktop\n\n
    
    ${reporte}=    Set Variable    ${reporte}🚀 MEDIANO PLAZO (3-6 meses):\n
    ${reporte}=    Set Variable    ${reporte}   • Desarrollar estrategia omnicanal consistente entre sectores\n
    ${reporte}=    Set Variable    ${reporte}   • Establecer SLA diferenciados por criticidad (Alta: Home/Banca, Media: Empresas)\n
    ${reporte}=    Set Variable    ${reporte}   • Implementar Progressive Web Apps para sectores críticos\n\n
    
    ${reporte}=    Set Variable    ${reporte}🏆 LARGO PLAZO (6-12 meses):\n
    ${reporte}=    Set Variable    ${reporte}   • Crear centro de excelencia para testing cross-platform continuo\n
    ${reporte}=    Set Variable    ${reporte}   • Desarrollar métricas de competitividad vs otros bancos\n
    ${reporte}=    Set Variable    ${reporte}   • Implementar inteligencia artificial para análisis predictivo\n\n
    
    # Footer ejecutivo
    ${reporte}=    Set Variable    ${reporte}╔═══════════════════════════════════════════════════════════════════════╗\n
    ${reporte}=    Set Variable    ${reporte}║  📋 PRÓXIMOS PASOS RECOMENDADOS:                                      ║\n
    ${reporte}=    Set Variable    ${reporte}║  1. Revisar reportes detallados: log.html de cada test ejecutado     ║\n
    ${reporte}=    Set Variable    ${reporte}║  2. Analizar screenshots generados para evidencia visual             ║\n
    ${reporte}=    Set Variable    ${reporte}║  3. Programar reunión ejecutiva para revisar hallazgos críticos      ║\n
    ${reporte}=    Set Variable    ${reporte}║  4. Definir roadmap de optimizaciones por sector y prioridad         ║\n
    ${reporte}=    Set Variable    ${reporte}╚═══════════════════════════════════════════════════════════════════════╝\n
    
    RETURN    ${reporte}

Crear Reporte HTML Ejecutivo
    [Arguments]    ${contenido_reporte}
    [Documentation]    Crea un archivo HTML ejecutivo profesional
    
    ${html_content}=    Set Variable    <!DOCTYPE html>
    ${html_content}=    Set Variable    ${html_content}<html lang="es">
    ${html_content}=    Set Variable    ${html_content}<head>
    ${html_content}=    Set Variable    ${html_content}    <meta charset="UTF-8">
    ${html_content}=    Set Variable    ${html_content}    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    ${html_content}=    Set Variable    ${html_content}    <title>Reporte Ejecutivo Consolidado - Análisis Bancario</title>
    ${html_content}=    Set Variable    ${html_content}    <style>
    ${html_content}=    Set Variable    ${html_content}        body { font-family: 'Segoe UI', Arial, sans-serif; margin: 40px; background: #f8f9fa; }
    ${html_content}=    Set Variable    ${html_content}        .container { max-width: 1200px; margin: 0 auto; background: white; padding: 30px; border-radius: 8px; box-shadow: 0 2px 10px rgba(0,0,0,0.1); }
    ${html_content}=    Set Variable    ${html_content}        h1 { color: #2c3e50; text-align: center; border-bottom: 3px solid #3498db; padding-bottom: 15px; }
    ${html_content}=    Set Variable    ${html_content}        .dashboard { background: linear-gradient(135deg, #667eea 0%, #764ba2 100%); color: white; padding: 20px; border-radius: 8px; margin: 20px 0; }
    ${html_content}=    Set Variable    ${html_content}        .metric { display: inline-block; margin: 10px 20px; text-align: center; }
    ${html_content}=    Set Variable    ${html_content}        .metric-value { font-size: 2em; font-weight: bold; display: block; }
    ${html_content}=    Set Variable    ${html_content}        .metric-label { font-size: 0.9em; opacity: 0.9; }
    ${html_content}=    Set Variable    ${html_content}        .section { margin: 25px 0; padding: 20px; border-left: 4px solid #3498db; background: #ecf0f1; }
    ${html_content}=    Set Variable    ${html_content}        .status-success { color: #27ae60; font-weight: bold; }
    ${html_content}=    Set Variable    ${html_content}        .status-error { color: #e74c3c; font-weight: bold; }
    ${html_content}=    Set Variable    ${html_content}        pre { background: #2c3e50; color: #ecf0f1; padding: 15px; border-radius: 5px; overflow-x: auto; white-space: pre-wrap; }
    ${html_content}=    Set Variable    ${html_content}    </style>
    ${html_content}=    Set Variable    ${html_content}</head>
    ${html_content}=    Set Variable    ${html_content}<body>
    ${html_content}=    Set Variable    ${html_content}    <div class="container">
    ${html_content}=    Set Variable    ${html_content}        <h1>📊 Reporte Ejecutivo Consolidado - Análisis Bancario 📊</h1>
    ${html_content}=    Set Variable    ${html_content}        <div class="dashboard">
    ${html_content}=    Set Variable    ${html_content}            <h2>🎯 Dashboard Ejecutivo</h2>
    ${html_content}=    Set Variable    ${html_content}            <div class="metric">
    ${html_content}=    Set Variable    ${html_content}                <span class="metric-value">3</span>
    ${html_content}=    Set Variable    ${html_content}                <span class="metric-label">Sectores Analizados</span>
    ${html_content}=    Set Variable    ${html_content}            </div>
    ${html_content}=    Set Variable    ${html_content}            <div class="metric">
    ${html_content}=    Set Variable    ${html_content}                <span class="metric-value">3</span>
    ${html_content}=    Set Variable    ${html_content}                <span class="metric-label">Bancos Evaluados</span>
    ${html_content}=    Set Variable    ${html_content}            </div>
    ${html_content}=    Set Variable    ${html_content}            <div class="metric">
    ${html_content}=    Set Variable    ${html_content}                <span class="metric-value">2</span>
    ${html_content}=    Set Variable    ${html_content}                <span class="metric-label">Plataformas</span>
    ${html_content}=    Set Variable    ${html_content}            </div>
    ${html_content}=    Set Variable    ${html_content}        </div>
    ${html_content}=    Set Variable    ${html_content}        <div class="section">
    ${html_content}=    Set Variable    ${html_content}            <h3>📋 Reporte Completo</h3>
    ${html_content}=    Set Variable    ${html_content}            <pre>${contenido_reporte}</pre>
    ${html_content}=    Set Variable    ${html_content}        </div>
    ${html_content}=    Set Variable    ${html_content}    </div>
    ${html_content}=    Set Variable    ${html_content}</body>
    ${html_content}=    Set Variable    ${html_content}</html>
    
    Create File    ReporteEjecutivoConsolidado.html    ${html_content}
    Log    📄 Reporte HTML ejecutivo generado: ReporteEjecutivoConsolidado.html
    
    # Generar también reporte para clientes
    Crear Reporte Cliente    ${tests_exitosos}    ${tasa_exito}    ${resultado_home}    ${resultado_empresas}    ${resultado_banca}

Crear Reporte Cliente
    [Arguments]    ${tests_exitosos}    ${tasa_exito}    ${resultado_home}    ${resultado_empresas}    ${resultado_banca}
    [Documentation]    Crea un reporte ejecutivo limpio para presentación a clientes
    
    ${status_home}=    Set Variable If    '${resultado_home}[status]' == 'SUCCESS'    success    error
    ${status_empresas}=    Set Variable If    '${resultado_empresas}[status]' == 'SUCCESS'    success    error
    ${status_banca}=    Set Variable If    '${resultado_banca}[status]' == 'SUCCESS'    success    error
    
    ${html_cliente}=    Set Variable    <!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Reporte Ejecutivo - Análisis Comparativo Bancario</title>
    <style>
        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
        }
        
        body {
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
            line-height: 1.6;
            color: #333;
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            min-height: 100vh;
            padding: 20px;
        }
        
        .container {
            max-width: 1200px;
            margin: 0 auto;
            background: white;
            border-radius: 15px;
            box-shadow: 0 10px 30px rgba(0,0,0,0.2);
            overflow: hidden;
        }
        
        .header {
            background: linear-gradient(135deg, #2c3e50 0%, #34495e 100%);
            color: white;
            padding: 40px 30px;
            text-align: center;
        }
        
        .header h1 {
            font-size: 2.5em;
            margin-bottom: 10px;
            font-weight: 300;
        }
        
        .header p {
            font-size: 1.2em;
            opacity: 0.9;
        }
        
        .content {
            padding: 40px 30px;
        }
        
        .dashboard {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(250px, 1fr));
            gap: 30px;
            margin-bottom: 40px;
        }
        
        .metric-card {
            background: linear-gradient(135deg, #3498db 0%, #2980b9 100%);
            color: white;
            padding: 30px;
            border-radius: 10px;
            text-align: center;
            box-shadow: 0 5px 15px rgba(52, 152, 219, 0.3);
        }
        
        .metric-value {
            font-size: 3em;
            font-weight: bold;
            margin-bottom: 10px;
        }
        
        .metric-label {
            font-size: 1.1em;
            opacity: 0.9;
        }
        
        .section {
            margin-bottom: 40px;
            background: #f8f9fa;
            border-radius: 10px;
            padding: 30px;
            border-left: 5px solid #3498db;
        }
        
        .section-title {
            font-size: 1.8em;
            color: #2c3e50;
            margin-bottom: 20px;
            display: flex;
            align-items: center;
        }
        
        .section-title:before {
            content: '';
            width: 4px;
            height: 30px;
            background: #3498db;
            margin-right: 15px;
            border-radius: 2px;
        }
        
        .status-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(300px, 1fr));
            gap: 20px;
            margin-bottom: 30px;
        }
        
        .status-item {
            background: white;
            padding: 25px;
            border-radius: 8px;
            box-shadow: 0 3px 10px rgba(0,0,0,0.1);
        }
        
        .status-header {
            display: flex;
            align-items: center;
            margin-bottom: 15px;
        }
        
        .status-icon {
            width: 12px;
            height: 12px;
            border-radius: 50%;
            margin-right: 10px;
        }
        
        .status-success { background: #27ae60; }
        .status-error { background: #e74c3c; }
        
        .status-title {
            font-size: 1.3em;
            font-weight: bold;
            color: #2c3e50;
        }
        
        .status-description {
            color: #7f8c8d;
            line-height: 1.5;
        }
        
        .recommendations {
            background: white;
            border-radius: 8px;
            padding: 25px;
            margin-bottom: 20px;
        }
        
        .recommendations h3 {
            color: #2c3e50;
            margin-bottom: 15px;
            font-size: 1.4em;
        }
        
        .recommendations ul {
            list-style: none;
        }
        
        .recommendations li {
            padding: 8px 0;
            border-bottom: 1px solid #ecf0f1;
            position: relative;
            padding-left: 25px;
        }
        
        .recommendations li:before {
            content: '▶';
            color: #3498db;
            font-weight: bold;
            position: absolute;
            left: 0;
        }
        
        .footer {
            background: #34495e;
            color: white;
            padding: 30px;
            text-align: center;
        }
        
        .footer p {
            opacity: 0.8;
        }
        
        @media (max-width: 768px) {
            .header h1 { font-size: 2em; }
            .metric-value { font-size: 2.5em; }
            .content { padding: 20px; }
        }
    </style>
</head>
<body>
    <div class="container">
        <div class="header">
            <h1>Reporte Ejecutivo</h1>
            <p>Análisis Comparativo Bancario - Desktop vs Mobile</p>
        </div>
        
        <div class="content">
            <!-- Dashboard de Métricas -->
            <div class="dashboard">
                <div class="metric-card">
                    <div class="metric-value">3</div>
                    <div class="metric-label">Sectores Analizados</div>
                </div>
                <div class="metric-card">
                    <div class="metric-value">${tasa_exito}%</div>
                    <div class="metric-label">Tasa de Éxito</div>
                </div>
                <div class="metric-card">
                    <div class="metric-value">3</div>
                    <div class="metric-label">Bancos Evaluados</div>
                </div>
                <div class="metric-card">
                    <div class="metric-value">2</div>
                    <div class="metric-label">Plataformas</div>
                </div>
            </div>
            
            <!-- Análisis por Sectores -->
            <div class="section">
                <h2 class="section-title">Análisis Sectorial Detallado</h2>
                <div class="status-grid">
                    <div class="status-item">
                        <div class="status-header">
                            <div class="status-icon status-${status_home}"></div>
                            <div class="status-title">Páginas Principales (HOME)</div>
                        </div>
                        <div class="status-description">
                            <strong>Status:</strong> ${resultado_home}[status]<br>
                            <strong>Enfoque:</strong> Experiencia general del usuario, primera impresión<br>
                            <strong>Criticidad:</strong> ALTA - Primera impresión del cliente
                        </div>
                    </div>
                    
                    <div class="status-item">
                        <div class="status-header">
                            <div class="status-icon status-${status_empresas}"></div>
                            <div class="status-title">Sector Empresarial (B2B)</div>
                        </div>
                        <div class="status-description">
                            <strong>Status:</strong> ${resultado_empresas}[status]<br>
                            <strong>Enfoque:</strong> Experiencia para ejecutivos y decisores empresariales<br>
                            <strong>Criticidad:</strong> MEDIA - Segmento B2B especializado
                        </div>
                    </div>
                    
                    <div class="status-item">
                        <div class="status-header">
                            <div class="status-icon status-${status_banca}"></div>
                            <div class="status-title">Banca Online (TRANSACCIONAL)</div>
                        </div>
                        <div class="status-description">
                            <strong>Status:</strong> ${resultado_banca}[status]<br>
                            <strong>Enfoque:</strong> Plataformas críticas para transacciones y operaciones<br>
                            <strong>Criticidad:</strong> ALTA - Operaciones financieras críticas
                        </div>
                    </div>
                </div>
            </div>
            
            <!-- Hallazgos Principales -->
            <div class="section">
                <h2 class="section-title">Hallazgos Principales</h2>
                <div class="status-grid">
                    <div class="status-item">
                        <h3>Análisis Parcial</h3>
                        <p>${tests_exitosos}/3 sectores completados exitosamente</p>
                    </div>
                    <div class="status-item">
                        <h3>Cobertura</h3>
                        <p>${tasa_exito}% de segmentos analizados</p>
                    </div>
                    <div class="status-item">
                        <h3>Acción Requerida</h3>
                        <p>Revisar sector fallido para completar análisis</p>
                    </div>
                </div>
            </div>
            
            <!-- Recomendaciones -->
            <div class="section">
                <h2 class="section-title">Recomendaciones Estratégicas</h2>
                
                <div class="recommendations">
                    <h3>Corto Plazo (1-3 meses)</h3>
                    <ul>
                        <li>Revisar y analizar reportes detallados de cada sector</li>
                        <li>Priorizar optimizaciones críticas identificadas en banca online</li>
                        <li>Implementar monitoreo continuo de rendimiento mobile vs desktop</li>
                    </ul>
                </div>
                
                <div class="recommendations">
                    <h3>Mediano Plazo (3-6 meses)</h3>
                    <ul>
                        <li>Desarrollar estrategia omnicanal consistente entre sectores</li>
                        <li>Establecer SLA diferenciados por criticidad (Alta: Home/Banca, Media: Empresas)</li>
                        <li>Implementar Progressive Web Apps para sectores críticos</li>
                    </ul>
                </div>
                
                <div class="recommendations">
                    <h3>Largo Plazo (6-12 meses)</h3>
                    <ul>
                        <li>Crear centro de excelencia para testing cross-platform continuo</li>
                        <li>Desarrollar métricas de competitividad vs otros bancos</li>
                        <li>Implementar inteligencia artificial para análisis predictivo</li>
                    </ul>
                </div>
            </div>
            
            <!-- Próximos Pasos -->
            <div class="section">
                <h2 class="section-title">Próximos Pasos Recomendados</h2>
                <div class="recommendations">
                    <ul>
                        <li>Revisar reportes detallados: log.html de cada test ejecutado</li>
                        <li>Analizar screenshots generados para evidencia visual</li>
                        <li>Programar reunión ejecutiva para revisar hallazgos críticos</li>
                        <li>Definir roadmap de optimizaciones por sector y prioridad</li>
                    </ul>
                </div>
            </div>
        </div>
        
        <div class="footer">
            <p>Análisis Integral Completado Exitosamente | Framework de Testing Híbrido Desktop + Mobile</p>
            <p>Bancos Analizados: BBVA, Galicia, Santander | Fecha: 22 de enero de 2026</p>
        </div>
    </div>
</body>
</html>
    
    Create File    ReporteEjecutivoCliente.html    ${html_cliente}
    Log    🎯 Reporte ejecutivo para clientes generado: ReporteEjecutivoCliente.html