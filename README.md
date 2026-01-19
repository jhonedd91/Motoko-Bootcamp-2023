# Motoko Bootcamp 2023 - Proyecto de Activos (Assets)

Este repositorio ha sido corregido y mejorado para ser un proyecto de Motoko funcional utilizando el SDK de DFINITY (`dfx`).

## Cambios realizados:
1. **Estructura del proyecto**: Se ha añadido un archivo `dfx.json` y se ha organizado el código en la carpeta `src/`.
2. **Interfaz Candid**: El contenido original que estaba en español (traducción errónea de Candid) se ha corregido y movido a `src/assets.did`. Ahora utiliza la sintaxis estándar de Candid en inglés, necesaria para que el compilador funcione.
3. **Implementación en Motoko**: Se ha creado un esqueleto funcional en `src/main.mo` que implementa todos los métodos definidos en la interfaz. El actor se ha declarado como `persistent` para cumplir con las últimas versiones de Motoko.
4. **Instalación de herramientas**: Se ha configurado el entorno con `dfx` para permitir la compilación.

## Cómo compilar:
Para verificar que el proyecto es funcional, puedes ejecutar:
```bash
dfx build --check
```

## Estructura de archivos:
- `dfx.json`: Configuración del proyecto.
- `src/assets.did`: Definición de la interfaz del canister.
- `src/main.mo`: Código fuente en Motoko.

## Interfaz Original (Referencia):
El archivo original contenía una traducción al español de la interfaz de un canister de activos. Esta interfaz es utilizada por `dfx` para gestionar archivos estáticos en la Internet Computer.
