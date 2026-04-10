# Estrategias de Defensa y Mitigacion: Lumma Stealer

---

## 1. Defensa en Profundidad

### 1.1 Capa de Red (Network)

#### Bloqueo de IOCs

**Accion inmediata:** Bloquear todos los IOCs documentados en firewalls, proxies y sistemas DNS.

```
# Dominios a bloquear en DNS/Proxy
alcojoldwograpciw.shop
productivelookewr.shop
tolerateilusidjukl.shop
shatterbreathepsw.shop
shortsvelventysjo.shop
liabilitynighstjsko.shop
demonstationfukewko.shop
consnbx.su
sirhirssg.su
prebwle.su
cerasatvf.su
averiryvx.su
acrislegt.su
diadtuky.su
rhussois.su
todoexy.su

# IPs a bloquear en firewall
172.67.157.23
104.21.48.243
77.73.134.68
45.9.74.78
195.123.226.91
144.76.173.247
217.12.206.197
195.123.226.167
134.209.165.152
```

#### Politica de TLD

- **Inspeccionar/denegar dominios `.su` recien registrados** (menos de 30 dias)
- Implementar politicas de DNS para TLDs de alto riesgo
- Monitorizar resoluciones DNS a dominios `.su` y `.shop` inusuales

#### Deteccion de Trafico

| Regla | Detalle |
|-------|---------|
| HTTPS a dominios .su con POST /sawo | Alta confianza - Indicador de exfiltracion Lumma |
| JA3 `a0e9f5d64349fb13191bc781f81f42e1` | Fingerprint TLS del cliente Lumma |
| JA4 `t12d190800_d83cc789557e_7af1ed941c26` | Fingerprint TLS v4 del cliente Lumma |
| User-Agent "Tesla Browser" | Indicador de Pure Crypter |
| HTTP POST a /c2sock | Comunicacion C2 directa |
| Rotacion rapida entre dominios en mismo ASN | Patron de failover C2 |

#### Monitoreo de Red

```
# Regla Suricata/Snort (ejemplo)
alert http any any -> any any (
    msg:"LUMMA STEALER - POST to /sawo endpoint";
    content:"POST"; http_method;
    content:"/sawo"; http_uri;
    sid:1000001; rev:1;
)

alert http any any -> any any (
    msg:"LUMMA STEALER - POST to /c2sock endpoint";
    content:"POST"; http_method;
    content:"/c2sock"; http_uri;
    sid:1000002; rev:1;
)

alert http any any -> any any (
    msg:"LUMMA STEALER - Tesla Browser User-Agent";
    content:"Tesla Browser"; http_header;
    sid:1000003; rev:1;
)
```

### 1.2 Capa de Endpoint (Host)

#### EDR / Antimalware

**Configuraciones recomendadas:**

| Configuracion | Detalle |
|---------------|---------|
| Deteccion de syscalls indirectos | Alertar sobre NtOpenFile, NtMapViewOfSection desde procesos no firmados |
| Deteccion de unhooking | Monitorizar intentos de remover hooks de seguridad |
| Process injection monitoring | Alertar sobre VirtualAllocEx + WriteProcessMemory en procesos remotos |
| CreateProcess con CREATE_SUSPENDED | Detectar creacion de procesos suspendidos seguida de inyeccion |
| Long sleep detection | Alertar sobre sleeps >5 minutos en procesos sospechosos |

#### Heuristicas de Deteccion

**Secuencia sospechosa (alta confianza):**
```
1. Enumeracion de procesos
     |
     v
2. Llamadas a APIs anti-debug (IsDebuggerPresent, NtQueryInformationProcess)
     |
     v
3. Verificaciones de VM (lecturas de registro VBOX/Wine)
     |
     v
4. HTTPS POST a dominio externo
```

**Acceso anomalo a archivos de navegador:**
```
Proceso NO navegador accede a:
  %LOCALAPPDATA%\Google\Chrome\User Data\*\Local Extension Settings\*
  %LOCALAPPDATA%\Google\Chrome\User Data\*\Login Data
  %APPDATA%\Mozilla\Firefox\Profiles\*\key4.db
  %APPDATA%\Mozilla\Firefox\Profiles\*\logins.json
```

#### Application Whitelisting

- Implementar politicas de ejecucion que solo permitan aplicaciones autorizadas
- Bloquear ejecucion desde `C:\Users\Public\Libraries\` (ubicacion del loader)
- Restringir ejecucion de scripts desde directorios de descarga

#### Monitoreo del Sistema de Archivos

| Ruta | Accion |
|------|--------|
| `C:\Users\Public\Libraries\*.scif` | Alertar sobre creacion de archivos .scif |
| `%APPDATA%\Lumma*` | Alertar sobre creacion de directorios Lumma |
| `%LOCALAPPDATA%\Temp*` | Monitorizar archivos temporales sospechosos |

### 1.3 Capa de Identidad (Identity)

#### Autenticacion Multifactor (MFA)

**Recomendacion critica:** Implementar **MFA resistente a phishing** para todas las cuentas criticas.

| Tipo de MFA | Resistencia a Lumma | Recomendacion |
|-------------|---------------------|---------------|
| SMS/Llamada | BAJA - Tokens robables | No usar |
| TOTP (Google Auth, Authy) | BAJA - Lumma roba datos de extensiones 2FA | Evitar para cuentas criticas |
| Push notification | MEDIA - Vulnerable a fatigue attacks | Aceptable con precaucion |
| **FIDO2/WebAuthn** | **ALTA** - Resistente a phishing | **RECOMENDADO** |
| **Passkeys** | **ALTA** - Vinculado al dispositivo | **RECOMENDADO** |

#### Gestion de Credenciales

1. **No almacenar credenciales de alto valor en navegadores**
2. Usar gestores de contrasenas dedicados (no extensiones de navegador)
3. Rotar credenciales regularmente
4. Implementar politicas de contrasenas fuertes
5. Monitorizar accesos anomalos a cuentas

#### Sesiones

- No mantener sesiones permanentes en navegadores para cuentas criticas
- Implementar tiempos de sesion cortos para aplicaciones financieras
- Monitorizar sesiones concurrentes desde ubicaciones inusuales

### 1.4 Capa de Correo Electronico (Email)

#### Proteccion Anti-Phishing

| Control | Detalle |
|---------|---------|
| **SPF** | Verificar registros SPF de remitentes |
| **DKIM** | Validar firmas DKIM de correos entrantes |
| **DMARC** | Implementar politica DMARC en modo reject |
| **Sandboxing de adjuntos** | Analizar archivos adjuntos en sandbox antes de entrega |
| **Filtrado de URLs** | Verificar enlaces en correos contra listas de reputacion |
| **Bloqueo de tipos** | Bloquear tipos de archivo peligrosos (.exe, .scr, .scif) |

#### Formacion Anti-Phishing

Capacitar a usuarios (especialmente creadores de contenido) sobre:
- Verificacion de remitentes por canales oficiales
- Reconocimiento de urgencia artificial en emails
- Peligros de descargar archivos de enlaces no verificados
- Reportar emails sospechosos al equipo de seguridad

---

## 2. Caza de Amenazas (Threat Hunting)

### 2.1 Hipotesis de Caza

| Hipotesis | Datos Necesarios | Tecnica |
|-----------|-----------------|---------|
| Un proceso no-navegador esta accediendo a archivos de credenciales | Logs de acceso a archivos | Correlacionar accesos a Login Data, key4.db desde procesos no-navegador |
| BitLockerToGo.exe se ejecuta sin contexto de USB | Logs de procesos | Detectar BitLockerToGo.exe sin evento de conexion USB previo |
| Trafico HTTPS anomalo a dominios .su recien registrados | Logs de DNS/Proxy | Correlacionar resoluciones DNS .su con edad de dominio <30 dias |
| Exfiltracion via POST multipart a endpoints desconocidos | Logs de trafico HTTP/S | Buscar POST multipart/form-data a endpoints no categorizados |
| Proceso realiza verificaciones anti-VM seguidas de conexion externa | Logs de EDR | Secuencia: lecturas de registro VBOX -> conexion HTTPS |

### 2.2 Queries de Busqueda

**KQL (Microsoft Sentinel / Defender):**
```kql
// Deteccion de acceso a credenciales de navegador por proceso no-navegador
DeviceFileEvents
| where FolderPath has_any ("Login Data", "key4.db", "logins.json", "Local Extension Settings")
| where InitiatingProcessFileName !in ("chrome.exe", "msedge.exe", "firefox.exe", "brave.exe", "opera.exe")
| project Timestamp, DeviceName, InitiatingProcessFileName, FolderPath

// Deteccion de BitLockerToGo.exe sospechoso
DeviceProcessEvents
| where FileName == "BitLockerToGo.exe"
| where InitiatingProcessFileName !in ("explorer.exe", "services.exe")
| project Timestamp, DeviceName, InitiatingProcessFileName, ProcessCommandLine

// Deteccion de trafico a dominios .su
DeviceNetworkEvents
| where RemoteUrl endswith ".su"
| where ActionType == "ConnectionSuccess"
| project Timestamp, DeviceName, InitiatingProcessFileName, RemoteUrl, RemoteIP
```

**Sigma Rules (ejemplo):**
```yaml
title: Lumma Stealer - Browser Credential Access by Non-Browser Process
id: a1b2c3d4-e5f6-7890-abcd-ef1234567890
status: experimental
description: Detects non-browser processes accessing browser credential files
logsource:
    category: file_access
    product: windows
detection:
    selection:
        TargetFilename|contains:
            - 'Login Data'
            - 'key4.db'
            - 'logins.json'
            - 'Local Extension Settings'
    filter:
        Image|endswith:
            - '\chrome.exe'
            - '\msedge.exe'
            - '\firefox.exe'
            - '\brave.exe'
            - '\opera.exe'
    condition: selection and not filter
level: high
tags:
    - attack.credential_access
    - attack.t1555.003
```

---

## 3. Respuesta a Incidentes

### 3.1 Playbook de Respuesta

```
DETECCION
    |
    v
1. TRIAJE (15 min)
   - Confirmar indicador (IOC match / heuristica)
   - Identificar sistema(s) afectado(s)
   - Determinar alcance inicial
    |
    v
2. CONTENCION (30 min)
   - Aislar sistema afectado de la red
   - Bloquear dominios/IPs C2 en firewall
   - Preservar evidencia (memoria, disco)
    |
    v
3. INVESTIGACION (2-4 hrs)
   - Analizar procesos activos (buscar BitLockerToGo.exe anomalo)
   - Revisar archivos en C:\Users\Public\Libraries\
   - Verificar acceso a archivos de credenciales
   - Analizar trafico de red hacia dominios .su/.shop
   - Identificar datos potencialmente exfiltrados
    |
    v
4. ERRADICACION (1-2 hrs)
   - Terminar procesos maliciosos
   - Eliminar archivos del malware
   - Limpiar persistencia
   - Verificar integridad del sistema
    |
    v
5. RECUPERACION (2-8 hrs)
   - Cambiar TODAS las credenciales almacenadas en navegadores
   - Revocar tokens de sesion activos
   - Transferir fondos de wallets comprometidos
   - Habilitar MFA FIDO2 donde sea posible
   - Monitorizar cuentas por actividad anomala
    |
    v
6. LECCIONES APRENDIDAS
   - Documentar timeline del incidente
   - Identificar gaps en deteccion
   - Actualizar reglas de deteccion
   - Capacitar usuarios afectados
```

### 3.2 Acciones Criticas Post-Compromiso

| Prioridad | Accion | Tiempo |
|-----------|--------|--------|
| **P0** | Aislar el sistema infectado | Inmediato |
| **P0** | Revocar sesiones activas de todas las cuentas | < 15 min |
| **P0** | Transferir fondos de wallets criptograficas | < 30 min |
| **P1** | Cambiar contrasenas de TODAS las cuentas | < 1 hora |
| **P1** | Habilitar MFA FIDO2 en cuentas criticas | < 2 horas |
| **P1** | Notificar a plataformas afectadas (YouTube, bancos) | < 2 horas |
| **P2** | Analisis forense completo del sistema | < 24 horas |
| **P2** | Monitorizar mercados de credenciales | Continuo |

---

## 4. Monitoreo Continuo

### 4.1 Verificacion en Mercados

- Monitorizar regularmente si credenciales de la organizacion aparecen en mercados de Lumma
- Utilizar servicios de threat intelligence para alertas de credenciales comprometidas
- Resetear tokens y passwords expuestos inmediatamente

### 4.2 Inteligencia de Amenazas

- Suscribirse a feeds de IOCs actualizados de Lumma Stealer
- Monitorizar cambios en la infraestructura C2
- Seguir investigaciones de firmas de seguridad (Microsoft, CYFIRMA, Trend Micro, etc.)
- Participar en comunidades de intercambio de inteligencia (ISACs)

### 4.3 Metricas de Seguridad

| Metrica | Objetivo | Frecuencia |
|---------|----------|------------|
| IOCs bloqueados | 100% de IOCs conocidos | Semanal |
| Tiempo de deteccion (MTTD) | < 1 hora | Por incidente |
| Tiempo de respuesta (MTTR) | < 4 horas | Por incidente |
| Usuarios con MFA FIDO2 | > 95% en cuentas criticas | Mensual |
| Credenciales en navegadores | 0 en cuentas criticas | Trimestral |
| Simulaciones de phishing | > 90% deteccion | Trimestral |

---

## 5. Hardening Especifico

### 5.1 Navegadores

```
# Politicas de Chrome (GPO / Administracion)
- Deshabilitar almacenamiento de contrasenas: PasswordManagerEnabled = false
- Forzar limpieza de cookies al cerrar: CookiesSessionOnlyForUrls
- Restringir extensiones no autorizadas: ExtensionInstallAllowlist
- Bloquear extensiones de wallets no corporativas
```

### 5.2 Windows

```
# Politicas de seguridad
- Restringir ejecucion desde C:\Users\Public\ (AppLocker/WDAC)
- Habilitar Credential Guard
- Habilitar Attack Surface Reduction (ASR) rules
- Monitorizar creacion de procesos suspendidos (Sysmon Event ID 1)
- Monitorizar inyeccion de procesos (Sysmon Event ID 8, 10)
```

### 5.3 Wallets Criptograficas

- Usar hardware wallets (Ledger, Trezor) en lugar de software wallets
- No almacenar seeds/claves en archivos de texto
- Mantener fondos significativos en cold storage
- Verificar transacciones en el dispositivo hardware

---

[<< Anterior: MITRE ATT&CK](06-mitre-attack.md) | [Volver al inicio](../README.md) | [Siguiente: Analisis C2 >>](08-analisis-c2.md)
