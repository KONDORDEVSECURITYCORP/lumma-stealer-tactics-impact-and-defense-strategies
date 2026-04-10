# Mapeo MITRE ATT&CK: Lumma Stealer

---

## 1. Resumen del Mapeo

Lumma Stealer emplea tecnicas que abarcan **10 tacticas** del framework MITRE ATT&CK, desde el acceso inicial hasta la exfiltracion de datos. Este mapeo consolida informacion de las 4 fuentes analizadas.

**MITRE ATT&CK Software ID:** [S1213](https://attack.mitre.org/software/S1213/)

---

## 2. Matriz Completa

### 2.1 Acceso Inicial (Initial Access) - TA0001

| Tecnica | ID | Descripcion en Lumma | Fuente |
|---------|----|----------------------|--------|
| **Phishing: Spearphishing Link** | T1566.002 | Correos con enlaces a Dropbox conteniendo ZIPs maliciosos dirigidos a YouTubers | Malware News |
| **Phishing: Spearphishing Attachment** | T1566.001 | Archivos adjuntos maliciosos disfrazados de documentos PDF | IC3 CSA, CYFIRMA |
| **Drive-by Compromise** | T1189 | Sitios web falsos de antivirus (bitdefender-app.com) y paginas ClickFix | CYFIRMA, HPE |

### 2.2 Ejecucion (Execution) - TA0002

| Tecnica | ID | Descripcion en Lumma | Fuente |
|---------|----|----------------------|--------|
| **User Execution: Malicious File** | T1204.002 | Victima ejecuta archivo descargado (ZIP/EXE disfrazado de PDF) | CYFIRMA, Malware News |
| **Command and Scripting Interpreter: PowerShell** | T1059.001 | Ejecucion de scripts PowerShell en variantes ClickFix | HPE, Trellix |
| **Command and Scripting Interpreter: JavaScript** | T1059.010 | Scripts JS en cadena de distribucion | HPE |
| **Command and Scripting Interpreter: Lua** | T1059.011 | Scripts Lua en variantes especificas | HPE |

### 2.3 Persistencia (Persistence) - TA0003

| Tecnica | ID | Descripcion en Lumma | Fuente |
|---------|----|----------------------|--------|
| **Event Triggered Execution** | T1546 | Archivos .scif con event-controlled write operations | CYFIRMA |

### 2.4 Escalada de Privilegios (Privilege Escalation) - TA0004

| Tecnica | ID | Descripcion en Lumma | Fuente |
|---------|----|----------------------|--------|
| **Process Injection** | T1055 | Inyeccion en BitLockerToGo.exe via VirtualAllocEx + WriteProcessMemory | CYFIRMA |
| **Process Injection: Process Hollowing** | T1055.012 | Pure Crypter implementa Process Hollowing para inyectar Lumma | Malware News |

### 2.5 Evasion de Defensa (Defense Evasion) - TA0005

| Tecnica | ID | Descripcion en Lumma | Fuente |
|---------|----|----------------------|--------|
| **Virtualization/Sandbox Evasion** | T1497 | Deteccion de VirtualBox (ACPI\DSDT\VBOX_*), Wine | CYFIRMA, HPE |
| **Virtualization/Sandbox Evasion: System Checks** | T1497.001 | Lecturas de BIOS/System/VideoBIOS strings | HPE |
| **Debugger Evasion** | T1622 | IsDebuggerPresent, NtQueryInformationProcess, busqueda de OLLYDBG | CYFIRMA, HPE |
| **Deobfuscate/Decode Files or Information** | T1140 | Decodificacion "edx765", descifrado de configuracion Pure Crypter | CYFIRMA, Malware News |
| **Hidden Artifacts: Hidden Files and Directories** | T1564.001 | Archivos .scif en directorios publicos | CYFIRMA |
| **Impair Defenses: Disable or Modify Tools** | T1562.001 | Unhooking de CommandLineToArgvW, eliminacion de hooks EDR | HPE |
| **Process Injection** | T1055 | Ejecucion dentro de proceso legitimo firmado por Microsoft | CYFIRMA |
| **Obfuscated Files or Information** | T1027 | Ofuscacion de strings, API Hashing, alta entropia en PE sections | ReconCore, HPE |
| **Indirect Command Execution** | T1202 | Syscalls indirectos: NtOpenFile, NtMapViewOfSection, etc. | HPE |

### 2.6 Acceso a Credenciales (Credential Access) - TA0006

| Tecnica | ID | Descripcion en Lumma | Fuente |
|---------|----|----------------------|--------|
| **Credentials from Password Stores: Credentials from Web Browsers** | T1555.003 | Extraccion de Login Data, key4.db, logins.json de 7+ navegadores | Todas |
| **Unsecured Credentials: Credentials In Files** | T1552.001 | Busqueda de seed.txt, pass.txt, wallet.txt y archivos PDF | Malware News, CYFIRMA |
| **Steal Web Session Cookie** | T1539 | Robo de cookies de sesion para session hijacking | Todas |

### 2.7 Descubrimiento (Discovery) - TA0007

| Tecnica | ID | Descripcion en Lumma | Fuente |
|---------|----|----------------------|--------|
| **System Information Discovery** | T1082 | Enumeracion de nombre de computadora, usuario, HWID | Malware News, HPE |
| **Process Discovery** | T1057 | Listado de procesos con filtros de interes | HPE |
| **File and Directory Discovery** | T1083 | Escaneo de directorios de wallets, navegadores y archivos clave | CYFIRMA |
| **Software Discovery: Security Software Discovery** | T1518.001 | Lectura de registros de Windows Security Health y Windows Defender | HPE |
| **Browser Information Discovery** | T1217 | Enumeracion de navegadores instalados y perfiles | HPE |

### 2.8 Recoleccion (Collection) - TA0009

| Tecnica | ID | Descripcion en Lumma | Fuente |
|---------|----|----------------------|--------|
| **Automated Collection** | T1119 | Recoleccion automatizada de credenciales, wallets y archivos | HPE |
| **Data Staged: Local Data Staging** | T1074.001 | Datos recopilados y empaquetados localmente antes de exfiltracion | HPE |
| **Data from Local System** | T1005 | Extraccion de archivos locales de wallets y navegadores | Todas |

### 2.9 Comando y Control (Command and Control) - TA0011

| Tecnica | ID | Descripcion en Lumma | Fuente |
|---------|----|----------------------|--------|
| **Application Layer Protocol: Web Protocols** | T1071.001 | HTTPS POST a dominios .su/.shop y HTTP a IPs directas | Todas |
| **Encrypted Channel: Asymmetric Cryptography** | T1573.002 | TLS 1.2 para comunicaciones C2 | CYFIRMA |
| **Dynamic Resolution** | T1568 | Rotacion rapida de dominios C2 | HPE |

### 2.10 Exfiltracion (Exfiltration) - TA0010

| Tecnica | ID | Descripcion en Lumma | Fuente |
|---------|----|----------------------|--------|
| **Exfiltration Over C2 Channel** | T1041 | Datos exfiltrados via HTTP/HTTPS POST al mismo canal C2 | Todas |
| **Exfiltration Over Web Service** | T1567 | Uso de protocolos web estandar para exfiltracion | HPE |

---

## 3. Diagrama de Flujo ATT&CK

```
ACCESO INICIAL                    EJECUCION                     ESCALADA
T1566.002 Spearphishing    ->    T1204.002 User Execution  ->  T1055 Process Injection
T1566.001 Attachment        ->    T1059.001 PowerShell      ->  T1055.012 Process Hollowing
T1189 Drive-by              ->    T1059.010 JavaScript
                                  T1059.011 Lua

EVASION DE DEFENSA                                             CREDENCIALES
T1497 VM/Sandbox Evasion                                       T1555.003 Browser Creds
T1622 Debugger Evasion                                         T1552.001 Creds in Files
T1562.001 Disable Tools                                        T1539 Session Cookies
T1140 Deobfuscation
T1564.001 Hidden Files
T1027 Obfuscation
T1202 Indirect Syscalls

DESCUBRIMIENTO                    RECOLECCION                   EXFILTRACION
T1082 System Info           ->    T1119 Automated Collection -> T1041 Over C2 Channel
T1057 Processes             ->    T1074.001 Data Staging     -> T1567 Over Web Service
T1083 Files/Dirs            ->    T1005 Local Data
T1518.001 Security Software
T1217 Browser Discovery

COMANDO Y CONTROL
T1071.001 HTTPS/HTTP POST
T1573.002 TLS 1.2
T1568 Domain Rotation
```

---

## 4. Cobertura por Fuente

| Fuente | Tacticas Cubiertas | Tecnicas Unicas |
|--------|-------------------|-----------------|
| CYFIRMA | 8 | T1564.001, T1546 |
| Malware News | 7 | T1055.012, T1189 (caso phishing) |
| ReconCore (GitHub) | 5 | Analisis de codigo fuente |
| HPE Airheads | 10 | T1497.001, T1562.001, T1568, T1202, T1518.001, T1217, T1119 |

---

## 5. Archivo Navigator

El archivo `mitre/lumma-stealer-navigator.json` contiene el layer de ATT&CK Navigator para visualizacion interactiva en [MITRE ATT&CK Navigator](https://mitre-attack.github.io/attack-navigator/).

---

[<< Anterior: IOCs](05-iocs.md) | [Volver al inicio](../README.md) | [Siguiente: Defensa y Mitigacion >>](07-defensa-y-mitigacion.md)
