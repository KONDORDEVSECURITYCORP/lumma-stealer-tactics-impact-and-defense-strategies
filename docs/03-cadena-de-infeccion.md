# Cadena de Infeccion Completa: Lumma Stealer

---

## 1. Vision General

La cadena de infeccion de Lumma Stealer consta de **4 etapas principales**, cada una disenada para evadir deteccion y maximizar la persistencia y recoleccion de datos.

```
 VICTIMA                    ATACANTE
   |                           |
   |  1. Descarga archivo      |
   |  <----------------------  |  Vector: Phishing/Malvertising/Fake CAPTCHA
   |                           |
   |  2. Ejecuta archivo       |
   |  -------->                |
   |                           |
   |  [ETAPA 1: Loader]       |
   |  Crea .scif en            |
   |  C:\Users\Public\Libraries|
   |                           |
   |  [ETAPA 2: Injection]     |
   |  Inyecta en               |
   |  BitLockerToGo.exe        |
   |                           |
   |  [ETAPA 3: Execution]     |
   |  ResumeThread             |
   |  Payload activo           |
   |                           |
   |  [ETAPA 4: Exfiltration]  |
   |  TLS 1.2 -> C2            |
   |  POST /sawo               |
   |  ---------------------->  |  Datos robados
   |                           |
```

---

## 2. Vectores de Entrada

### 2.1 Sitios Web Falsos de Antivirus

**Caso documentado por CYFIRMA:**

El atacante crea sitios web que imitan productos antivirus legitimos:

| Dominio Falso | Producto Suplantado |
|---------------|---------------------|
| `bitdefender-app[.]com` | Bitdefender Antivirus |

**Mecanismo:**
1. El usuario busca software antivirus en motores de busqueda
2. Resultados patrocinados (malvertising) o SEO poisoning dirigen al sitio falso
3. El usuario descarga un instalador que contiene Lumma Stealer
4. El archivo ZIP contiene un ejecutable disfrazado de instalador legitimo

### 2.2 Spear Phishing (Caso YouTubers)

Detallado en [04-caso-youtubers.md](04-caso-youtubers.md)

### 2.3 Paginas Falsas de CAPTCHA / ClickFix

**Mecanismo:**
1. El usuario navega a un sitio comprometido o malicioso
2. Se muestra un CAPTCHA falso o un mensaje de "verificacion" (ClickFix)
3. El mensaje instruye al usuario a ejecutar un comando en PowerShell o descargar un archivo
4. La accion desencadena la descarga y ejecucion del payload

### 2.4 Abuso de Plataformas Legitimas

- **Dropbox**: Alojamiento de archivos ZIP maliciosos (caso YouTubers)
- **CDNs**: Distribucion de payloads a traves de redes de distribucion de contenido
- **Repositorios de codigo**: GitHub y similares para alojar componentes del malware

### 2.5 Sistemas de Distribucion de Trafico (TDS)

- Redes de redireccion que envian victimas a paginas de descarga de malware
- Basados en geolocation, User-Agent y otros parametros
- Integracion con servicios PPI (Pay-Per-Install)

---

## 3. Etapa 1: Cargador Inicial (Loader)

### 3.1 Descripcion

La primera etapa establece la base para la infeccion mediante la creacion de archivos de configuracion que contienen codigo ejecutable embebido.

### 3.2 Detalles Tecnicos

**Ubicacion de archivos:**
```
C:\Users\Public\Libraries\*.scif
```

**Caracteristicas de los archivos .scif:**
- Contienen codigo ejecutable embebido dentro de una estructura de datos aparentemente benigna
- Utilizan **event-controlled write operations**: las escrituras en disco se retrasan hasta que objetos de evento senalizan
- Este mecanismo dificulta la deteccion por parte de herramientas de analisis que monitorizan escrituras inmediatas en disco

**Tecnicas anti-debugging integradas:**
- Buffered file operations para ocultar la escritura del payload
- Verificacion de depuradores antes de proceder
- Terminacion silenciosa si se detecta analisis

### 3.3 Flujo de Ejecucion

```
1. Usuario ejecuta el archivo descargado (ZIP/EXE)
   |
   v
2. El loader verifica el entorno:
   - IsDebuggerPresent() == false?
   - CheckRemoteDebuggerPresent() == false?
   - No VirtualBox/Wine detectado?
   |
   v  [Si todas las verificaciones pasan]
   |
3. Crea directorio en C:\Users\Public\Libraries\
   |
   v
4. Escribe archivos .scif con payload embebido
   (Event-controlled: espera senal antes de escribir)
   |
   v
5. Pasa el control a la Etapa 2
```

---

## 4. Etapa 2: Inyeccion de Proceso (Process Injection)

### 4.1 Descripcion

El malware inyecta su payload en un proceso legitimo de Windows para ejecutar codigo malicioso bajo la apariencia de un proceso confiable.

### 4.2 Proceso Objetivo

| Proceso | Ruta | Proposito |
|---------|------|-----------|
| `BitLockerToGo.exe` | `C:\Windows\System32\` | Proceso legitimo de Windows utilizado como host |

**Razon de la eleccion:** BitLockerToGo.exe es un proceso firmado por Microsoft que no levanta sospechas en listas de procesos activos, y generalmente esta incluido en listas blancas de EDR.

### 4.3 APIs Utilizadas

```c
// 1. Crear proceso en estado suspendido
CreateProcess(
    "C:\\Windows\\System32\\BitLockerToGo.exe",
    NULL,
    NULL,
    NULL,
    FALSE,
    CREATE_SUSPENDED,  // El proceso se crea pero no ejecuta
    NULL,
    NULL,
    &si,
    &pi
);

// 2. Asignar memoria en el proceso remoto
LPVOID pRemoteBase = VirtualAllocEx(
    pi.hProcess,
    NULL,
    payloadSize,
    MEM_COMMIT | MEM_RESERVE,
    PAGE_EXECUTE_READWRITE  // RWX - Bandera roja para EDR
);

// 3. Escribir el payload en la memoria asignada
WriteProcessMemory(
    pi.hProcess,
    pRemoteBase,
    pPayload,
    payloadSize,
    NULL
);
```

### 4.4 Indicadores de Deteccion

| Indicador | Detalle |
|-----------|---------|
| Creacion de proceso suspendido | `CREATE_SUSPENDED` flag en CreateProcess |
| Asignacion de memoria RWX | `PAGE_EXECUTE_READWRITE` en proceso remoto |
| Escritura en memoria remota | WriteProcessMemory desde proceso no firmado |
| BitLockerToGo.exe sin contexto | Proceso ejecutandose sin que el usuario conecte USB |

---

## 5. Etapa 3: Ejecucion del Payload

### 5.1 Descripcion

Una vez inyectado el payload, el malware reanuda el hilo del proceso suspendido para iniciar la ejecucion del codigo malicioso.

### 5.2 Mecanismo

```c
// 4. Reanudar el hilo suspendido
ResumeThread(pi.hThread);
// El payload de Lumma ahora se ejecuta dentro de BitLockerToGo.exe
```

### 5.3 Acciones Post-Ejecucion

Una vez activo, el payload realiza:

1. **Reconocimiento del sistema:**
   - Enumeracion de nombre de computadora y usuario
   - Listado de procesos activos
   - Deteccion de software de seguridad instalado

2. **Recoleccion de datos:**
   - Escaneo de navegadores instalados
   - Extraccion de credenciales, cookies e historial
   - Busqueda de wallets criptograficas (extensiones + aplicaciones)
   - Escaneo de archivos (seed.txt, pass.txt, wallet.txt, etc.)
   - Extraccion de datos de autenticadores 2FA

3. **Empaquetado:**
   - Compresion de datos recolectados
   - Cifrado del paquete para transmision

---

## 6. Etapa 4: Exfiltracion de Datos

### 6.1 Protocolo de Comunicacion

```
[Proceso infectado (BitLockerToGo.exe)]
        |
        | DNS Query: dominio-c2.su
        v
[Resolucion DNS] -> IP del C2
        |
        | HTTPS TLS 1.2
        v
[Servidor C2]
        |
        | POST /sawo
        | Content-Type: multipart/form-data
        v
[Panel de Administracion del Atacante]
```

### 6.2 Datos Transmitidos

| Campo | Contenido |
|-------|-----------|
| `hwid` | Hardware ID unico del sistema |
| `pid` | Packet ID (identificador de la transmision) |
| `lid` | Identificador del operador/atacante |
| `file` | Archivo comprimido con datos robados |

### 6.3 Rotacion de Dominios

Lumma utiliza un esquema de rotacion rapida de dominios C2:

```
Intento 1: consnbx[.]su        -> Si falla...
Intento 2: sirhirssg[.]su      -> Si falla...
Intento 3: prebwle[.]su        -> Si falla...
Intento 4: cerasatvf[.]su      -> Si falla...
Intento 5: averiryvx[.]su      -> Si falla...
Intento N: [siguiente dominio]  -> Continua rotando
```

**Caracteristicas de la rotacion:**
- Dominios registrados en el mismo ASN/cluster
- TLDs principales: `.su` y `.shop`
- Cambio rapido si un dominio es bloqueado o incautado
- Resolucion a IPs compartidas en infraestructura de hosting

---

## 7. Cadena Alternativa: Pure Crypter

En el caso del ataque a YouTubers, se incorporo **Pure Crypter** como capa adicional:

```
Email de phishing
    |
    v
Dropbox (ZIP malicioso)
    |
    v
ZIP: "One Piece Odyssey Youtube Deal.zip"
    |-- Video legitimo (senuelo)
    +-- PDF malicioso (payload)
        |
        v
    Descarga Pure Crypter desde C2
        |
        v
    Pure Crypter (C#)
    |-- Descifra configuracion
    |-- Verifica archivo destino
    +-- Process Hollowing
            |
            v
        Lumma Stealer activo
            |
            v
        Exfiltracion -> C2
```

**Pure Crypter** anade:
- Capa adicional de ofuscacion (C#)
- Evasion de productos de seguridad
- User-Agent `Tesla Browser` para camuflar trafico
- Configuracion cifrada con parametros de bypass

---

## 8. Resumen de Indicadores por Etapa

| Etapa | Indicador Clave | Tipo |
|-------|----------------|------|
| **Entrada** | Descarga desde dominio sospechoso | Red |
| **Etapa 1** | Archivos .scif en `C:\Users\Public\Libraries\` | Filesystem |
| **Etapa 2** | CreateProcess(BitLockerToGo.exe, SUSPENDED) | Comportamiento |
| **Etapa 2** | VirtualAllocEx con PAGE_EXECUTE_READWRITE | Comportamiento |
| **Etapa 3** | BitLockerToGo.exe sin contexto de uso USB | Proceso |
| **Etapa 4** | HTTPS POST a dominios .su/.shop | Red |
| **Etapa 4** | POST /sawo con multipart/form-data | Red |
| **Etapa 4** | JA3: a0e9f5d64349fb13191bc781f81f42e1 | Red |

---

[<< Anterior: Analisis Tecnico](02-analisis-tecnico.md) | [Volver al inicio](../README.md) | [Siguiente: Caso YouTubers >>](04-caso-youtubers.md)
