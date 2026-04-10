# Caso de Estudio: Ataque a YouTubers via Spear Phishing

---

## 1. Resumen del Incidente

| Atributo | Detalle |
|----------|---------|
| **Tipo de ataque** | Spear phishing dirigido |
| **Objetivo** | YouTuber coreano (creador de contenido) |
| **Suplantacion** | Bandai Namco Entertainment |
| **Email utilizado** | `bandai.namco.ma[@]kakao.com` |
| **Payload** | Lumma Stealer via Pure Crypter |
| **Impacto** | Canal de YouTube comprometido y renombrado a "Tesla US" |
| **Resultado** | Canal recuperado; victima publico analisis del ataque |

---

## 2. Ingenieria Social Empleada

### 2.1 Tecnicas de Persuasion

| Tecnica | Implementacion |
|---------|----------------|
| **Impersonacion corporativa** | Suplantacion de Bandai Namco, empresa de videojuegos reconocida |
| **Dominio local credible** | Uso de dominio kakao.com (plataforma coreana popular) |
| **Tema atractivo** | Oferta de colaboracion para promocionar un nuevo juego |
| **Urgencia implicita** | Asunto: "YT Offer 2023" sugiriendo oportunidad limitada |
| **Contenido relevante** | Referencia a "One Piece Odyssey", juego real existente |
| **Medio confiable** | Archivos entregados via Dropbox (plataforma legitima) |

### 2.2 Anatomia del Email de Phishing

```
De:       bandai.namco.ma[@]kakao.com
Para:     [YouTuber victima]
Asunto:   YT Offer 2023

Cuerpo:
- Presentacion como representante de Bandai Namco
- Solicitud de cooperacion para promocionar un nuevo juego
- Instrucciones para descargar material promocional
- Enlace a Dropbox con archivos "necesarios"

Enlace malicioso:
hxxps[:]//www.dropbox[.]com/s/rcrreonkI7d0ah9/
One%20Piece%20Odyssey%20Youtube%20Deal.zip?dl=1
```

### 2.3 Por que Funciono

1. **Contexto laboral**: YouTubers reciben propuestas de colaboracion frecuentemente
2. **Marca reconocida**: Bandai Namco es un publisher de videojuegos real y reconocido
3. **Producto real**: "One Piece Odyssey" es un juego existente de Bandai Namco
4. **Plataforma legitima**: Dropbox no genera sospechas como medio de intercambio
5. **Localizacion**: Dominio kakao.com es la plataforma de comunicacion dominante en Corea del Sur

---

## 3. Cadena de Infeccion Detallada

### 3.1 Fase 1: Entrega del Payload

```
Email de phishing
    |
    v
Enlace a Dropbox
    |
    v
Descarga: "One Piece Odyssey Youtube Deal.zip"
    |
    |-- video_promocional.mp4     (Archivo video LEGITIMO - senuelo)
    |
    +-- One_Piece_Deal_Details.pdf (MALICIOSO - disfrazado de PDF)
        |
        | [En realidad es un ejecutable con icono de PDF]
        |
        v
    Ejecucion del payload inicial
```

**Tecnica del senuelo:** El archivo ZIP incluye un video legitimo junto al archivo malicioso. El video sirve para:
- Dar apariencia de legitimidad al paquete
- Distraer la atencion del archivo malicioso
- Reducir sospechas al abrir el ZIP

### 3.2 Fase 2: Pure Crypter

```
Payload inicial ejecutado
    |
    v
Conexion a servidor C2 para descargar Pure Crypter
    |
    v
Pure Crypter (herramienta C# por "PureCoder")
    |
    |-- Disponible como SaaS en foros clandestinos
    |-- Ofuscacion avanzada
    |-- Capacidad de evasion de EDR
    |
    v
Descifrado de configuracion embebida
    |
    v
Verificacion: Archivo objetivo existe?
    |
    +-- SI: Inyeccion directa
    +-- NO: Process Hollowing
            |
            v
        Lumma Stealer inyectado y activo
```

### 3.3 Fase 3: Ejecucion de Lumma Stealer

```
Lumma Stealer activo en proceso inyectado
    |
    |-- [Recoleccion de datos]
    |   |-- Credenciales de navegadores
    |   |-- Cookies de sesion (incluyendo YouTube/Google)
    |   |-- Wallets criptograficas
    |   |-- Tokens de autenticacion
    |   +-- Datos de 2FA
    |
    v
Empaquetado y cifrado de datos
    |
    v
Exfiltracion via HTTP POST al C2
    |
    v
Datos recibidos en panel del atacante
```

### 3.4 Fase 4: Compromiso del Canal

```
Atacante recibe credenciales/cookies de YouTube
    |
    v
Usa cookies de sesion para acceder al canal
(Bypass de 2FA mediante session hijacking)
    |
    v
Renombra canal a "Tesla US"
    |
    v
Publica contenido de estafa (crypto scams)
    |
    v
[Victima detecta el compromiso]
    |
    v
Recuperacion del canal + publicacion del analisis
```

---

## 4. Analisis de Pure Crypter

### 4.1 Caracteristicas Tecnicas

| Atributo | Detalle |
|----------|---------|
| **Nombre** | Pure Crypter |
| **Desarrollador** | "PureCoder" |
| **Lenguaje** | C# |
| **Modelo** | SaaS (Software as a Service) |
| **Distribucion** | Foros clandestinos |

### 4.2 Funcionalidades

- **Ofuscacion** de payloads para evadir deteccion AV/EDR
- **Process Injection** via Process Hollowing
- **Descifrado en memoria** de configuraciones embebidas
- **Camuflaje de trafico** usando User-Agent `Tesla Browser`
- **Evasion de seguridad** mediante parametros de bypass configurables
- **Seleccion de objetivo** de inyeccion configurable

### 4.3 Configuracion Cifrada

La configuracion de Pure Crypter contiene parametros cifrados que incluyen:
- URL del C2 para descarga del payload final
- Proceso objetivo para inyeccion
- Parametros de evasion de seguridad
- Comportamiento de inyeccion selectiva

---

## 5. Servidores C2 Identificados

### 5.1 Infraestructura C2

```
hxxp[:]//77[.]73[.]134[.]68/c2sock
hxxp[:]//45[.]9[.]74[.]78/c2sock
hxxp[:]//195[.]123[.]226[.]91/c2sock
hxxp[:]//144[.]76[.]173[.]247/c2sock
hxxp[:]//217[.]12[.]206[.]197/c2sock
hxxp[:]//195[.]123[.]226[.]167/c2sock
```

### 5.2 Caracteristicas de la Infraestructura

| IP | Puerto | Protocolo | Endpoint |
|----|--------|-----------|----------|
| 77.73.134.68 | 80 | HTTP | /c2sock |
| 45.9.74.78 | 80 | HTTP | /c2sock |
| 195.123.226.91 | 80 | HTTP | /c2sock |
| 144.76.173.247 | 80 | HTTP | /c2sock |
| 217.12.206.197 | 80 | HTTP | /c2sock |
| 195.123.226.167 | 80 | HTTP | /c2sock |

---

## 6. IOCs del Caso

### 6.1 Hashes de Muestras

| Hash | Tipo |
|------|------|
| `17a9e53240082bd288d35b02986769a0` | MD5 |
| `d18a31b0b3d20a86fc0647d7f47332d648499d52eee68d34857eec61f3b042ce` | SHA-256 |
| `817ee46423164cf2502ae2accffecaa1` | MD5 |
| `350edaca28b1572c31165431bafc7d1e0552c45f3186ffa039de33a58e55144e` | SHA-256 |

*Se documentaron 58 indicadores adicionales en el reporte original.*

### 6.2 URLs Maliciosas

```
hxxps[:]//www.dropbox[.]com/s/rcrreonkI7d0ah9/
One%20Piece%20Odyssey%20Youtube%20Deal.zip?dl=1
```

### 6.3 Email de Phishing

```
Remitente: bandai.namco.ma[@]kakao.com
Asunto: YT Offer 2023
```

---

## 7. Impacto del Ataque

### 7.1 Impacto Directo en la Victima

| Aspecto | Detalle |
|---------|---------|
| **Canal comprometido** | Canal de YouTube del YouTuber coreano tomado |
| **Renombrado** | Canal renombrado a "Tesla US" |
| **Contenido** | Publicacion de estafas de criptomonedas |
| **Perdida de acceso** | Temporal - hasta recuperacion |
| **Datos robados** | Credenciales, cookies, posibles wallets |

### 7.2 Impacto en Suscriptores

- Exposicion a estafas de criptomonedas publicadas en el canal
- Posible perdida de confianza en el creador
- Riesgo de que suscriptores interactuen con contenido malicioso

### 7.3 Recuperacion

La victima logro:
1. Recuperar el acceso al canal de YouTube
2. Restaurar el nombre y contenido original
3. Publicar un video analizando el ataque (concienciacion)

---

## 8. Lecciones Aprendidas

### 8.1 Para Creadores de Contenido

1. **Verificar remitentes**: Confirmar identidad por canales oficiales antes de descargar archivos
2. **No descargar de enlaces no solicitados**: Aun si provienen de plataformas legitimas como Dropbox
3. **Usar claves de seguridad FIDO2**: MFA resistente a phishing para cuentas criticas
4. **No almacenar sesiones permanentes**: Cerrar sesion en navegadores al terminar
5. **Mantener antivirus actualizado**: Con proteccion en tiempo real activa
6. **Verificar extensiones de archivos**: Habilitar la visualizacion de extensiones en Windows

### 8.2 Para Equipos de Seguridad

1. **Bloquear IOCs** del caso en sistemas de defensa perimetral
2. **Monitorizar descargas** desde servicios cloud (Dropbox, Google Drive, etc.)
3. **Implementar sandboxing** para archivos adjuntos y descargas
4. **Capacitar a usuarios de alto perfil** sobre riesgos de spear phishing
5. **Monitorizar User-Agent anomalos** como "Tesla Browser"
6. **Alertar sobre acceso** a `/c2sock` endpoints en trafico HTTP

---

## 9. Infraestructura del Vendedor (Lumma)

### 9.1 Canales de Telegram

| Canal | Proposito |
|-------|-----------|
| `@LummaC2Stealer` | Informacion de actualizaciones del stealer |
| `@lummaseller126` | Soporte tecnico para compradores |
| `@Lummanowork` | Reporte de errores y bugs |

### 9.2 Modelo de Negocio

- Sitio web propio con catalogo de planes
- Modelos de precios escalonados (Personal, Pro, Corporate)
- Pagos exclusivamente en criptomoneda via Coinbase
- Direcciones de pago unicas por transaccion (anti-tracking)
- Soporte tecnico dedicado para operadores

---

[<< Anterior: Cadena de Infeccion](03-cadena-de-infeccion.md) | [Volver al inicio](../README.md) | [Siguiente: IOCs >>](05-iocs.md)
