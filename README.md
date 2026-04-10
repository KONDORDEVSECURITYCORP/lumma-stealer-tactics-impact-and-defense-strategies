<p align="center">
  <img src="assets/img/banner-lumma-stealer.svg" alt="Lumma Stealer - Analisis Forense" width="800"/>
</p>

<h1 align="center">Lumma Stealer: Tacticas, Impacto y Estrategias de Defensa</h1>

<p align="center">
  <strong>Analisis Forense y de Ciberseguridad Integral</strong>
</p>

<p align="center">
  <a href="#descripcion-general"><img src="https://img.shields.io/badge/Tipo-InfoStealer%20(MaaS)-critical?style=for-the-badge" alt="Tipo"/></a>
  <a href="#cadena-de-infeccion"><img src="https://img.shields.io/badge/Vector-Phishing%20%7C%20Malvertising-orange?style=for-the-badge" alt="Vector"/></a>
  <a href="#mitre-attck"><img src="https://img.shields.io/badge/MITRE%20ATT%26CK-Mapeado-blue?style=for-the-badge" alt="MITRE"/></a>
  <a href="#iocs"><img src="https://img.shields.io/badge/IOCs-Documentados-green?style=for-the-badge" alt="IOCs"/></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/Licencia-MIT-yellow?style=for-the-badge" alt="License"/></a>
</p>

<p align="center">
  <a href="docs/01-resumen-ejecutivo.md">Resumen Ejecutivo</a> |
  <a href="docs/02-analisis-tecnico.md">Analisis Tecnico</a> |
  <a href="docs/03-cadena-de-infeccion.md">Cadena de Infeccion</a> |
  <a href="docs/04-caso-youtubers.md">Caso YouTubers</a> |
  <a href="docs/05-iocs.md">IOCs</a> |
  <a href="docs/06-mitre-attack.md">MITRE ATT&CK</a> |
  <a href="docs/07-defensa-y-mitigacion.md">Defensa</a> |
  <a href="docs/08-analisis-c2.md">Analisis C2</a>
</p>

---

## Descripcion General

**Lumma Stealer** (tambien conocido como **LummaC2**) es un malware de tipo **Information Stealer** operado bajo el modelo **Malware-as-a-Service (MaaS)** activo desde agosto de 2022. Fue desarrollado por el actor de amenazas conocido como **"Shamel"** (alias **"Lumma"**) y se distribuye a traves de foros clandestinos, canales de Telegram y mercados en la darknet.

### Datos Clave

| Atributo | Detalle |
|----------|---------|
| **Nombre** | Lumma Stealer / LummaC2 |
| **Tipo** | Information Stealer (MaaS) |
| **Lenguaje** | C |
| **Activo desde** | Agosto 2022 |
| **Actor** | Shamel (alias "Lumma") |
| **Plataformas** | Underground forums (XSS, Exploit.in, RAMP), Telegram |
| **Modelo de pago** | Suscripcion (Personal, Pro, Corporate) via Coinbase |
| **Objetivo principal** | Credenciales, cookies, wallets cripto, datos 2FA |
| **MITRE ATT&CK ID** | S1213 |

### Alcance de este Analisis

Este repositorio contiene un **analisis forense y de ciberseguridad integral** que cubre:

- Analisis tecnico completo del malware y su arquitectura
- Cadena de infeccion detallada (4 etapas)
- Caso de estudio: ataque a YouTubers via spear phishing
- Analisis de la infraestructura C2 y protocolos de comunicacion
- Indicadores de Compromiso (IOCs) completos
- Mapeo MITRE ATT&CK exhaustivo
- Estrategias de defensa, deteccion y mitigacion
- Analisis del codigo fuente del stealer

---

## Arquitectura del Malware

```
                    +---------------------------+
                    |     VECTOR DE ENTRADA     |
                    |  Phishing / Malvertising  |
                    |  Fake CAPTCHA / ClickFix  |
                    +------------+--------------+
                                 |
                                 v
                    +---------------------------+
                    |    PRIMERA ETAPA (Loader) |
                    |  Archivos .scif en        |
                    |  C:\Users\Public\Libraries|
                    |  Anti-debugging activo    |
                    +------------+--------------+
                                 |
                                 v
                    +---------------------------+
                    |   SEGUNDA ETAPA           |
                    |   Process Injection       |
                    |   -> BitLockerToGo.exe    |
                    |   VirtualAllocEx +        |
                    |   WriteProcessMemory      |
                    +------------+--------------+
                                 |
                                 v
                    +---------------------------+
                    |   TERCERA ETAPA           |
                    |   ResumeThread            |
                    |   Ejecucion del payload   |
                    |   inyectado               |
                    +------------+--------------+
                                 |
                                 v
                    +---------------------------+
                    |   CUARTA ETAPA            |
                    |   Comunicacion C2         |
                    |   TLS 1.2 cifrado         |
                    |   HTTPS POST /sawo        |
                    |   Exfiltracion de datos   |
                    +---------------------------+
```

---

## Datos Robados por Lumma Stealer

### Navegadores Objetivo

| Navegador | Datos Extraidos |
|-----------|-----------------|
| Chrome / Chromium | Login Data, Cookies, History, Local Storage, Network Cookies |
| Firefox | key4.db, logins.json, cookies.sqlite, places.sqlite, formhistory.sqlite, cert9.db |
| Edge | Credenciales, cookies, historial, extensiones |
| Brave | Credenciales, cookies, historial, extensiones |
| Opera / Opera GX / Opera Neon | Credenciales, cookies, historial |
| Vivaldi | Credenciales, cookies, historial |
| Kometa | Credenciales, cookies, historial |

### Wallets Criptograficas (40+)

MetaMask, TronLink, Ronin Wallet, Binance Chain Wallet, Yoroi, Nifty, Math, Guarda, Coinbase, Electrum, Ethereum, Exodus, Ledger Live, Atomic, Coinomi, Bitcoin y muchas mas.

### Extensiones 2FA

Authenticator, Authy, EOS Authenticator, GAuth Authenticator, Trezor Password Manager.

### Archivos Buscados

```
seed.txt, pass.txt, ledger.txt, trezor.txt, metamask.txt, bitcoin.txt, wallet.txt, *.pdf
```

---

## Estructura del Repositorio

```
lumma-stealer-tactics-impact-and-defense-strategies/
|
|-- README.md                          # Este archivo
|-- LICENSE                            # Licencia MIT
|-- CONTRIBUTING.md                    # Guia de contribucion
|-- SECURITY.md                        # Politica de seguridad
|-- CHANGELOG.md                       # Historial de cambios
|-- .gitignore                         # Archivos excluidos
|
|-- docs/                              # Documentacion detallada
|   |-- 01-resumen-ejecutivo.md        # Resumen ejecutivo del analisis
|   |-- 02-analisis-tecnico.md         # Analisis tecnico profundo
|   |-- 03-cadena-de-infeccion.md      # Cadena de infeccion completa
|   |-- 04-caso-youtubers.md           # Caso de estudio: YouTubers
|   |-- 05-iocs.md                     # Indicadores de compromiso
|   |-- 06-mitre-attack.md             # Mapeo MITRE ATT&CK
|   |-- 07-defensa-y-mitigacion.md     # Estrategias defensivas
|   |-- 08-analisis-c2.md              # Analisis de infraestructura C2
|   |-- 09-analisis-codigo-fuente.md   # Analisis del codigo fuente
|   +-- 10-evolucion-y-perspectiva.md  # Evolucion y perspectiva 2025-2026
|
|-- iocs/                              # IOCs en formatos procesables
|   |-- hashes.csv                     # Hashes MD5/SHA256
|   |-- domains.txt                    # Dominios C2
|   |-- ips.txt                        # Direcciones IP C2
|   +-- network-signatures.json        # Firmas de red
|
|-- mitre/                             # Mapeo MITRE ATT&CK
|   +-- lumma-stealer-navigator.json   # ATT&CK Navigator layer
|
|-- scripts/                           # Scripts de deteccion
|   +-- detect-lumma-iocs.yar          # Reglas YARA
|
+-- assets/                            # Recursos visuales
    +-- img/                           # Imagenes y diagramas
        +-- banner-lumma-stealer.svg   # Banner del proyecto
```

---

## Inicio Rapido

```bash
# Clonar el repositorio
git clone https://github.com/KONDORDEVSECURITYCORP/lumma-stealer-tactics-impact-and-defense-strategies.git

# Navegar al directorio
cd lumma-stealer-tactics-impact-and-defense-strategies

# Explorar la documentacion
# Comenzar por el resumen ejecutivo
cat docs/01-resumen-ejecutivo.md
```

---

## MITRE ATT&CK - Resumen

| Tactica | Tecnica | ID |
|---------|---------|-----|
| Acceso Inicial | Spearphishing Link | T1566.002 |
| Acceso Inicial | Drive-by Compromise | T1189 |
| Ejecucion | User Execution: Malicious File | T1204.002 |
| Ejecucion | PowerShell / Script | T1059.001 |
| Escalada de Privilegios | Process Injection | T1055 |
| Evasion de Defensa | Virtualization/Sandbox Evasion | T1497 |
| Evasion de Defensa | Debugger Evasion | T1622 |
| Evasion de Defensa | Deobfuscate/Decode Files | T1140 |
| Evasion de Defensa | Disable Security Tools | T1562.001 |
| Evasion de Defensa | Hidden Files/Directories | T1564.001 |
| Descubrimiento | System Information Discovery | T1082 |
| Descubrimiento | Process Discovery | T1057 |
| Descubrimiento | File and Directory Discovery | T1083 |
| Descubrimiento | Browser Discovery | T1217 |
| Acceso a Credenciales | Credentials from Browsers | T1555.003 |
| Acceso a Credenciales | Credentials In Files | T1552.001 |
| Recoleccion | Automated Collection | T1119 |
| Comando y Control | Application Layer Protocol | T1071.001 |
| Exfiltracion | Exfiltration Over C2 Channel | T1041 |

---

## IOCs Destacados

### Hashes (Muestras Criticas)

| Tipo | Hash |
|------|------|
| MD5 (zip) | `4b5450d05fe036f720cc7384f400b0fb` |
| SHA-256 (zip) | `91e268e53754fcaaab91a3ad32ca4f67fbfc4903e75733a7174d28e1b85dd190` |
| MD5 (exe) | `1a3657ef519e3d20930f400dd781dbb2` |
| SHA-256 (exe) | `3669c3c9c47a5e5c59f508976a2732aa1feabfa7c90d1912032e3426c30edde5` |

### Dominios C2

```
alcojoldwograpciw[.]shop    productivelookewr[.]shop
tolerateilusidjukl[.]shop   shatterbreathepsw[.]shop
shortsvelventysjo[.]shop    liabilitynighstjsko[.]shop
demonstationfukewko[.]shop  consnbx[.]su
sirhirssg[.]su              prebwle[.]su
cerasatvf[.]su              averiryvx[.]su
```

> Ver lista completa en [docs/05-iocs.md](docs/05-iocs.md)

---

## Fuentes y Referencias

| Fuente | Enlace |
|--------|--------|
| CYFIRMA Research | [Lumma Stealer: Tactics, Impact, and Defense Strategies](https://www.cyfirma.com/research/lumma-stealer-tactics-impact-and-defense-strategies/) |
| Malware News | [Lumma Stealer Targets YouTubers via Spear-Phishing](https://malware.news/t/lumma-stealer-targets-youtubers-via-spear-phishing-email/67529) |
| ReconCore (GitHub) | [C2-Stealer - LummaC2 Analysis](https://github.com/reconcore/C2-stealer) |
| HPE Airheads | [Lumma Stealer aka LummaC2](https://airheads.hpe.com/blogs/camillaahlquist/2026/01/28/lumma-stealer-aka-lummac2) |
| MITRE ATT&CK | [Software S1213 - Lumma Stealer](https://attack.mitre.org/software/S1213/) |
| Microsoft Security | [Disruption of Lumma Stealer (Mayo 2025)](https://www.microsoft.com/en-us/security/blog/) |
| IC3 CSA | [IC3 Cybersecurity Advisory - Lumma](https://www.ic3.gov/) |

---

## Aviso Legal

> **IMPORTANTE**: Este repositorio tiene fines exclusivamente **educativos y de investigacion en ciberseguridad**. La informacion aqui contenida esta destinada a profesionales de seguridad, investigadores de amenazas y equipos de respuesta a incidentes (CERT/CSIRT). El uso indebido de esta informacion para actividades ilegales esta estrictamente prohibido y es responsabilidad exclusiva del usuario.

---

## Contribuir

Las contribuciones son bienvenidas. Por favor, lee [CONTRIBUTING.md](CONTRIBUTING.md) antes de enviar un Pull Request.

---

## Licencia

Este proyecto esta bajo la licencia MIT. Ver [LICENSE](LICENSE) para mas detalles.

---

<p align="center">
  <strong>KONDOR DEV SECURITY CORP</strong><br/>
  <em>Investigacion en Ciberseguridad y Analisis Forense Digital</em><br/><br/>
  <a href="https://github.com/KONDORDEVSECURITYCORP">GitHub</a>
</p>
