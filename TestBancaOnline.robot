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
Comparar Bancos - URLs Banca Online
    [Documentation]    Comparación especializada de URLs de banca online entre los 3 bancos
    
    ${urls_data}=    Leer CSV Simple    Urls.csv
    
    # Filtrar solo URLs de banca online
    ${urls_banca}=    Filtrar URLs Por Tipo    ${urls_data}    banca online
    
    Log    💻 ANÁLISIS DE BANCA ONLINE 💻
    FOR    ${url_data}    IN    @{urls_banca}
        ${banco}=    Obtener Banco    ${url_data}[url]
        Log    ${banco} - Banca Online: ${url_data}[url] (Criticidad: ${url_data}[criticidad])
    END
    
    # Obtener URLs de banca online de cada banco
    ${url_bbva}=    Obtener URL Por Banco Y Tipo    ${urls_data}    BBVA    banca online
    ${url_galicia}=    Obtener URL Por Banco Y Tipo    ${urls_data}    GALICIA    banca online  
    ${url_santander}=    Obtener URL Por Banco Y Tipo    ${urls_data}    SANTANDER    banca online
    
    # Comparaciones de banca online
    Log    \n🏦 COMPARACIONES BANCA ONLINE DETALLADAS 🏦
    
    Comparar URLs Banca Online    ${url_bbva}    BBVA    ${url_galicia}    GALICIA
    Comparar URLs Banca Online    ${url_bbva}    BBVA    ${url_santander}    SANTANDER  
    Comparar URLs Banca Online    ${url_galicia}    GALICIA    ${url_santander}    SANTANDER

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
        ${url_dict}=    Create Dictionary
        ...    url=${fields}[0]
        ...    tipo=${fields}[1]
        ...    criticidad=${fields}[2]
        Append To List    ${urls_data}    ${url_dict}
    END
    RETURN    ${urls_data}

Obtener Banco
    [Arguments]    ${url}
    IF    'bbva' in '${url}'.lower()
        RETURN    BBVA
    ELSE IF    'galicia' in '${url}'.lower()
        RETURN    GALICIA
    ELSE IF    'santander' in '${url}'.lower()
        RETURN    SANTANDER
    ELSE
        RETURN    DESCONOCIDO
    END

Filtrar URLs Por Tipo
    [Arguments]    ${urls_data}    ${tipo_buscado}
    ${filtradas}=    Create List
    FOR    ${url_data}    IN    @{urls_data}
        ${tipo_actual}=    Get From Dictionary    ${url_data}    tipo
        IF    '${tipo_actual}' == '${tipo_buscado}'
            Append To List    ${filtradas}    ${url_data}
        END
    END
    RETURN    ${filtradas}

Obtener URL Por Banco Y Tipo
    [Arguments]    ${urls_data}    ${banco_buscado}    ${tipo_buscado}
    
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

Comparar URLs Banca Online
    [Arguments]    ${url1}    ${banco1}    ${url2}    ${banco2}
    [Documentation]    Comparación especializada de plataformas de banca online
    
    Log    \n=== 💻 COMPARANDO BANCA ONLINE ${banco1} vs ${banco2} ===
    Log    URL ${banco1} Banca Online: ${url1}
    Log    URL ${banco2} Banca Online: ${url2}
    
    # PRUEBA DESKTOP CON SELENIUM
    Log    \n1. ANÁLISIS DESKTOP BANCA ONLINE:
    ${desktop1}=    Probar URL Desktop Banca    ${url1}    ${banco1}
    ${desktop2}=    Probar URL Desktop Banca    ${url2}    ${banco2}
    
    # PRUEBA MOBILE CON APPIUM
    Log    \n2. ANÁLISIS MOBILE BANCA ONLINE:
    ${mobile1}=    Probar URL Mobile Banca    ${url1}    ${banco1}
    ${mobile2}=    Probar URL Mobile Banca    ${url2}    ${banco2}
    
    # ANÁLISIS INTELIGENTE DE BRECHAS BANCA ONLINE
    Log    \n3. ANÁLISIS DE BRECHAS BANCA ONLINE:
    ${analisis_brechas}=    Analizar Brechas Banca Online    ${desktop1}    ${desktop2}    ${mobile1}    ${mobile2}
    
    # RESUMEN EJECUTIVO BANCA ONLINE
    Log    \n4. RESUMEN BANCA ONLINE:
    Log    🖥️ DESKTOP ${banco1}: ${desktop1}[load_time]s - "${desktop1}[title]"
    Log    🖥️ DESKTOP ${banco2}: ${desktop2}[load_time]s - "${desktop2}[title]"  
    Log    📱 MOBILE ${banco1}: ${mobile1}[load_time]s - "${mobile1}[title]"
    Log    📱 MOBILE ${banco2}: ${mobile2}[load_time]s - "${mobile2}[title]"
    Log    \n🚨 ANÁLISIS BANCA ONLINE:\n${analisis_brechas}

Probar URL Desktop Banca
    [Arguments]    ${url}    ${banco}
    [Documentation]    Prueba especializada de URLs de banca online en desktop
    ${start_time}=    Get Time    epoch
    
    TRY
        ${chrome_options}=    Evaluate    sys.modules['selenium.webdriver'].ChromeOptions()    sys, selenium.webdriver
        Call Method    ${chrome_options}    add_argument    --no-sandbox
        Call Method    ${chrome_options}    add_argument    --disable-dev-shm-usage
        Call Method    ${chrome_options}    add_argument    --start-maximized
        Call Method    ${chrome_options}    add_argument    --disable-web-security  # Para páginas de login
        
        SeleniumLibrary.Open Browser    ${url}    chrome    options=${chrome_options}
        SeleniumLibrary.Set Window Size    1920    1080
        
        Sleep    10s  # Más tiempo para páginas de login
        
        ${title}=    SeleniumLibrary.Get Title
        SeleniumLibrary.Capture Page Screenshot    desktop_${banco}_banca_online.png
        
        ${end_time}=    Get Time    epoch
        ${load_time}=    Evaluate    ${end_time} - ${start_time}
        
        ${result}=    Create Dictionary
        ...    banco=${banco}
        ...    url=${url}
        ...    title=${title}
        ...    load_time=${load_time}
        ...    status=SUCCESS
        ...    platform=DESKTOP
        ...    tipo=BANCA_ONLINE
        
        Log    [BANCA-DESKTOP] ${banco}: ${load_time}s - "${title}"
        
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
        ...    tipo=BANCA_ONLINE
        ...    error=${error}
        
        Log    [ERROR] ${banco} Banca Online Desktop: ${error}
        
    FINALLY
        SeleniumLibrary.Close Browser
    END
    
    RETURN    ${result}

Probar URL Mobile Banca
    [Arguments]    ${url}    ${banco}
    [Documentation]    Prueba especializada de URLs de banca online en mobile
    ${start_time}=    Get Time    epoch
    
    TRY
        AppiumLibrary.Open Application    
        ...    remote_url=${Remote_URL}
        ...    platformName=Android
        ...    deviceName=${DEVICE_NAME}
        ...    appPackage=${APP_PACKAGE}
        ...    appActivity=${APP_ACTIVITY}
        ...    automationName=UiAutomator2
        ...    newCommandTimeout=60
        
        Sleep    5s
        AppiumLibrary.Go To Url    ${url}
        Sleep    15s  # Más tiempo para páginas de banca online
        
        ${title}=    Set Variable    Banca online móvil cargada
        ${end_time}=    Get Time    epoch
        ${load_time}=    Evaluate    ${end_time} - ${start_time}
        
        ${result}=    Create Dictionary
        ...    banco=${banco}
        ...    url=${url}
        ...    title=${title}
        ...    load_time=${load_time}
        ...    status=SUCCESS
        ...    platform=MOBILE
        ...    tipo=BANCA_ONLINE
        
        Log    [BANCA-MOBILE] ${banco}: ${load_time}s - "${title}"
        
    EXCEPT    AS    ${error}
        ${end_time}=    Get Time    epoch
        ${load_time}=    Evaluate    ${end_time} - ${start_time}
        
        ${result}=    Create Dictionary
        ...    banco=${banco}
        ...    url=${url}
        ...    title=ERROR
        ...    load_time=${load_time}
        ...    status=ERROR
        ...    platform=MOBILE
        ...    tipo=BANCA_ONLINE
        ...    error=${error}
        
        Log    [ERROR] ${banco} Banca Online Mobile: ${error}
        
    FINALLY
        AppiumLibrary.Close Application
    END
    
    RETURN    ${result}

Analizar Brechas Banca Online
    [Arguments]    ${desktop1}    ${desktop2}    ${mobile1}    ${mobile2}
    [Documentation]    Análisis específico para plataformas de banca online
    
    ${reporte}=    Set Variable    
    ${problemas_criticos}=    Create List
    ${problemas_moderados}=    Create List  
    ${problemas_bajos}=    Create List
    
    # ANÁLISIS ESPECÍFICO PARA BANCA ONLINE (más estricto en tiempos)
    ${diferencia_tiempo_1}=    Evaluate    abs(${mobile1}[load_time] - ${desktop1}[load_time])
    ${porcentaje_dif_1}=    Evaluate    round((${diferencia_tiempo_1} / ${desktop1}[load_time]) * 100, 1)
    
    IF    ${diferencia_tiempo_1} > 4  # Más estricto para banca online
        ${problema}=    Set Variable    🚨 CRÍTICO BANCA: ${mobile1}[banco] tiene ${diferencia_tiempo_1}s (${porcentaje_dif_1}%) de brecha en banca online. Impacta experiencia transaccional crítica.
        Append To List    ${problemas_criticos}    ${problema}
    ELSE IF    ${diferencia_tiempo_1} > 2
        ${problema}=    Set Variable    ⚠️ MODERADO BANCA: ${mobile1}[banco] muestra ${diferencia_tiempo_1}s (${porcentaje_dif_1}%) de diferencia en plataforma transaccional. Optimizar UX móvil.
        Append To List    ${problemas_moderados}    ${problema}
    ELSE IF    ${diferencia_tiempo_1} > 0.8
        ${problema}=    Set Variable    ℹ️ BAJO BANCA: ${mobile1}[banco] tiene diferencia menor de ${diferencia_tiempo_1}s (${porcentaje_dif_1}%) en banca online.
        Append To List    ${problemas_bajos}    ${problema}
    END
    
    ${diferencia_tiempo_2}=    Evaluate    abs(${mobile2}[load_time] - ${desktop2}[load_time])
    ${porcentaje_dif_2}=    Evaluate    round((${diferencia_tiempo_2} / ${desktop2}[load_time]) * 100, 1)
    
    IF    ${diferencia_tiempo_2} > 4
        ${problema}=    Set Variable    🚨 CRÍTICO BANCA: ${mobile2}[banco] tiene ${diferencia_tiempo_2}s (${porcentaje_dif_2}%) de brecha en banca online. Impacta experiencia transaccional crítica.
        Append To List    ${problemas_criticos}    ${problema}
    ELSE IF    ${diferencia_tiempo_2} > 2
        ${problema}=    Set Variable    ⚠️ MODERADO BANCA: ${mobile2}[banco] muestra ${diferencia_tiempo_2}s (${porcentaje_dif_2}%) de diferencia en plataforma transaccional. Optimizar UX móvil.
        Append To List    ${problemas_moderados}    ${problema}
    ELSE IF    ${diferencia_tiempo_2} > 0.8
        ${problema}=    Set Variable    ℹ️ BAJO BANCA: ${mobile2}[banco] tiene diferencia menor de ${diferencia_tiempo_2}s (${porcentaje_dif_2}%) en banca online.
        Append To List    ${problemas_bajos}    ${problema}
    END
    
    # ANÁLISIS DE SEGURIDAD Y UX TRANSACCIONAL
    ${mejor_desktop}=    Run Keyword If    ${desktop1}[load_time] < ${desktop2}[load_time]
    ...    Set Variable    ${desktop1}[banco]
    ...    ELSE    Set Variable    ${desktop2}[banco]
    
    ${mejor_mobile}=    Run Keyword If    ${mobile1}[load_time] < ${mobile2}[load_time]
    ...    Set Variable    ${mobile1}[banco]
    ...    ELSE    Set Variable    ${mobile2}[banco]
    
    IF    '${mejor_desktop}' != '${mejor_mobile}'
        ${problema}=    Set Variable    ⚠️ MODERADO BANCA: Inconsistencia en liderazgo transaccional. ${mejor_desktop} lidera en desktop, ${mejor_mobile} en mobile. Puede confundir usuarios omnicanal.
        Append To List    ${problemas_moderados}    ${problema}
    END
    
    # GENERAR REPORTE BANCA ONLINE
    ${count_criticos}=    Get Length    ${problemas_criticos}
    ${count_moderados}=    Get Length    ${problemas_moderados}
    ${count_bajos}=    Get Length    ${problemas_bajos}
    
    ${reporte}=    Set Variable    💻 ANÁLISIS BANCA ONLINE:\n\n
    ${reporte}=    Set Variable    ${reporte}🎯 ESTADO TRANSACCIONAL: ${count_criticos} críticos, ${count_moderados} moderados, ${count_bajos} menores.\n\n
    
    IF    ${count_criticos} > 0
        ${reporte}=    Set Variable    ${reporte}🚨 RIESGO TRANSACCIONAL CRÍTICO:\n
        FOR    ${problema}    IN    @{problemas_criticos}
            ${reporte}=    Set Variable    ${reporte}   ${problema}\n
        END
        ${reporte}=    Set Variable    ${reporte}\n
    END
    
    IF    ${count_moderados} > 0
        ${reporte}=    Set Variable    ${reporte}⚠️ MEJORAS UX RECOMENDADAS:\n
        FOR    ${problema}    IN    @{problemas_moderados}
            ${reporte}=    Set Variable    ${reporte}   ${problema}\n
        END
        ${reporte}=    Set Variable    ${reporte}\n
    END
    
    ${reporte}=    Set Variable    ${reporte}🔒 RECOMENDACIONES BANCA DIGITAL:\n
    ${reporte}=    Set Variable    ${reporte}   • Priorizar optimización mobile para transacciones críticas\n
    ${reporte}=    Set Variable    ${reporte}   • Implementar monitoreo continuo de rendimiento transaccional\n
    ${reporte}=    Set Variable    ${reporte}   • Considerar Progressive Web App para banca móvil\n
    ${reporte}=    Set Variable    ${reporte}   • Establecer SLA específicos para operaciones bancarias\n
    ${reporte}=    Set Variable    ${reporte}   • Testing continuo de flujos transaccionales cross-platform\n
    
    ${reporte_final}=    Convert To String    ${reporte}
    RETURN    ${reporte_final}