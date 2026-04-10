# Indicadores de Compromiso (IOCs): Lumma Stealer

---

## 1. Hashes de Archivos

### 1.1 Muestras Principales (CYFIRMA)

| Tipo | Formato | Hash |
|------|---------|------|
| Archivo ZIP | MD5 | `4b5450d05fe036f720cc7384f400b0fb` |
| Archivo ZIP | SHA-256 | `91e268e53754fcaaab91a3ad32ca4f67fbfc4903e75733a7174d28e1b85dd190` |
| Ejecutable | MD5 | `1a3657ef519e3d20930f400dd781dbb2` |
| Ejecutable | SHA-256 | `3669c3c9c47a5e5c59f508976a2732aa1feabfa7c90d1912032e3426c30edde5` |

### 1.2 Muestras del Caso YouTubers (Malware News)

| Tipo | Hash |
|------|------|
| MD5 | `17a9e53240082bd288d35b02986769a0` |
| SHA-256 | `d18a31b0b3d20a86fc0647d7f47332d648499d52eee68d34857eec61f3b042ce` |
| MD5 | `817ee46423164cf2502ae2accffecaa1` |
| SHA-256 | `350edaca28b1572c31165431bafc7d1e0552c45f3186ffa039de33a58e55144e` |

> **Nota**: Se documentaron 58 indicadores adicionales en el reporte original de Malware News.

---

## 2. Dominios C2

### 2.1 Dominios TLD .shop (CYFIRMA)

```
alcojoldwograpciw[.]shop
productivelookewr[.]shop
tolerateilusidjukl[.]shop
shatterbreathepsw[.]shop
shortsvelventysjo[.]shop
liabilitynighstjsko[.]shop
demonstationfukewko[.]shop
```

### 2.2 Dominios TLD .su (HPE Airheads)

```
consnbx[.]su
sirhirssg[.]su
prebwle[.]su
cerasatvf[.]su
averiryvx[.]su
acrislegt[.]su
diadtuky[.]su
rhussois[.]su
todoexy[.]su
```

---

## 3. Direcciones IP

### 3.1 IPs de Infraestructura C2 (CYFIRMA)

```
172.67.157.23
104.21.48.243
```

### 3.2 IPs del Caso YouTubers (Malware News)

```
77.73.134.68
45.9.74.78
195.123.226.91
144.76.173.247
217.12.206.197
195.123.226.167
```

### 3.3 IPs Adicionales (HPE Airheads)

```
134.209.165.152    (consnbx[.]su)
```

---

## 4. URLs Maliciosas

### 4.1 Endpoints C2

```
hxxp[:]//77[.]73[.]134[.]68/c2sock
hxxp[:]//45[.]9[.]74[.]78/c2sock
hxxp[:]//195[.]123[.]226[.]91/c2sock
hxxp[:]//144[.]76[.]173[.]247/c2sock
hxxp[:]//217[.]12[.]206[.]197/c2sock
hxxp[:]//195[.]123[.]226[.]167/c2sock
```

### 4.2 URL de Distribucion (Caso YouTubers)

```
hxxps[:]//www.dropbox[.]com/s/rcrreonkI7d0ah9/One%20Piece%20Odyssey%20Youtube%20Deal.zip?dl=1
```

### 4.3 Endpoint de Exfiltracion (Generico)

```
POST /sawo    (dominios .su)
```

---

## 5. Firmas de Red

### 5.1 TLS Fingerprints

| Tipo | Valor |
|------|-------|
| JA3 (cliente) | `a0e9f5d64349fb13191bc781f81f42e1` |
| JA4 (cliente) | `t12d190800_d83cc789557e_7af1ed941c26` |

### 5.2 User-Agents Asociados

```
Tesla Browser
```

### 5.3 Patrones de Trafico

| Patron | Detalle |
|--------|---------|
| **Protocolo** | HTTPS (TLS 1.2) / HTTP |
| **Metodo** | POST |
| **Content-Type** | `multipart/form-data` / `application/x-www-form-urlencoded` |
| **Endpoint** | `/sawo` (dominios .su) / `/c2sock` (IPs directas) |
| **Campos POST** | hwid, pid, lid, file |

---

## 6. Artefactos en el Sistema de Archivos

### 6.1 Archivos Creados por Lumma

| Ruta | Descripcion |
|------|-------------|
| `C:\Users\Public\Libraries\*.scif` | Archivos del loader con payload embebido |
| `%APPDATA%\Lumma*` | Directorios del malware |
| `%LOCALAPPDATA%\Temp*` | Archivos temporales |

### 6.2 Archivos Accedidos por Lumma

**Navegadores Chromium:**
```
%LOCALAPPDATA%\Google\Chrome\User Data\*\Login Data
%LOCALAPPDATA%\Google\Chrome\User Data\*\Cookies
%LOCALAPPDATA%\Google\Chrome\User Data\*\History
%LOCALAPPDATA%\Google\Chrome\User Data\*\Local Storage
%LOCALAPPDATA%\Google\Chrome\User Data\*\Network Cookies
%LOCALAPPDATA%\Google\Chrome\User Data\*\Local Extension Settings\*
%LOCALAPPDATA%\Microsoft\Edge\User Data\*\Login Data
%LOCALAPPDATA%\BraveSoftware\Brave-Browser\User Data\*\Login Data
```

**Firefox:**
```
%APPDATA%\Mozilla\Firefox\Profiles\*\key4.db
%APPDATA%\Mozilla\Firefox\Profiles\*\logins.json
%APPDATA%\Mozilla\Firefox\Profiles\*\cookies.sqlite
%APPDATA%\Mozilla\Firefox\Profiles\*\places.sqlite
%APPDATA%\Mozilla\Firefox\Profiles\*\formhistory.sqlite
%APPDATA%\Mozilla\Firefox\Profiles\*\cert9.db
```

**Wallets:**
```
%APPDATA%\Electrum\
%APPDATA%\Ethereum\keystore\
%APPDATA%\Binance\
%APPDATA%\Coinomi\
%APPDATA%\Bitcoin\
%APPDATA%\Exodus\
%APPDATA%\Ledger Live\
%APPDATA%\atomic\
```

### 6.3 Archivos Buscados por el Scanner

```
seed.txt
pass.txt
ledger.txt
trezor.txt
metamask.txt
bitcoin.txt
wallet.txt
*.pdf
```

---

## 7. Indicadores de Comportamiento

### 7.1 Procesos

| Indicador | Detalle |
|-----------|---------|
| BitLockerToGo.exe sin uso de USB | Proceso inyectado ejecutandose sin contexto |
| Proceso no firmado creando proceso suspendido | CreateProcess con CREATE_SUSPENDED |
| Acceso masivo a archivos de navegador | Lectura rapida de multiples perfiles |

### 7.2 Registro de Windows

**Verificaciones de VM:**
```
HKEY_LOCAL_MACHINE\HARDWARE\ACPI\DSDT\VBOX_*
HKCU\Software\Wine
```

**Verificaciones de seguridad:**
```
Windows Security Health (lectura de registro)
Windows Defender (lectura de registro)
```

### 7.3 APIs Monitorizadas

```
IsDebuggerPresent
CheckRemoteDebuggerPresent
NtQueryInformationProcess
OutputDebugString
NtSetInformationThread
VirtualAllocEx (PAGE_EXECUTE_READWRITE)
WriteProcessMemory
CreateProcess (CREATE_SUSPENDED)
ResumeThread
```

---

## 8. Email de Phishing (Caso YouTubers)

| Campo | Valor |
|-------|-------|
| **Remitente** | `bandai.namco.ma[@]kakao.com` |
| **Asunto** | `YT Offer 2023` |
| **Suplantacion** | Bandai Namco Entertainment |
| **Archivo adjunto** | Enlace a Dropbox |

---

## 9. Archivos IOC para Herramientas

Los IOCs estan disponibles en formatos procesables en el directorio `/iocs/`:

| Archivo | Formato | Contenido |
|---------|---------|-----------|
| `hashes.csv` | CSV | Hashes MD5 y SHA-256 |
| `domains.txt` | Texto plano | Dominios C2 (un dominio por linea) |
| `ips.txt` | Texto plano | IPs C2 (una IP por linea) |
| `network-signatures.json` | JSON | Firmas de red completas |

---

[<< Anterior: Caso YouTubers](04-caso-youtubers.md) | [Volver al inicio](../README.md) | [Siguiente: MITRE ATT&CK >>](06-mitre-attack.md)
