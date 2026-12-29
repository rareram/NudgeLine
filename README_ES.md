# NudgeLine

<p align="center">
  Una barra de línea de tiempo nativa y ligera en el borde de tu pantalla macOS para Calendario y Recordatorios de Apple — con acceso a reuniones en 1 clic y mascotas animadas.
</p>

<p align="center">
  <a href="README.md">English</a> | <a href="README_KR.md">한국어</a> | <a href="README_JP.md">日本語</a> | <a href="README_CN.md">简体中文</a> | <a href="README_TW.md">繁體中文</a> | <a href="README_RU.md">Русский</a> | <a href="README_NL.md">Nederlands</a> | <a href="README_FR.md">Français</a> | <a href="README_DE.md">Deutsch</a> | <strong>Español</strong> | <a href="README_IT.md">Italiano</a> | <a href="README_PT.md">Português</a> | <a href="README_TR.md">Türkçe</a>
</p>

<p align="center">
  <a href="https://nudgeline.web.app/"><img src="https://img.shields.io/badge/Website-nudgeline.web.app-0A84FF.svg" alt="Website" /></a>
  <a href="https://github.com/rareram/NudgePet-Maker"><img src="https://img.shields.io/badge/Custom%20Pets-NudgePet--Maker-FF9500.svg" alt="NudgePet-Maker" /></a>
  <a href="https://github.com/rareram/NudgeLine/releases/latest"><img src="https://img.shields.io/github/v/release/rareram/NudgeLine?label=Release&color=34C759" alt="Latest Release" /></a>
  <img src="https://img.shields.io/badge/Platform-macOS%2015.0%2B%20(Sequoia)-blue.svg" alt="Plataforma" />
  <img src="https://img.shields.io/badge/Swift-6.0-orange.svg" alt="Versión de Swift" />
  <img src="https://img.shields.io/badge/Architecture-Apple%20Silicon%20%2F%20Intel-success.svg" alt="Arquitectura" />
  <img src="https://img.shields.io/badge/License-MIT-lightgrey.svg" alt="Licencia" />
</p>

<p align="center">
  <img src="docs/images/preview_en.png" width="100%" alt="Vista previa de NudgeLine: barra de línea de tiempo en el borde de macOS con tarjeta de Calendario de Apple, marcador de Recordatorios, botón de reunión en 1 clic y mascota animada" />
</p>

---

## ¿Por qué NudgeLine?

En la época de macOS de 32 bits, usaba a diario una pequeña utilidad llamada [PixelScheduler](https://pixelscheduler.art-mixture.com/). Cuando macOS pasó a 64 bits dejó de funcionar y nunca encontré nada igual. NudgeLine es mi versión moderna y nativa de aquella idea.

Mantiene esa línea de tiempo discreta en el borde de la pantalla y le suma mascotas que se esconden al acercar el ratón, avisos suaves antes de tus reuniones, un minicalendario y acceso directo a videollamadas y Recordatorios de Apple:

- **Discreto y sin estorbar**: Una fina barra de 1 a 10 px en el borde de tu pantalla te deja ver el ritmo del día sin abrir el calendario. Los clics y el desplazamiento fuera de la barra pasan directo a tus apps abiertas.
- **Directo al grano en un clic**: Únete a llamadas en 11 plataformas (Google Meet, Zoom, Teams, FaceTime y más), limpia automáticamente los enlaces SafeLinks corporativos y abre tus tareas (Notion, Slack, Things, Obsidian) desde insignias limpias.
- **Avisos suaves y 5 mascotas**: Entre 5 y 20 minutos antes de una reunión o recordatorio, tu mascota te avisa con un pequeño bocadillo (o un pulso sutil en la barra). El bocadillo desaparece en 5 segundos o al acercar el cursor. Cinco mascotas integradas (Gato calicó, Perro Jindo, Tigre blanco, Oso lunar y Sapsali) te acompañan y puedes pausarlas cuando quieras.
- **100 % nativo y privado**: Hecho solo con SwiftUI, AppKit y EventKit — sin dependencias externas, unos 50 MB de memoria y cero telemetría. Tu agenda nunca sale de tu Mac.

<p align="center">
  <img src="docs/images/pet_hide_tail_peek.gif" width="130" height="171" title="Ocultar (Mover cola)" alt="Ocultar (Mover cola)" style="margin: 0 18px;" />&nbsp;&nbsp;&nbsp;&nbsp;
  <img src="docs/images/pet_hide_head_peek.gif" width="130" height="171" title="Ocultar (Asomar cabeza)" alt="Ocultar (Asomar cabeza)" style="margin: 0 18px;" />&nbsp;&nbsp;&nbsp;&nbsp;
  <img src="docs/images/pet_hide_squish.gif" width="130" height="171" title="Desaparecer (Aplastado)" alt="Desaparecer (Aplastado)" style="margin: 0 18px;" /><br>
  <em>Tu mascota se esconde tras el borde de la pantalla cuando acercas el cursor (6 animaciones).<br>¿Quieres la tuya? Crea mascotas personalizadas con <a href="https://github.com/rareram/NudgePet-Maker">NudgePet-Maker</a>.</em>
</p>

---

## Instalación y configuración

### 1. Vía Homebrew (Recomendado)

```bash
brew install rareram/tap/nudgeline
```

Para actualizar a la versión más reciente:
```bash
brew upgrade rareram/tap/nudgeline
```

---

### 2. Descarga directa (.dmg)

1. Descargue `NudgeLine.dmg` desde [GitHub Releases](https://github.com/rareram/NudgeLine/releases) y arrastre `NudgeLine.app` a su carpeta `/Applications`.
2. Las futuras actualizaciones se pueden instalar con un solo clic desde el icono de la barra de menús (**Buscar actualizaciones…**).

---

### 3. Permisos y aviso de seguridad

NudgeLine está firmado con un certificado Apple Developer ID y notarizado por Apple. En el primer inicio, macOS solo solicita los permisos estándar del sistema:

1. **Distribución firmada y notarizada**:
   - Las versiones oficiales `.dmg` están firmadas con Apple Developer ID y notarizadas por Apple, por lo que puede abrir `NudgeLine.app` directamente desde `/Applications` sin omitir Gatekeeper.
2. **Acceso a Calendarios y Recordatorios (TCC)**:
   - Cuando se le solicite, conceda acceso a **Calendarios** y **Recordatorios** para que NudgeLine pueda mostrar su horario.
   - Puede revisar o revocar estos permisos en cualquier momento en **Ajustes del Sistema > Privacidad y seguridad > Calendarios / Recordatorios**.
3. **Permiso de Apple Events**:
   - Al hacer clic en un evento para abrir la aplicación Calendario de Apple en esa fecha específica, macOS puede solicitar permiso de Apple Events.
4. **Garantía de cero telemetría**:
   - NudgeLine contiene **cero análisis, rastreo o telemetría de red**. Sus datos permanecen estrictamente confidenciales en su Mac. Consulte la [Política de privacidad](PRIVACY.md).

---

## Funciones principales

### 1. Barra de línea de tiempo en el borde de la pantalla
- **Ubicación flexible**: Colócala en el borde izquierdo, derecho o inferior de tu pantalla.
- **Varias pantallas**: Muéstrala solo en la pantalla principal o en todos tus monitores conectados.
- **Ocultación automática en pantalla completa**: Se oculta sola durante vídeos y presentaciones a pantalla completa (incluidos MacBooks con notch), con opción extra para ocultarla al compartir pantalla.
- **Grosor ajustable**: De 1 a 10 px, con expansión suave al pasar el cursor.
- **Eventos pasados atenuados**: Lo que ya terminó se difumina un poco y vuelve a todo color al pasar el ratón.
- **Horarios superpuestos**: Los eventos simultáneos se alternan con un fundido suave sin recargar la barra.
- **Indicadores de hora**: Triángulo, Domo redondo, Bloque saliente o Anillo con brillo de neón opcional.

### 2. Tarjetas emergentes y minicalendario
- **Tarjetas de acción**: Pasa el cursor por cualquier bloque para ver título, hora, ubicación, notas y un botón para entrar a la reunión en 1 clic.
- **Minicalendario y navegación por teclado**: Elige cualquier día con clic o con las flechas (`←/→/↑/↓`, `T` para hoy, `Enter` confirmar, `⌘+Enter` abrir en Calendario, `Esc` cancelar) para previsualizarlo en tu línea de tiempo antes de volver automáticamente a hoy.
- **Rápido y legible**: Respuesta al instante y texto nítido tanto en modo Claro como en modo Oscuro.
- **Resumen fuera de horario**: Agrupa los eventos de todo el día y los que quedan fuera de tu franja visible (ej.: `3 fuera de rango (21:00)`).

### 3. Mascotas animadas e interacciones
- **5 mascotas integradas**: Gato calicó, Perro Jindo, Tigre blanco, Oso lunar y Sapsali (animaciones 3D de 16 fotogramas).
- **Accesorios combinables y banderas festivas**: Combina accesorios de cabeza (Gorro de Papá Noel, Patito de goma, Mini muñeco de nieve) con accesorios de pata (banderas de 15 países). En modo **Automático**, el gorro navideño (20–26 dic.) y la bandera local con un breve mensaje festivo aparecen solos en los días nacionales.
- **Bocadillos y avisos previos**: Elige **Bocadillo** (predeterminado) o **Línea** (pulso suave) entre 5 y 20 minutos antes de tus citas y recordatorios. Los bocadillos duran 5 segundos y se disipan al acercar el cursor. Activa **Detallado** para añadir eventos normales, recordatorios habituales, un resumen diario y un aviso extra 3 minutos antes.
- **6 formas de esconderse**:
  - `tailPeek`: Esconde el cuerpo y deja la cola moviéndose.
  - `headPeek`: Esconde el cuerpo y asoma solo la cabeza.
  - `pop`: Se encoge y desaparece con un pequeño pop.
  - `vortex`: Desaparece dando vueltas como un remolino.
  - `squish`: Se aplasta suavemente contra el borde.
  - `smoke`: Se esfuma como una nubecita de humo.
- **Mascotas personalizadas compartibles (`.nudgepet`)**: Importa y exporta paquetes `.nudgepet` de un solo archivo (hasta 120 fotogramas dentro de 30 MB decodificados, con validación de seguridad local en 5 pasos), ajuste fino de accesorios por arrastre/botones, emoji de premio, sonido y vista previa de ocultación.
- **Pausa (Snooze)**: Haz clic en el indicador de hora o en la ayuda para dejar descansar a la mascota, con un brillo suave y cuenta atrás.

> **Crea tu propia mascota con [NudgePet-Maker](https://github.com/rareram/NudgePet-Maker)**
> No tienes que limitarte a las 5 mascotas integradas. El repositorio oficial de código abierto **[NudgePet-Maker](https://github.com/rareram/NudgePet-Maker)** incluye una skill de agente IA y un empaquetador para que cualquiera convierta a su mascota o personaje original en un paquete `.nudgepet` listo para importar y compartir en minutos.

### 4. Recordatorios de Apple en la línea de tiempo
- **Marcadores precisos**: Tus recordatorios de hoy con hora aparecen justo en su lugar en la barra.
- **Dos estilos de marcadores**:
  - **Símbolos SF**: Bandera, Diamante, Corazón o Estrella con el color de tu lista.
  - **Premios**: Pescado para el gato, Hueso para el Perro Jindo y Sapsali, Carne para el tigre, Tarro de miel para el Oso lunar.
- **Marca como completado al vuelo**: Tacha tus tareas desde la tarjeta sin abrir la app Recordatorios.

---

## Integraciones compatibles

NudgeLine se integra directamente con las herramientas que ya utiliza a diario:

### 1. Plataformas de videollamadas (11 plataformas)
Acceso en 1 clic desde la tarjeta emergente:
- **Corporativo y Global**: Google Meet, Zoom, Microsoft Teams, Apple FaceTime, Cisco Webex, Amazon Chime.
- **Colaboración y Comunidades**: Discord, Lark, Whereby, Jitsi Meet.
- **Regional**: Naver Whale ON.
- **SafeLinks y Esquemas nativos**: Desempaqueta automáticamente los enlaces seguros de Microsoft Defender y las redirecciones de Google, con inicio nativo mediante esquemas directos para Teams (`msteams://`) y FaceTime (`facetime://`).

### 2. Aplicaciones de productividad y enlaces profundos (10 apps + Web)
Insignias dedicadas para URL de proyectos y tareas en recordatorios y notas:
- **Productividad y Notas**: Notion (`notion://`), Slack (`slack://`), Things 3 (`things://`), Obsidian (`obsidian://`), Bear (`bear://`), Linear (`linear://`), Figma (`figma://`).
- **Apps del sistema Apple**: Apple Mail (`message://`), Notas (`notes://`), Recordatorios (`x-apple-reminderkit://`).
- **Destinos Web**: Insignias limpias con el nombre de host para URL estándar (ej.: `github.com`, `docs.google.com`).
- **Filtro de seguridad de 3 niveles**: Bloquea la ejecución peligrosa de archivos locales y scripts (`file`, `javascript`, etc.), y muestra un cuadro de confirmación con la URL completa antes de abrir esquemas externos no verificados.

### 3. Servicios de mapas (5 servicios)
Abra la ubicación del evento en su servicio de mapas preferido:
- **Servicios compatibles**: Apple Mapas, Google Maps, OpenStreetMap (más Naver Map y Kakao Map en coreano).
- **Configurable**: Seleccione su proveedor predeterminado en **Ajustes > General > Servicio de mapas preferido**.

---

## Atajos, filtros de Concentración y teclas globales

- **Asistente inicial en 3 pasos**: Te guía con los permisos, la posición de la barra y la mascota al iniciar por primera vez (puedes volver a abrirlo en **Ajustes > General**).
- **Filtros de Concentración de macOS**: Oculta automáticamente la barra o la mascota según tu modo de Concentración sin modificar tus ajustes base.
- **Atajos globales y esquema URL**: Asigna teclas globales para el minicalendario, mostrar/ocultar mascota, pausa y actualizar, o automatiza mediante `nudgeline://` (`refresh`, `toggle-pet`, `snooze`, `calendar`, `settings`).
- **Controles de la barra de menús y Acerca de**: Acceso rápido a Ajustes, actualización instantánea, comprobación de actualizaciones (con notas de GitHub) y ventana Acerca de.
- **Atajos de macOS (AppIntents)**:
  - `Refresh Schedule`: Actualizar la línea de tiempo al instante.
  - `Toggle Mascot`: Mostrar u ocultar la mascota.
  - `Snooze Mascot`: Pausar la mascota durante el tiempo configurado.
  - `Open Mini Calendar`: Abrir el minicalendario para previsualizar fechas.

---

## Requisitos y compilación

### Requisitos
- macOS 15.0+ (Sequoia)
- Mac con chip Apple Silicon o procesador Intel

### Compilar desde el código fuente

```bash
# 1. Clonar el repositorio
git clone https://github.com/rareram/NudgeLine.git
cd NudgeLine

# 2. Compilar versión local de depuración
./scripts/build_app.sh
open "build/NudgeLine (Dev).app"

# O compilar versión final de producción
./scripts/build_app.sh --release
open "build/NudgeLine.app"
```

### Ejecutar pruebas unitarias

Ejecuta la suite completa de pruebas automatizadas (83 pruebas en 12 suites) que validan localización, recordatorios, segmentación de eventos, bocadillos, detección de pantalla completa y filtros de seguridad:

```bash
./scripts/run_tests.sh
```

---

## Arquitectura del proyecto

```
NudgeLine/
├── Sources/NudgeLine/
│   ├── Models/         # CalendarEvent, ReminderItem, AppSettings
│   ├── Services/       # CalendarService, ReminderService, Localization, UpdateService
│   └── Views/          # OverlayPanel, PopoverPanel, TimelineBarView, Settings/
├── Tests/NudgeLineTests/ # Suite de pruebas unitarias Swift Testing
└── scripts/            # Scripts de empaquetado, creador de DMG, pruebas y githooks
```

---

## Localización (Localization)

NudgeLine es compatible de forma nativa con 13 idiomas siguiendo estrictamente las directrices macOS HIG de Apple:
- **Predeterminado del sistema** (sigue el idioma configurado en su macOS)
- **Español**
- **Italiano**
- **Português**
- **Türkçe**
- **English** (Inglés)
- **한국어** (Coreano)
- **日本語** (Japonés)
- **简体中文** (Chino simplificado)
- **繁體中文** (Chino tradicional)
- **Русский** (Ruso)
- **Nederlands** (Neerlandés)
- **Français** (Francés)
- **Deutsch** (Alemán)

Además de un idioma secreto que espera ser descubierto en ocasiones especiales o mediante sutiles interacciones.

Puede cambiar su preferencia de idioma en cualquier momento en **Ajustes > General > Idioma**.

---

## Preguntas frecuentes (FAQ)

**¿Funciona NudgeLine con Google Calendar, Outlook o iCloud?**
Sí. NudgeLine lee directamente del Calendario de macOS (EventKit), así que cualquier cuenta de **iCloud, Google Calendar, Outlook o Exchange** conectada en Ajustes del Sistema aparece automáticamente, sin iniciar sesión de nuevo.

**¿Estorba en vídeos a pantalla completa o al compartir pantalla?**
No. Los clics y el desplazamiento fuera de la barra pasan directamente a tus apps, y NudgeLine se oculta solo en vídeos y presentaciones a pantalla completa (incluidos MacBooks con notch) o al compartir pantalla.

**¿Salen mis datos del calendario de mi Mac?**
Nunca. Todos tus eventos y recordatorios se procesan únicamente en la memoria local de tu Mac, sin rastreo ni telemetría. Más detalles en [PRIVACY.md](PRIVACY.md).

**¿Puedo crear una mascota personalizada de mi propio animal o personaje?**
Sí. Usa el kit oficial de código abierto [NudgePet-Maker](https://github.com/rareram/NudgePet-Maker), que incluye una skill de agente IA y un empaquetador para crear y compartir archivos `.nudgepet` sin montaje manual.

---

## Créditos y licencia

- Inspirado en el concepto de PixelScheduler (2014-2015) de Andreas Katzian & ARTMIXTURE.
- Licencia: [Licencia MIT](LICENSE).
- Derechos de autor: (c) 2026 rareram. Todos los derechos reservados.
