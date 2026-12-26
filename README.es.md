# Paste It

[English](README.md) | [简体中文](README.zh-CN.md) | [繁體中文](README.zh-TW.md) | [日本語](README.ja.md) | [한국어](README.ko.md) | [Français](README.fr.md) | [Deutsch](README.de.md) | **Español** | [Polski](README.pl.md) | [Русский](README.ru.md)

Un gestor de portapapeles local para macOS: historial visual, búsqueda instantánea (incluso en el texto dentro de tus capturas de pantalla) y un tacto nativo que no estorba.

**Web:** [paste-it.app](https://paste-it.app)

<a href="https://www.opensourcealternatives.to"><img src="https://www.opensourcealternatives.to/badge-osa.svg" alt="As seen on Open Source Alternatives"></a>

![Panel de historial de Paste It](docs/screenshots/paste-it-history-panel-es.png)

## Qué incluye

- Historial visual con todo lo que copias
- Búsqueda de texto, incluidas las palabras que aparecen en capturas e imágenes
- Vista previa de cualquier elemento, edición rápida y pegado directo
- Fija lo importante (y organízalo en carpetas)
- Paste Stack para pegar varios recortes seguidos en orden

## Instalación

### Homebrew

```sh
brew install --cask yipeng-git/tap/paste-it
```

### Descarga directa (.dmg)

1. Descarga la última versión desde [paste-it.app](https://paste-it.app) o [GitHub Releases](https://github.com/yipeng-git/paste-it/releases/latest).
2. Abre el `.dmg` (o descomprime el archivo) y arrastra **Paste It** a **Aplicaciones**.
3. Ábrela desde Aplicaciones: se quedará en la barra de menús.
4. Para pegar con una sola tecla en otras apps, concede permiso de **Accesibilidad** cuando aparezca el aviso (Ajustes del Sistema → Privacidad y seguridad → Accesibilidad).

Requiere macOS 14 o posterior. Por defecto, las compilaciones oficiales buscan actualizaciones cada seis horas y las descargan en segundo plano; en cuanto están listas, te preguntan si quieres instalar y reiniciar ahora o al salir de la app. Puedes cambiar la comprobación y descarga automáticas en **Ajustes → Acerca de** sin perder tus preferencias previas.

## Cómo se usa

1. Copia como siempre: Paste It guarda el historial en tu Mac.
2. Pulsa **⇧⌘V** (o haz clic en el icono de la barra de menús) para abrir el historial.
3. Empieza a escribir directamente (o pulsa **⌘F**) para buscar, o filtra por tipo, fecha o app de origen. Elige una tarjeta y usa **Intro**, doble clic o **⌘1…9** para ejecutar tu acción principal (detalles abajo).
4. Pulsa **Espacio** para previsualizar sobre el panel. Haz clic en el texto para editarlo; en imágenes verás el OCR y en enlaces, una vista previa de la página.
5. Fija lo que quieras conservar o guárdalo en una carpeta propia (hasta tres carpetas).

El OCR de imágenes se ejecuta en segundo plano y detecta el idioma automáticamente con macOS Vision. Los idiomas disponibles dependen de los modelos del sistema, así que no hace falta elegir ninguno. Las imágenes antiguas mantienen el texto ya guardado; si quieres volver a analizarlas, abre la vista previa y haz clic en **Re-run**. En textos muy cortos o con varios idiomas mezclados la detección automática puede fallar de vez en cuando, y las letras pequeñas o símbolos quizá necesiten un retoque manual.

### Más atajos

| Atajo | Acción |
|-------|--------|
| **⇧⌘V** | Abrir / cerrar el historial |
| **← / →** | Seleccionar el recorte anterior / siguiente fuera de campos de texto |
| **⌘1…9** | Acción principal sobre esa tarjeta |
| **Intro** | Acción principal sobre la selección |
| **⇧Intro** | Pegar como texto sin formato |
| **Espacio** | Vista previa |
| **⌘E** | Editar el elemento seleccionado |
| **⇧⌘C** | Abrir Paste Stack |
| **⌃⌘V** | Pegar una vez el portapapeles actual sin formato |
| **⇧⌘T** | Pausar / reanudar captura (desde el menú) |

**Paste Stack:** pulsa **⇧⌘C**, copia varios fragmentos seguidos para encolarlos y luego pulsa **⌘V** en la app de destino para ir pegándolos uno por uno. El orden (más antiguo o más reciente primero) se cambia en **Ajustes → Pila y carpetas**.

**Selección múltiple:** haz **⌘**-clic en varias tarjetas y pulsa **Intro** en modo Pegado directo para pegarlas en el orden mostrado. **⇧Intro** las pega como texto sin formato en cualquier modo.

Un clic selecciona la tarjeta sin alterar el portapapeles. **⌘C** o el botón Copiar copia un único elemento y mantiene el panel abierto. En **Ajustes → General → Acción principal del historial** puedes elegir entre **Pegado directo** y **Solo copiar**: doble clic, **Intro** y **⌘1…9** siguen la opción elegida. **Pegado directo** viene activo por defecto tanto en instalaciones nuevas como al actualizar, respetando siempre si ya habías elegido **Solo copiar**. **⇧Intro** pega siempre texto sin formato.

El pegado directo necesita permiso de Accesibilidad. Si no está activado, al seleccionar un elemento se copia igual y un aviso te indica cómo volver a tu app y pulsar **⌘V**. Si falla la escritura, se conserva la selección con un botón **Reintentar**. Pulsar **⌘C** con varios elementos seleccionados te pide elegir solo uno, en lugar de copiar en silencio únicamente el primero.

**Retirada y deshacer:** **Retirar del historial** mantiene intactos los recortes guardados en Fijados o en carpetas. **Desfijar** y **Quitar de carpeta** solo afectan a esa ubicación. **Menú → Deshacer retirada / ⌘Z** recupera retiradas recientes durante **30 segundos**, hasta 20 acciones en la sesión actual, protegiendo los archivos adjuntos mientras siga siendo posible deshacer. **Eliminar de todas partes** pide confirmación y no se puede deshacer. Tanto las limpiezas masivas como acortar el tiempo de retención muestran antes cuántos elementos se verán afectados, especificando si incluyen o excluyen los guardados. Confirmar una limpieza masiva cierra el historial para deshacer retiradas.

Al retirar un elemento de forma habitual aparece un **aviso flotante de 3 segundos con Deshacer**; si pasas el cursor por encima el contador se pausa y retoma el tiempo restante al apartarlo. Flota centrado 12 puntos por encima del panel sin alterar su diseño ni robar el foco del teclado. Usa Liquid Glass nativo en macOS 26+ y el material estándar en versiones anteriores: formato cápsula para mensajes breves y rectángulo redondeado de dos líneas cuando el texto es más largo. El botón Deshacer se resalta al pasar el cursor y responde al pulsarlo, sin añadir sombras extra a la ventana. Aunque desaparezca el aviso, el menú y **⌘Z** siguen funcionando dentro del margen original de 30 segundos. Las acciones de carpeta muestran su nombre, por ejemplo **Quitar de «Trabajo»**. **Eliminar de todas partes…** abre la confirmación de borrado permanente.

Los ajustes utilizan una barra lateral nativa siempre visible y sin botón para contraerla, dividida en seis secciones y abierta inicialmente en **General**. Igual que en Ajustes del Sistema, la barra llega hasta la barra de título con filas compactas e iconos a color; la información de versión y las guías interactivas están en **Acerca de**. **General** reúne el inicio automático y tarjetas visuales para la **Acción principal del historial**, enseñando el aviso de Accesibilidad solo cuando eliges Pegado directo sin tener el permiso. En **Atajos** puedes personalizar los tres atajos globales (**⇧⌘V**, **⇧⌘C**, **⌃⌘V**) con teclas interactivas en vivo y restaurar los valores predeterminados. **Historial y almacenamiento** reúne el uso en vivo de adjuntos y base de datos, límites predefinidos de espacio, captura, retención, límite del historial, limpieza y el sondeo en **Avanzado**. **Pila y carpetas** junta las tarjetas visuales FIFO/LIFO con una vista previa en vivo de las pestañas y la gestión de carpetas. **Privacidad e integraciones** agrupa el estado completo de permisos, la captura del portapapeles universal (Handoff), apps ignoradas, control del servidor MCP local y analítica anónima. En macOS 26 la barra lateral adopta Liquid Glass nativo y mantiene el estilo del sistema en versiones anteriores. La ventana recuerda su tamaño y posición.

## Privacidad

El historial se queda en este Mac: sin cuentas ni sincronización en la nube. Las copias de iPhone y iPad cercanos recibidas mediante el portapapeles universal de macOS (Handoff) se capturan por defecto y pueden desactivarse en **Ajustes → Privacidad e integraciones**. Los gestores de contraseñas y otros tipos protegidos del portapapeles se omiten por defecto. Desde Ajustes puedes pausar la captura, ignorar apps concretas y limitar cuánto tiempo se conserva el historial.

La analítica anónima opcional (activa en las compilaciones oficiales) **nunca** incluye contenido del portapapeles, texto OCR, rutas ni búsquedas. Puedes desactivarla cuando quieras en **Ajustes → Privacidad e integraciones**. Más detalles en [`docs/analytics.md`](docs/analytics.md).

## Para agentes (opcional)

[![Paste It MCP server](https://glama.ai/mcp/servers/yipeng-git/paste-it/badges/score.svg)](https://glama.ai/mcp/servers/yipeng-git/paste-it)

Paste It puede exponer un servidor [MCP](https://modelcontextprotocol.io) local para que tus agentes lean y busquen en el historial. **Desactivado por defecto**: activa **MCP** en **Ajustes → Privacidad e integraciones** o desde la barra de menús mientras la app esté abierta (`http://127.0.0.1:17321/mcp`). Configuración y herramientas: [`docs/mcp.md`](docs/mcp.md). También puedes revisar el esquema de herramientas y su puntuación en [Glama](https://glama.ai/mcp/servers/yipeng-git/paste-it), o inspeccionar un endpoint local activo con [MCP Inspector](https://glama.ai/mcp/inspector).

## Compilar desde el código fuente

Para quienes quieran contribuir:

```sh
swift run PasteIt
# o
./scripts/run-app.sh
```

Requiere Xcode / Swift 6.2. Empaquetado y firma: [`docs/mac-packaging.md`](docs/mac-packaging.md). Sistema de actualizaciones: [`docs/mac-updates.md`](docs/mac-updates.md).

## Licencia

[Licencia MIT](LICENSE) — uso libre tanto personal como comercial, con permiso para modificar y redistribuir siempre que se conserven los avisos de copyright y licencia.

Las dependencias de terceros siguen rigiéndose por sus respectivas licencias.
