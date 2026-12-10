<p align="center">
  <img src="assets/docs/banner.png" alt="Sumi (墨) — niri · wayland · dark minimal" width="100%">
</p>

# Sumi (墨)

Rice propio para **niri** (Wayland) — estética *OLED + carmesí / dark minimal*: superficies
near-black, tipografía mono y **un** color de acento que se extrae del wallpaper.
Toda la paleta la genera [matugen](https://github.com/InioX/matugen) a partir de la
imagen de fondo, así que el sistema entero cambia de tono al cambiar el wallpaper,
siempre en clave oscura.

> Construido desde cero. Inspirado en la cultura de ricing de niri, sin reutilizar
> configuraciones de terceros.

## Capturas

![Escritorio limpio — niri + waybar](assets/docs/desktop-clean.png)

| Terminal (`kitty` + `fastfetch` + `btop`) | Launcher (`fuzzel`) |
|:---:|:---:|
| ![Terminal](assets/docs/desktop-terminal.png) | ![Launcher](assets/docs/desktop-launcher.png) |

| Bloqueo (`hyprlock`) | Login (`SDDM`) |
|:---:|:---:|
| ![Lockscreen](assets/docs/lock-hyprlock.png) | ![Login SDDM](assets/docs/login-sddm.png) |

## Stack

| Pieza          | Herramienta   |
|----------------|---------------|
| Compositor     | niri          |
| Barra          | waybar        |
| Launcher       | fuzzel        |
| Notificaciones | dunst         |
| Wallpaper      | awww (swww)   |
| Bloqueo        | swaylock      |
| Menú de salida | wlogout       |
| Motor de color | matugen       |
| Terminales     | alacritty, kitty |
| Monitor        | btop          |

## Instalación

```sh
git clone https://github.com/andrwvaz2/Sumi-Rice.git ~/sumi
~/sumi/install.sh
```

Luego engancha el arranque en `~/.config/niri` (spawn-at-startup):

```kdl
spawn-sh-at-startup "~/sumi/bin/sumi-start"
```

y añade el include del layout generado:

```kdl
include "sumi-layout.kdl"
```

## Uso

```sh
wall -p            # elegir wallpaper (fuzzel) y re-tematizar todo
wall /ruta/img     # aplicar una imagen concreta
wall               # re-aplicar el último wallpaper

sumi-lock          # bloquear pantalla
```

### Efectos de tinta (sumi-e)

![Animación de tinta sumi-e en niri — apertura y cierre de ventanas](assets/docs/ink-animation.gif)

<sub>[Ver clip original 1080p 60fps (MP4)](assets/docs/ink-animation.mp4)</sub>

- **Ventanas (niri):** abren y cierran **disolviéndose como tinta** (shader de revelado
  por ruido) y todo el movimiento usa curvas suaves "de flujo" — ver `niri/sumi-animations.kdl`.
- **Wallpaper:** al cambiarlo, la nueva imagen se expande como una **gota de tinta** desde un
  punto aleatorio (transición `grow` de awww). Ajusta con `SUMI_TRANSITION` (grow·outer·wave·fade).
- **Bloqueo:** swaylock-effects muestra la pantalla en **gris + desenfoque + viñeta**
  (tinta lavada) con anillo musgo y reloj.

### Ajustar el carácter del acento

```sh
SUMI_PREFER=less-saturation wall    # acento más apagado (más mono)
SUMI_PREFER=saturation      wall    # acento más vivo (por defecto)
SUMI_SCHEME=scheme-neutral  wall    # paleta aún más neutra
```

## Estructura

```
sumi/
├── install.sh                 instalador idempotente
├── matugen/
│   ├── config.toml            qué plantillas genera y dónde
│   └── templates/             plantillas (fuente de verdad del color)
├── waybar/                    config.jsonc + style.css (estáticos)
├── wlogout/                   layout (estático) + iconos
└── bin/                       wall · sumi-start · sumi-lock
```

Los colores se escriben en tiempo de ejecución a `~/.cache/sumi/` y a los directorios
de cada app; esos archivos **no** se versionan (ver `.gitignore`).

## Terminales

Al contrario que el resto del sistema, **alacritty y kitty usan una paleta fija**
(no la deriva matugen del wallpaper): la paleta *Cosmic · Sumi* — negros puros,
texto papel y acento musgo `#8B9388`. Vive en `terminal/` y la enlaza `install.sh`.

El **prompt** es [Starship](https://starship.rs) en estilo Sumi (`terminal/starship.toml`,
enlazado a `~/.config/starship.toml`), activado en fish desde `config.fish`:
directorio en fern, rama en oro, árbol sucio en coral, `❯` en musgo.

## Créditos

La paleta de terminal está adaptada de
[**cosmic-sumi-theme**](https://github.com/atraxsrc/cosmic-sumi-theme) de atraxsrc (MIT).

<p align="center">
  <img src="assets/docs/logo-hanko.png" alt="Sello Sumi 墨" width="56">
</p>
