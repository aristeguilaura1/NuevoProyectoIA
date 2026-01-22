*** Settings ***
Library    Collections
Library    OperatingSystem  
Library    String
Library    AppiumLibrary
Library    SeleniumLibrary

*** Variables ***
${Remote_URL}         http://localhost:4723
${DEVICE_NAME}        ZY22FMB5FM
${APP_PACKAGE}        com.android.chrome
${APP_ACTIVITY}       org.chromium.chrome.browser.ChromeTabbedActivity

*** Test Cases ***
Comparar Bancos - Prueba Simple
    [Documentation]    Prueba completa de comparación entre los 3 bancos principales
    
    ${urls_data}=    Leer CSV Simple    Urls.csv
    
    # Mostrar análisis por banco
    ${bancos}=    Obtener Bancos Unicos    ${urls_data}
    Log    Bancos encontrados: ${bancos}
    
    FOR    ${banco}    IN    @{bancos}
        ${urls_banco}=    Filtrar URLs Por Banco    ${urls_data}    ${banco}
        ${cantidad}=    Get Length    ${urls_banco}
        Log    ${banco}: ${cantidad} URLs
        
        FOR    ${url_data}    IN    @{urls_banco}
            Log    - ${url_data}[tipo]: ${url_data}[url]
        END
    END
    
    # Obtener URLs home de cada banco del CSV
    ${url_bbva}=    Obtener URL Por Banco Y Tipo    ${urls_data}    BBVA    home
    ${url_galicia}=    Obtener URL Por Banco Y Tipo    ${urls_data}    GALICIA    home  
    ${url_santander}=    Obtener URL Por Banco Y Tipo    ${urls_data}    SANTANDER    home
    
    # Comparaciones múltiples
    Log    \n🏦 INICIANDO COMPARACIONES DE BANCOS 🏦
    
    Comparar URLs Simple    ${url_bbva}    BBVA    ${url_galicia}    GALICIA
    Comparar URLs Simple    ${url_bbva}    BBVA    ${url_santander}    SANTANDER  
    Comparar URLs Simple    ${url_galicia}    GALICIA    ${url_santander}    SANTANDER

*** Keywords ***
Leer CSV Simple
    [Arguments]    ${csv_file}
    ${content}=    Get File    ${csv_file}
    ${lines}=    Split To Lines    ${content}
    ${header}=    Get From List    ${lines}    0
    Remove From List    ${lines}    0
    
    ${urls_data}=    Create List
    FOR    ${line}    IN    @{lines}
        Continue For Loop If    '${line}' == ''
        ${fields}=    Split String    ${line}    ,
        ${url}=    Get From List    ${fields}    0
        ${tipo}=    Get From List    ${fields}    1
        ${criticidad}=    Get From List    ${fields}    2
        
        ${banco}=    Obtener Banco    ${url}
        
        ${row_data}=    Create Dictionary
        ...    url=${url}
        ...    tipo=${tipo}
        ...    criticidad=${criticidad}
        ...    banco=${banco}
        
        Append To List    ${urls_data}    ${row_data}
    END
    
    RETURN    ${urls_data}

Obtener Banco
    [Arguments]    ${url}
    ${url_lower}=    Convert To Lower Case    ${url}
    
    IF    'bbva' in '${url_lower}'
        RETURN    BBVA
    ELSE IF    'galicia' in '${url_lower}'
        RETURN    GALICIA  
    ELSE IF    'santander' in '${url_lower}'
        RETURN    SANTANDER
    ELSE
        RETURN    UNKNOWN
    END

Obtener Bancos Unicos
    [Arguments]    ${urls_data}
    ${bancos}=    Create List
    FOR    ${row}    IN    @{urls_data}
        ${banco}=    Get From Dictionary    ${row}    banco
        ${existe}=    Run Keyword And Return Status    List Should Contain Value    ${bancos}    ${banco}
        Run Keyword Unless    ${existe}    Append To List    ${bancos}    ${banco}
    END
    RETURN    ${bancos}

Filtrar URLs Por Banco
    [Arguments]    ${urls_data}    ${banco_target}
    ${filtradas}=    Create List
    FOR    ${row}    IN    @{urls_data}
        ${banco}=    Get From Dictionary    ${row}    banco
        IF    '${banco}' == '${banco_target}'
            Append To List    ${filtradas}    ${row}
        END
    END
    RETURN    ${filtradas}

Obtener URL Por Banco Y Tipo
    [Arguments]    ${urls_data}    ${banco_buscado}    ${tipo_buscado}
    [Documentation]    Obtiene la URL específica de un banco y tipo desde los datos del CSV
    
    FOR    ${url_data}    IN    @{urls_data}
        ${banco_actual}=    Obtener Banco    ${url_data}[url]
        ${tipo_actual}=    Get From Dictionary    ${url_data}    tipo
        
        ${coincide_banco}=    Run Keyword And Return Status    Should Be Equal As Strings    ${banco_actual}    ${banco_buscado}
        ${coincide_tipo}=    Run Keyword And Return Status    Should Be Equal As Strings    ${tipo_actual}    ${tipo_buscado}
        
        IF    ${coincide_banco} and ${coincide_tipo}
            RETURN    ${url_data}[url]
        END
    END
    
    Fail    No se encontró URL para banco ${banco_buscado} tipo ${tipo_buscado}

Comparar URLs Simple
    [Arguments]    ${url1}    ${banco1}    ${url2}    ${banco2}
    [Documentation]    Compara dos URLs en desktop (Selenium) y mobile (Appium) 
    
    Log    \n=== COMPARANDO ${banco1} vs ${banco2} ===
    Log    URL ${banco1}: ${url1}
    Log    URL ${banco2}: ${url2}
    
    # PRUEBA DESKTOP CON SELENIUM
    Log    \n1. PRUEBA DESKTOP (SELENIUM):
    ${desktop1}=    Probar URL Desktop Selenium    ${url1}    ${banco1}
    ${desktop2}=    Probar URL Desktop Selenium    ${url2}    ${banco2}
    
    # PRUEBA MOBILE CON APPIUM
    Log    \n2. PRUEBA MOBILE (APPIUM):
    ${mobile1}=    Probar URL Mobile    ${url1}    ${banco1}
    ${mobile2}=    Probar URL Mobile    ${url2}    ${banco2}
    
    # COMPARAR TÍTULOS Y TIEMPOS
    Log    \n3. COMPARACIÓN DE RESULTADOS:
    ${comp_titulo}=    Comparar Titulos Completo    ${desktop1}    ${desktop2}    ${mobile1}    ${mobile2}
    
    # ANÁLISIS INTELIGENTE DE BRECHAS
    Log    \n4. ANÁLISIS DE BRECHAS MOBILE vs DESKTOP:
    ${analisis_brechas}=    Analizar Brechas Inteligente    ${desktop1}    ${desktop2}    ${mobile1}    ${mobile2}
    
    # RESUMEN DETALLADO CON CLASIFICACIÓN
    Log    \n5. RESUMEN COMPARATIVO CON CLASIFICACIÓN:
    Log    📊 DESKTOP ${banco1}: ${desktop1}[load_time]s - "${desktop1}[title]"
    Log    📊 DESKTOP ${banco2}: ${desktop2}[load_time]s - "${desktop2}[title]"  
    Log    📱 MOBILE ${banco1}: ${mobile1}[load_time]s - "${mobile1}[title]"
    Log    📱 MOBILE ${banco2}: ${mobile2}[load_time]s - "${mobile2}[title]"
    Log    🔍 Comparación: ${comp_titulo}
    Log    \n🚨 ANÁLISIS DE BRECHAS:\n${analisis_brechas}

# FUNCIÓN DESKTOP COMENTADA TEMPORALMENTE (REQUIERE BROWSER LIBRARY)
# Probar URL Desktop
#     [Arguments]    ${url}    ${banco}
#     ${start_time}=    Get Time    epoch
#     
#     TRY
#         New Browser    chromium    headless=True
#         New Context    viewport={'width': 1920, 'height': 1080}
#         New Page    ${url}
#         
#         # Esperar a que cargue
#         Wait For Load State    networkidle    timeout=30s
#         
#         ${title}=    Get Title
#         ${end_time}=    Get Time    epoch
#         ${load_time}=    Evaluate    ${end_time} - ${start_time}
#         
#         ${result}=    Create Dictionary
#         ...    banco=${banco}
#         ...    url=${url}
#         ...    title=${title}
#         ...    load_time=${load_time}
#         ...    status=SUCCESS
#         
#         Log    [OK] ${banco} Desktop: ${load_time}s - "${title}"
#         
#     EXCEPT    AS    ${error}
#         ${end_time}=    Get Time    epoch
#         ${load_time}=    Evaluate    ${end_time} - ${start_time}
#         
#         ${result}=    Create Dictionary
#         ...    banco=${banco}
#         ...    url=${url}
#         ...    title=ERROR
#         ...    load_time=${load_time}
#         ...    status=ERROR
#         ...    error=${error}
#         
#         Log    [ERROR] ${banco} Desktop ERROR: ${error}
#         
#     FINALLY
#         Close Browser
#     END
#     
#     RETURN    ${result}

Probar URL Mobile  
    [Arguments]    ${url}    ${banco}
    [Documentation]    Prueba URL en dispositivo Android real con Appium
    ${start_time}=    Get Time    epoch
    
    TRY
        # Conectar al dispositivo Android real
        AppiumLibrary.Open Application    
        ...    remote_url=${Remote_URL}
        ...    platformName=Android
        ...    deviceName=${DEVICE_NAME}
        ...    appPackage=${APP_PACKAGE}
        ...    appActivity=${APP_ACTIVITY}
        ...    automationName=UiAutomator2
        ...    newCommandTimeout=60
        
        Sleep    5s
        
        # Navegar a la URL
        AppiumLibrary.Go To Url    ${url}
        
        # Esperar a que cargue
        Sleep    10s
        
        # Obtener información básica (sin título por ahora)
        ${title}=    Set Variable    Página móvil cargada
        ${end_time}=    Get Time    epoch
        ${load_time}=    Evaluate    ${end_time} - ${start_time}
        
        ${result}=    Create Dictionary
        ...    banco=${banco}
        ...    url=${url}
        ...    title=${title}
        ...    load_time=${load_time}
        ...    status=SUCCESS
        
        Log    [MOBILE-REAL] ${banco} Mobile: ${load_time}s - "${title}"
        
    EXCEPT    AS    ${error}
        ${end_time}=    Get Time    epoch
        ${load_time}=    Evaluate    ${end_time} - ${start_time}
        
        ${result}=    Create Dictionary
        ...    banco=${banco}
        ...    url=${url}
        ...    title=ERROR
        ...    load_time=${load_time}
        ...    status=ERROR
        ...    error=${error}
        
        Log    [ERROR] ${banco} Mobile ERROR: ${error}
        
    FINALLY
        # Cerrar la aplicación/sesión
        AppiumLibrary.Close Application
    END
    
    RETURN    ${result}

Probar URL Desktop Selenium
    [Arguments]    ${url}    ${banco}
    [Documentation]    Prueba URL en navegador desktop usando Selenium
    ${start_time}=    Get Time    epoch
    
    TRY
        # Configurar opciones de Chrome para desktop
        ${chrome_options}=    Evaluate    sys.modules['selenium.webdriver'].ChromeOptions()    sys, selenium.webdriver
        Call Method    ${chrome_options}    add_argument    --no-sandbox
        Call Method    ${chrome_options}    add_argument    --disable-dev-shm-usage
        Call Method    ${chrome_options}    add_argument    --start-maximized
        
        SeleniumLibrary.Open Browser    ${url}    chrome    options=${chrome_options}
        SeleniumLibrary.Set Window Size    1920    1080
        
        # Esperar a que cargue
        Sleep    5s
        
        # Obtener título de la página
        ${title}=    SeleniumLibrary.Get Title
        
        # Tomar screenshot para evidencia
        SeleniumLibrary.Capture Page Screenshot    desktop_${banco}_screenshot.png
        
        ${end_time}=    Get Time    epoch
        ${load_time}=    Evaluate    ${end_time} - ${start_time}
        
        ${result}=    Create Dictionary
        ...    banco=${banco}
        ...    url=${url}
        ...    title=${title}
        ...    load_time=${load_time}
        ...    status=SUCCESS
        ...    platform=DESKTOP
        
        Log    [DESKTOP-SELENIUM] ${banco}: ${load_time}s - "${title}"
        
    EXCEPT    AS    ${error}
        ${end_time}=    Get Time    epoch
        ${load_time}=    Evaluate    ${end_time} - ${start_time}
        
        ${result}=    Create Dictionary
        ...    banco=${banco}
        ...    url=${url}
        ...    title=ERROR
        ...    load_time=${load_time}
        ...    status=ERROR
        ...    platform=DESKTOP
        ...    error=${error}
        
        Log    [ERROR] ${banco} Desktop ERROR: ${error}
        
    FINALLY
        SeleniumLibrary.Close Browser
    END
    
    RETURN    ${result}

Comparar Titulos Completo
    [Arguments]    ${desktop1}    ${desktop2}    ${mobile1}    ${mobile2}
    [Documentation]    Comparación completa de títulos entre desktop y mobile
    
    Log    \n📊 COMPARACIÓN DETALLADA DE TÍTULOS:
    Log    Desktop ${desktop1}[banco]: "${desktop1}[title]"
    Log    Mobile ${desktop1}[banco]: "${mobile1}[title]"
    Log    ---
    Log    Desktop ${desktop2}[banco]: "${desktop2}[title]"
    Log    Mobile ${desktop2}[banco]: "${mobile2}[title]"
    
    # Verificar si los títulos son iguales entre desktop y mobile para cada banco
    ${mismo_titulo_banco1}=    Run Keyword And Return Status    Should Be Equal    ${desktop1}[title]    ${mobile1}[title]
    ${mismo_titulo_banco2}=    Run Keyword And Return Status    Should Be Equal    ${desktop2}[title]    ${mobile2}[title]
    
    ${resultado}=    Set Variable    Desktop vs Mobile: 
    ${resultado}=    Run Keyword If    ${mismo_titulo_banco1}
    ...    Set Variable    ${resultado}${desktop1}[banco] ✅ IGUAL | 
    ...    ELSE    Set Variable    ${resultado}${desktop1}[banco] ⚠️ DIFERENTE | 
    
    ${resultado}=    Run Keyword If    ${mismo_titulo_banco2}  
    ...    Set Variable    ${resultado}${desktop2}[banco] ✅ IGUAL
    ...    ELSE    Set Variable    ${resultado}${desktop2}[banco] ⚠️ DIFERENTE
    
    RETURN    ${resultado}

Analizar Brechas Inteligente
    [Arguments]    ${desktop1}    ${desktop2}    ${mobile1}    ${mobile2}
    [Documentation]    Análisis inteligente de brechas mobile vs desktop con clasificación de problemas
    
    ${reporte}=    Set Variable    
    ${problemas_criticos}=    Create List
    ${problemas_moderados}=    Create List  
    ${problemas_bajos}=    Create List
    
    # ANÁLISIS DE RENDIMIENTO - BANCO 1
    ${diferencia_tiempo_1}=    Evaluate    abs(${mobile1}[load_time] - ${desktop1}[load_time])
    ${porcentaje_dif_1}=    Evaluate    round((${diferencia_tiempo_1} / ${desktop1}[load_time]) * 100, 1)
    
    IF    ${diferencia_tiempo_1} > 5
        ${problema}=    Set Variable    🚨 CRÍTICO: ${mobile1}[banco] tiene una brecha de rendimiento de ${diferencia_tiempo_1}s (${porcentaje_dif_1}%) entre mobile y desktop. Esto puede impactar significativamente la experiencia del usuario.
        Append To List    ${problemas_criticos}    ${problema}
    ELSE IF    ${diferencia_tiempo_1} > 2
        ${problema}=    Set Variable    ⚠️ MODERADO: ${mobile1}[banco] muestra ${diferencia_tiempo_1}s de diferencia (${porcentaje_dif_1}%) entre plataformas. Revisar optimizaciones mobile.
        Append To List    ${problemas_moderados}    ${problema}
    ELSE IF    ${diferencia_tiempo_1} > 0.5
        ${problema}=    Set Variable    ℹ️ BAJO: ${mobile1}[banco] tiene una pequeña diferencia de ${diferencia_tiempo_1}s (${porcentaje_dif_1}%) entre mobile y desktop.
        Append To List    ${problemas_bajos}    ${problema}
    END
    
    # ANÁLISIS DE RENDIMIENTO - BANCO 2
    ${diferencia_tiempo_2}=    Evaluate    abs(${mobile2}[load_time] - ${desktop2}[load_time])
    ${porcentaje_dif_2}=    Evaluate    round((${diferencia_tiempo_2} / ${desktop2}[load_time]) * 100, 1)
    
    IF    ${diferencia_tiempo_2} > 5
        ${problema}=    Set Variable    🚨 CRÍTICO: ${mobile2}[banco] tiene una brecha de rendimiento de ${diferencia_tiempo_2}s (${porcentaje_dif_2}%) entre mobile y desktop. Esto puede impactar significativamente la experiencia del usuario.
        Append To List    ${problemas_criticos}    ${problema}
    ELSE IF    ${diferencia_tiempo_2} > 2
        ${problema}=    Set Variable    ⚠️ MODERADO: ${mobile2}[banco] muestra ${diferencia_tiempo_2}s de diferencia (${porcentaje_dif_2}%) entre plataformas. Revisar optimizaciones mobile.
        Append To List    ${problemas_moderados}    ${problema}
    ELSE IF    ${diferencia_tiempo_2} > 0.5
        ${problema}=    Set Variable    ℹ️ BAJO: ${mobile2}[banco] tiene una pequeña diferencia de ${diferencia_tiempo_2}s (${porcentaje_dif_2}%) entre mobile y desktop.
        Append To List    ${problemas_bajos}    ${problema}
    END
    
    # ANÁLISIS DE CONSISTENCIA DE TÍTULOS
    ${titulo_inconsistente_1}=    Run Keyword And Return Status    Should Not Be Equal    ${desktop1}[title]    ${mobile1}[title]
    IF    ${titulo_inconsistente_1}
        ${problema}=    Set Variable    🚨 CRÍTICO: ${mobile1}[banco] muestra títulos inconsistentes entre desktop ("${desktop1}[title]") y mobile ("${mobile1}[title]"). Esto sugiere problemas de renderizado o contenido dinámico.
        Append To List    ${problemas_criticos}    ${problema}
    END
    
    ${titulo_inconsistente_2}=    Run Keyword And Return Status    Should Not Be Equal    ${desktop2}[title]    ${mobile2}[title]
    IF    ${titulo_inconsistente_2}
        ${problema}=    Set Variable    🚨 CRÍTICO: ${mobile2}[banco] muestra títulos inconsistentes entre desktop ("${desktop2}[title]") y mobile ("${mobile2}[title]"). Esto sugiere problemas de renderizado o contenido dinámico.
        Append To List    ${problemas_criticos}    ${problema}
    END
    
    # ANÁLISIS COMPARATIVO ENTRE BANCOS
    ${mejor_desktop}=    Run Keyword If    ${desktop1}[load_time] < ${desktop2}[load_time]
    ...    Set Variable    ${desktop1}[banco]
    ...    ELSE    Set Variable    ${desktop2}[banco]
    
    ${mejor_mobile}=    Run Keyword If    ${mobile1}[load_time] < ${mobile2}[load_time]
    ...    Set Variable    ${mobile1}[banco]
    ...    ELSE    Set Variable    ${mobile2}[banco]
    
    ${diferencia_competitiva}=    Run Keyword If    '${mejor_desktop}' != '${mejor_mobile}'
    ...    Set Variable    ⚠️ MODERADO: El liderazgo en rendimiento cambia entre plataformas. ${mejor_desktop} es más rápido en desktop, pero ${mejor_mobile} en mobile. Esto puede crear experiencias inconsistentes para usuarios omnicanal.
    ...    ELSE    Set Variable    ${EMPTY}
    
    IF    '${diferencia_competitiva}' != '${EMPTY}'
        Append To List    ${problemas_moderados}    ${diferencia_competitiva}
    END
    
    # GENERAR REPORTE EN LENGUAJE NATURAL
    ${reporte}=    Set Variable    📋 RESUMEN EJECUTIVO DE BRECHAS:\n\n
    
    ${count_criticos}=    Get Length    ${problemas_criticos}
    ${count_moderados}=    Get Length    ${problemas_moderados}
    ${count_bajos}=    Get Length    ${problemas_bajos}
    
    ${reporte}=    Set Variable    ${reporte}🎯 ESTADO GENERAL: Se encontraron ${count_criticos} problemas críticos, ${count_moderados} moderados y ${count_bajos} menores.\n\n
    
    IF    ${count_criticos} > 0
        ${reporte}=    Set Variable    ${reporte}🚨 PROBLEMAS CRÍTICOS (ATENCIÓN INMEDIATA):\n
        FOR    ${problema}    IN    @{problemas_criticos}
            ${reporte}=    Set Variable    ${reporte}   ${problema}\n
        END
        ${reporte}=    Set Variable    ${reporte}\n
    END
    
    IF    ${count_moderados} > 0
        ${reporte}=    Set Variable    ${reporte}⚠️ PROBLEMAS MODERADOS (REVISAR EN PRÓXIMO SPRINT):\n
        FOR    ${problema}    IN    @{problemas_moderados}
            ${reporte}=    Set Variable    ${reporte}   ${problema}\n
        END
        ${reporte}=    Set Variable    ${reporte}\n
    END
    
    IF    ${count_bajos} > 0
        ${reporte}=    Set Variable    ${reporte}ℹ️ OBSERVACIONES MENORES (OPTIMIZACIÓN CONTINUA):\n
        FOR    ${problema}    IN    @{problemas_bajos}
            ${reporte}=    Set Variable    ${reporte}   ${problema}\n
        END
        ${reporte}=    Set Variable    ${reporte}\n
    END
    
    # RECOMENDACIONES ESTRATÉGICAS
    ${reporte}=    Set Variable    ${reporte}💡 RECOMENDACIONES ESTRATÉGICAS:\n
    IF    ${count_criticos} > 0
        ${reporte}=    Set Variable    ${reporte}   • Priorizar inmediatamente la optimización mobile para problemas críticos\n
        ${reporte}=    Set Variable    ${reporte}   • Implementar monitoreo continuo de consistencia entre plataformas\n
    END
    IF    ${count_moderados} > 0
        ${reporte}=    Set Variable    ${reporte}   • Incluir mejoras de rendimiento mobile en próxima iteración\n
        ${reporte}=    Set Variable    ${reporte}   • Considerar implementación de Progressive Web App (PWA)\n
    END
    ${reporte}=    Set Variable    ${reporte}   • Establecer SLA de rendimiento específicos para mobile vs desktop\n
    ${reporte}=    Set Variable    ${reporte}   • Implementar testing automatizado continuo cross-platform\n
    
    # Convertir a string simple para evitar arrays anidados
    ${reporte_final}=    Convert To String    ${reporte}
    
    RETURN    ${reporte_final}
    [Arguments]    ${result1}    ${result2}
    ${title1}=    Get From Dictionary    ${result1}    title
    ${title2}=    Get From Dictionary    ${result2}    title
    ${banco1}=    Get From Dictionary    ${result1}    banco
    ${banco2}=    Get From Dictionary    ${result2}    banco
    
    Log    ${banco1}: "${title1}"
    Log    ${banco2}: "${title2}"
    
    IF    '${title1}' == 'ERROR' and '${title2}' == 'ERROR'
        Log    [WARN] Ambos bancos tienen errores en título
    ELSE IF    '${title1}' == 'ERROR'
        Log    [WIN] ${banco2} GANA: Solo ${banco2} tiene título válido
    ELSE IF    '${title2}' == 'ERROR'
        Log    [WIN] ${banco1} GANA: Solo ${banco1} tiene título válido
    ELSE IF    '${title1}' == '${title2}'
        Log    [TIE] EMPATE: Títulos idénticos
    ELSE
        Log    [INFO] Títulos diferentes - Ambos válidos
    END