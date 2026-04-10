# Analisis del Codigo Fuente: LummaC2 Stealer

---

> **Fuente**: Analisis basado en el repositorio [reconcore/C2-stealer](https://github.com/reconcore/C2-stealer) (fork de x86byte/LummaC2-Stealer), que contiene codigo reverse-engineered del malware.

---

## 1. Informacion del Repositorio

| Atributo | Valor |
|----------|-------|
| **Repositorio** | reconcore/C2-stealer |
| **Directorio principal** | LummaC2-Stealer/ |
| **Commits** | 63 en rama principal |
| **Lenguaje** | C (100%) |
| **Origen** | Fork de x86byte/LummaC2-Stealer |
| **Tipo de analisis** | Ingenieria inversa (reverse engineering) |

---

## 2. Arquitectura del Codigo

### 2.1 Estructura de Modulos

```
LummaC2-Stealer/
|
|-- [Modulo de Inicializacion]
|   |-- Resolucion dinamica de APIs
|   |-- Verificaciones anti-analisis
|   +-- Configuracion del entorno
|
|-- [Modulo de Recoleccion]
|   |-- ExtractUserData (Chromium)
|   |-- ExtractFirefoxProfileData (Firefox)
|   |-- Wallet Extractor (extensiones + apps)
|   +-- File Scanner
|
|-- [Modulo de Evasion]
|   |-- API Hashing (ResolveTheHash)
|   |-- String Obfuscation (TrasStrings)
|   |-- Anti-Debug checks
|   +-- Anti-VM checks
|
|-- [Modulo de Comunicacion]
|   |-- ProcessAndSendData
|   |-- wininet.dll HTTP POST
|   +-- multipart/form-data builder
|
+-- [Utilidades]
    |-- allocateMemory
    |-- requestMemoryAllocation
    |-- processPath
    +-- GetFilePath
```

---

## 3. Funciones Criticas

### 3.1 ResolveTheHash - Resolucion Dinamica de APIs

**Proposito:** Resolver funciones de la API de Windows en tiempo de ejecucion usando hashes, en lugar de importaciones estaticas.

**Tecnica:** API Hashing
- Calcula un hash del nombre de cada funcion exportada por DLLs cargadas
- Compara contra hashes hardcodeados para encontrar la funcion deseada
- Evita que los nombres de APIs aparezcan en la Import Address Table (IAT)

**Evaluacion:**
- Implementacion basica pero funcional
- Detectable por herramientas de analisis estatico que reconocen patrones de API hashing
- Util contra analisis superficial de imports

### 3.2 TrasStrings / GetFilePath - Ofuscacion de Strings

**Proposito:** Decodificar strings ofuscados en tiempo de ejecucion.

**Mecanismo:**
- Marcador de codificacion: `"edx765"`
- Las strings se almacenan codificadas en el binario
- La funcion TrasStrings decodifica cuando se necesita la string
- GetFilePath usa el mismo esquema para construir rutas de archivos

**Evaluacion:**
- **Trivialmente eludible** por analistas de malware
- La presencia del marcador "edx765" es en si misma un IOC
- Un script simple puede decodificar todas las strings automaticamente

### 3.3 allocateMemory / requestMemoryAllocation

**Proposito:** Funciones personalizadas de asignacion de memoria.

**Evaluacion:**
- **Manejo de errores deficiente** - no verifican correctamente resultados nulos
- Anaden complejidad innecesaria sobre las APIs estandar de Windows
- `allocateMemory` es poco fiable en condiciones de baja memoria
- Posible causa de crashes no manejados

### 3.4 processPath - Recorrido de Directorios

**Proposito:** Recorrer recursivamente directorios para encontrar archivos objetivo.

**Mecanismo:**
- Funcion recursiva que enumera archivos y subdirectorios
- Compara nombres contra patrones objetivo
- Recolecta archivos coincidentes para exfiltracion

**Evaluacion:**
- **Vulnerable a path traversal** mediante enlaces simbolicos
- **Susceptible a DoS** si encuentra estructuras de directorios circulares o extremadamente profundas
- No implementa limites de profundidad de recursion

### 3.5 ExtractUserData - Extraccion de Chromium

**Proposito:** Extraer credenciales, cookies e historial de navegadores basados en Chromium.

**Proceso:**
```
1. Construir ruta: %LOCALAPPDATA%\[Navegador]\User Data\
2. Enumerar perfiles (Default, Profile 1, Profile 2, etc.)
3. Por cada perfil:
   a. Copiar Login Data (SQLite) a archivo temporal
   b. Abrir base de datos y leer tabla 'logins'
   c. Descifrar contrasenas usando CryptUnprotectData / AES-GCM
   d. Copiar Cookies, History, Local Storage
   e. Enumerar Local Extension Settings (wallets)
4. Empaquetar datos extraidos
```

**Rutas hardcodeadas:**
```c
// Chromium browsers
"\\Google\\Chrome\\User Data\\"
"\\Microsoft\\Edge\\User Data\\"
"\\BraveSoftware\\Brave-Browser\\User Data\\"
"\\Opera Software\\Opera Stable\\"
"\\Opera Software\\Opera GX Stable\\"
"\\Opera Software\\Opera Neon\\User Data\\"
"\\Vivaldi\\User Data\\"
"\\Kometa\\User Data\\"
```

### 3.6 ExtractFirefoxProfileData - Extraccion de Firefox

**Proposito:** Extraer credenciales y datos de perfiles de Firefox.

**Proceso:**
```
1. Construir ruta: %APPDATA%\Mozilla\Firefox\Profiles\
2. Enumerar perfiles (*.default-release, etc.)
3. Por cada perfil:
   a. Copiar key4.db (base de datos de claves)
   b. Copiar logins.json (credenciales cifradas)
   c. Copiar cookies.sqlite
   d. Copiar places.sqlite (historial/marcadores)
   e. Copiar formhistory.sqlite (datos de formularios)
   f. Copiar cert9.db (certificados)
4. Descifrar credenciales usando claves de key4.db
5. Empaquetar datos extraidos
```

### 3.7 ProcessAndSendData - Exfiltracion

**Proposito:** Empaquetar y transmitir datos robados al servidor C2.

**Proceso:**
```
1. Comprimir datos recolectados (ZIP)
2. Construir request HTTP POST:
   - URL: http://195.123.226.91 (hardcodeado)
   - Method: POST
   - Content-Type: multipart/form-data
   - Body: hwid + pid + lid + archivo comprimido
3. Enviar usando wininet.dll
4. Verificar respuesta del C2
```

**Evaluacion:**
- **IP hardcodeada** (195.123.226.91) - facilmente bloqueable
- **HTTP plano** (no HTTPS) en esta variante - interceptable
- Facilmente detectable por monitoreo de red

---

## 4. Wallet IDs Hardcodeados

### 4.1 Extensiones de Navegador

El codigo contiene IDs de extensiones hardcodeados para 40+ wallets criptograficas:

**Wallets principales:**
```
MetaMask
TronLink
Ronin Wallet
Binance Chain Wallet
Yoroi
Nifty Wallet
Math Wallet
Guarda
Coinbase Wallet
```

**Autenticadores:**
```
Google Authenticator
Authy
EOS Authenticator
GAuth Authenticator
Trezor Password Manager
```

**Ubicacion en el filesystem:**
```
%LOCALAPPDATA%\Google\Chrome\User Data\*\Local Extension Settings\[extension-id]\
```

### 4.2 Aplicaciones de Wallet Locales

```c
// Rutas hardcodeadas en el codigo
"\\Electrum\\"            // %APPDATA%\Electrum
"\\Ethereum\\keystore\\"  // %APPDATA%\Ethereum\keystore
"\\Binance\\"             // %APPDATA%\Binance (archivos JSON)
"\\Coinomi\\"             // %APPDATA%\Coinomi
"\\Bitcoin\\"             // %APPDATA%\Bitcoin
"\\Exodus\\"              // %APPDATA%\Exodus
"\\Ledger Live\\"         // %APPDATA%\Ledger Live
"\\atomic\\"              // %APPDATA%\atomic
```

---

## 5. Evaluacion de Seguridad del Codigo

### 5.1 Matriz de Evaluacion

| Componente | Calidad | Deteccion | Comentario |
|------------|---------|-----------|------------|
| **API Hashing** | Media | Media | Basico pero funcional |
| **String Obfuscation** | Baja | Facil | Marcador "edx765" trivial |
| **Memory Management** | Baja | N/A | Errores sin manejo, crasheos potenciales |
| **Directory Traversal** | Media | Media | Funcional pero vulnerable a DoS |
| **Browser Extraction** | Alta | Media | Amplia cobertura de navegadores |
| **Wallet Extraction** | Alta | Media | 40+ wallets cubiertos |
| **Network Exfiltration** | Baja | Facil | HTTP plano, IP hardcodeada |
| **Anti-Analysis** | Baja | Facil | Tecnicas basicas facilmente eludibles |

### 5.2 Debilidades Identificadas

1. **Ofuscacion trivial:** La codificacion "edx765" se puede revertir automaticamente
2. **Configuracion rigida:** Valores hardcodeados limitan la adaptabilidad
3. **Exfiltracion predecible:** HTTP POST facilmente detectable
4. **Calidad de codigo baja:** Clasificada como desarrollo "skiddie"
5. **Sin persistencia robusta:** No implementa mecanismos de persistencia avanzados
6. **Memoria insegura:** Funciones de asignacion sin verificaciones adecuadas

### 5.3 Fortalezas del Malware

A pesar de sus debilidades tecnicas:

1. **Amplia superficie de ataque:** 40+ wallets, 7+ navegadores
2. **Modelo MaaS accesible:** Bajo costo = muchos operadores = alta prevalencia
3. **Actualizaciones constantes:** 6+ versiones con mejoras iterativas
4. **Ecosistema de soporte:** Canales Telegram, foro propio, soporte tecnico
5. **Rotacion de infraestructura:** Cambio rapido de dominios C2

---

## 6. Indicadores Derivados del Codigo

### 6.1 IOCs Estaticos

| Indicador | Tipo | Origen |
|-----------|------|--------|
| Marcador "edx765" en strings | Archivo | Ofuscacion de strings |
| IP 195.123.226.91 | Red | Hardcodeada en exfiltracion |
| HTTP POST multipart a IP directa | Red | Patron de exfiltracion |
| IDs de extensiones de wallet | Archivo | Hardcodeados en codigo |

### 6.2 IOCs de Comportamiento

| Indicador | Tipo | Origen |
|-----------|------|--------|
| Acceso secuencial a Login Data de multiples navegadores | Comportamiento | ExtractUserData |
| Lectura de key4.db seguida de logins.json | Comportamiento | ExtractFirefoxProfileData |
| Acceso a Local Extension Settings de wallets | Comportamiento | Wallet Extractor |
| Uso de wininet.dll para HTTP POST desde proceso no-navegador | Comportamiento | ProcessAndSendData |

---

## 7. Reglas de Deteccion Derivadas

### 7.1 Regla YARA

```yara
rule LummaC2_Stealer_Strings {
    meta:
        description = "Detects LummaC2 Stealer based on code patterns"
        author = "KONDOR DEV SECURITY CORP"
        date = "2026-04"
        reference = "https://github.com/reconcore/C2-stealer"

    strings:
        $marker = "edx765" ascii
        $ua = "Tesla Browser" ascii
        $endpoint1 = "/sawo" ascii
        $endpoint2 = "/c2sock" ascii
        $func1 = "ResolveTheHash" ascii
        $func2 = "TrasStrings" ascii
        $func3 = "ExtractUserData" ascii
        $path1 = "\\Local Extension Settings\\" ascii
        $path2 = "\\Login Data" ascii
        $path3 = "\\key4.db" ascii
        $wallet1 = "\\Electrum\\" ascii
        $wallet2 = "\\Ethereum\\keystore\\" ascii

    condition:
        uint16(0) == 0x5A4D and
        (
            ($marker and any of ($endpoint*)) or
            (2 of ($func*)) or
            ($ua and any of ($path*)) or
            (3 of ($path*, $wallet*) and any of ($endpoint*))
        )
}
```

---

[<< Anterior: Analisis C2](08-analisis-c2.md) | [Volver al inicio](../README.md) | [Siguiente: Evolucion y Perspectiva >>](10-evolucion-y-perspectiva.md)
