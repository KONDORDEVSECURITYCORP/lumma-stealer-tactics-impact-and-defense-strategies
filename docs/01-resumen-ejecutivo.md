# Resumen Ejecutivo: Lumma Stealer (LummaC2)

<p align="center">
  <img src="https://img.shields.io/badge/Amenaza-CRITICA-red?style=for-the-badge" alt="Critica"/>
  <img src="https://img.shields.io/badge/Tipo-InfoStealer-orange?style=for-the-badge" alt="InfoStealer"/>
  <img src="https://img.shields.io/badge/Modelo-MaaS-blue?style=for-the-badge" alt="MaaS"/>
  <img src="https://img.shields.io/badge/Activo%20Desde-2022-purple?style=for-the-badge" alt="2022"/>
</p>

---

## 1. Descripcion de la Amenaza

**Lumma Stealer** (tambien conocido como **LummaC2 Stealer**) es un malware de tipo *Information Stealer* que opera bajo el modelo de **Malware-as-a-Service (MaaS)** desde agosto de 2022. Fue desarrollado por el actor de amenazas identificado como **"Shamel"** (alias **"Lumma"**), y se ha convertido en una de las herramientas de robo de informacion mas prevalentes en el ecosistema criminal cibernetico.

### 1.1 Modelo de Negocio

El malware se comercializa a traves de:

- **Foros clandestinos**: XSS, Exploit.in, RAMP
- **Canales de Telegram**:
  - `@LummaC2Stealer` - Informacion y actualizaciones
  - `@lummaseller126` - Soporte tecnico
  - `@Lummanowork` - Reporte de errores
- **Sitio web propio** con modelos de precios escalonados
- **Pagos en criptomoneda** via Coinbase con direcciones unicas por transaccion

### 1.2 Planes de Suscripcion

| Plan | Descripcion |
|------|-------------|
| **Personal** | Funcionalidades basicas de robo de credenciales |
| **Pro** | Funcionalidades avanzadas + soporte prioritario |
| **Corporate** | Acceso completo + personalizacion + panel dedicado |

---

## 2. Capacidades Principales

### 2.1 Robo de Datos

| Categoria | Detalle |
|-----------|---------|
| **Navegadores** | Chrome, Chromium, Edge, Firefox, Brave, Opera, Vivaldi, Kometa (credenciales, cookies, historial, extensiones, cache) |
| **Wallets Cripto** | 40+ extensiones y aplicaciones: MetaMask, TronLink, Ronin, Binance, Coinbase, Electrum, Exodus, Ledger Live, Atomic, Coinomi |
| **2FA** | Authenticator, Authy, EOS Authenticator, GAuth, Trezor Password Manager |
| **Archivos** | seed.txt, pass.txt, ledger.txt, trezor.txt, metamask.txt, bitcoin.txt, wallet.txt, *.pdf |
| **Otros** | Clientes email, FTP/RDP, datos de Telegram |

### 2.2 Tecnicas de Evasion

- Deteccion de maquinas virtuales (VirtualBox, Wine)
- Evasion de depuradores (IsDebuggerPresent, NtQueryInformationProcess)
- Unhooking de APIs de seguridad
- Syscalls indirectos (NtOpenFile, NtMapViewOfSection, etc.)
- Ofuscacion de strings con marcador "edx765"
- API Hashing para ocultar llamadas a Windows API
- Long sleeps (>5 minutos) para evadir sandboxes
- Process Injection en procesos legitimos (BitLockerToGo.exe)

### 2.3 Infraestructura C2

- Comunicacion via **HTTPS** (TLS 1.2)
- Dominios rotativos en TLD `.shop` y `.su`
- Endpoint principal: `POST /sawo`
- Exfiltracion mediante `multipart/form-data` y `application/x-www-form-urlencoded`
- JA3 fingerprint: `a0e9f5d64349fb13191bc781f81f42e1`

---

## 3. Vectores de Ataque Documentados

1. **Sitios web falsos de antivirus** (ej: bitdefender-app.com)
2. **Spear phishing** dirigido a creadores de contenido (YouTubers)
3. **Malvertising** y paginas falsas de CAPTCHA/ClickFix
4. **Abuso de plataformas legitimas** (Dropbox, CDNs, repositorios de codigo)
5. **Sistemas de distribucion de trafico** (TDS)
6. **Vendedores de PPI** (Pay-Per-Install) / trafico

---

## 4. Impacto Documentado

### 4.1 Impacto Directo

- **Robo masivo de credenciales** de navegadores y aplicaciones
- **Compromiso de wallets criptograficas** con perdida directa de fondos
- **Toma de cuentas** (Account Takeover) en plataformas sociales y financieras
- **Compromiso de canales de YouTube** para distribuir estafas (ej: renombrados a "Tesla US")

### 4.2 Impacto Indirecto

- **Venta de acceso inicial** a operadores de ransomware
- **Reventa de credenciales** en mercados clandestinos
- **Fraude financiero** usando datos bancarios robados
- **Suplantacion de identidad** con datos personales exfiltrados

---

## 5. Estado Actual (2025-2026)

### 5.1 Disrupcion de Mayo 2025

- **~2,300 dominios** incautados en accion coordinada multi-stakeholder
- Participacion de **Microsoft**, **FBI**, **Europol** y otros
- Desmantelamiento temporal de infraestructura C2

### 5.2 Resurgimiento

- **Semanas despues** de la disrupcion: reemergencia con infraestructura mas sigilosa
- Nuevos metodos de distribucion mas discretos
- **Al menos 6 versiones** rastreadas con cambios iterativos en URIs, formatos POST, dominios y evasion
- Microsoft y otras firmas continuan el rastreo activo

---

## 6. Evaluacion de Riesgo

| Factor | Nivel | Justificacion |
|--------|-------|---------------|
| **Prevalencia** | ALTA | Amplia distribucion MaaS, bajo costo de entrada |
| **Sofisticacion** | MEDIA-ALTA | Evasion avanzada pero codigo base con debilidades |
| **Impacto** | CRITICO | Robo directo de fondos cripto + credenciales |
| **Persistencia** | ALTA | Resurgimiento rapido post-disrupcion |
| **Deteccion** | MEDIA | Detectable con IOCs actualizados y heuristicas EDR |

---

## 7. Recomendaciones Inmediatas

1. **Bloquear IOCs** en firewalls, proxies y DNS (ver [05-iocs.md](05-iocs.md))
2. **Implementar MFA resistente a phishing** (FIDO2/WebAuthn)
3. **No almacenar credenciales criticas** en navegadores
4. **Desplegar EDR** con capacidad de deteccion de syscalls indirectos
5. **Monitorear acceso** a directorios de extensiones de navegador
6. **Capacitar usuarios** sobre lures de phishing y ClickFix
7. **Inspeccionar/denegar dominios .su** recien registrados
8. **Verificar credenciales** en mercados de Lumma regularmente

---

> **Documento elaborado por**: KONDOR DEV SECURITY CORP
> **Fecha**: Abril 2026
> **Clasificacion**: Uso publico - Investigacion en ciberseguridad

[Volver al inicio](../README.md) | [Siguiente: Analisis Tecnico >>](02-analisis-tecnico.md)
