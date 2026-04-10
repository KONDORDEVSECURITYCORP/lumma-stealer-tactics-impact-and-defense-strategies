# Guia de Contribucion

Gracias por tu interes en contribuir a este proyecto de investigacion en ciberseguridad.

## Como Contribuir

### Reportar IOCs Nuevos

1. Abre un **Issue** con la etiqueta `ioc-update`
2. Incluye la fuente del IOC
3. Proporciona el tipo (hash, dominio, IP, URL)
4. Indica la fecha de observacion

### Actualizar Documentacion

1. Haz fork del repositorio
2. Crea una rama: `git checkout -b feature/nombre-del-cambio`
3. Realiza tus cambios
4. Envia un Pull Request con descripcion detallada

### Anadir Reglas de Deteccion

- Reglas YARA: directorio `scripts/`
- Reglas Sigma: directorio `scripts/`
- Incluir metadatos completos (autor, fecha, descripcion, referencia)

## Lineamientos

- Toda la documentacion debe estar en **espanol**
- Los IOCs deben estar **defanged** (ej: `dominio[.]com`)
- Citar fuentes originales siempre que sea posible
- No incluir muestras de malware ejecutables
- Mantener el enfoque **defensivo y educativo**

## Codigo de Conducta

Este proyecto se dedica exclusivamente a la investigacion defensiva en ciberseguridad. No se aceptan contribuciones que promuevan el uso ofensivo del malware documentado.

## Contacto

Para preguntas sobre contribuciones, abre un Issue en el repositorio.
