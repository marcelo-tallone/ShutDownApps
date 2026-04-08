# ShutDownApps

Utilidad de barra de menu para macOS que permite cerrar todas las aplicaciones abiertas de una sola vez. Vive en la barra de menu con un icono de power y ofrece varias opciones de cierre rapido.

## Caracteristicas

- **Cerrar todas las apps** — cierra todas las aplicaciones abiertas con un solo click
- **Cerrar todas excepto la actual** — cierra todo menos la app que tengas en primer plano
- **Cerrar apps individuales** — submenu con la lista de apps abiertas para cerrar una por una
- **Cierre seguro** — cada app recibe una solicitud de cierre normal (Cmd+Q), respetando dialogos de confirmacion y guardado
- **Confirmacion** — antes de cerrar muestra un dialogo de confirmacion para evitar cierres accidentales
- **Sin icono en el Dock** — vive discretamente en la barra de menu (icono de power)
- **Apps del sistema protegidas** — nunca cierra Finder, Dock, Control Center ni otros procesos del sistema

## Requisitos

- **macOS 12.0 (Monterey)** o superior
- **Xcode Command Line Tools** instalados (para el compilador `swiftc`)
- Arquitectura **Intel (x86_64)** o **Apple Silicon (arm64)**

## Instalacion

### 1. Clonar el repositorio

```bash
git clone https://github.com/marcelo-tallone/ShutDownApps.git
cd ShutDownApps
```

### 2. Instalar Xcode Command Line Tools (si no las tenes)

```bash
xcode-select --install
```

### 3. Compilar

```bash
bash build.sh
```

Esto genera la aplicacion en `build/ShutDownApps.app`.

### 4. Instalar (opcional)

```bash
cp -r build/ShutDownApps.app /Applications/
```

### 5. Ejecutar sin instalar

```bash
open build/ShutDownApps.app
```

> **Primera vez:** macOS puede mostrar un aviso de seguridad porque la app no tiene firma de Apple Developer. Ir a **Configuracion del Sistema > Privacidad y Seguridad** y hacer click en **"Abrir de todos modos"**. O alternativamente, hacer **click derecho > Abrir** la primera vez.

### 6. (Opcional) Auto-inicio al encender la Mac

```bash
cat > ~/Library/LaunchAgents/com.user.shutdownapps.plist << 'EOF'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>Label</key>
    <string>com.user.shutdownapps</string>
    <key>ProgramArguments</key>
    <array>
        <string>/Applications/ShutDownApps.app/Contents/MacOS/ShutDownApps</string>
    </array>
    <key>RunAtLoad</key>
    <true/>
    <key>KeepAlive</key>
    <false/>
</dict>
</plist>
EOF

launchctl load ~/Library/LaunchAgents/com.user.shutdownapps.plist
```

Para desactivar el auto-inicio:

```bash
launchctl unload ~/Library/LaunchAgents/com.user.shutdownapps.plist
```

## Uso

| Accion | Resultado |
|--------|-----------|
| Click en icono de power | Abre el menu |
| "Cerrar todas las apps" | Cierra todas las apps abiertas |
| "Cerrar todas excepto la actual" | Cierra todo menos la app en primer plano |
| "Apps abiertas" | Submenu con lista de apps para cerrar individualmente |
| "Salir de ShutDownApps" (Cmd+Q) | Cierra ShutDownApps |

## Estructura del proyecto

```
ShutDownApps/
├── main.swift          # Codigo fuente principal
├── create_icon.swift   # Script que genera el icono de la app
├── Info.plist          # Configuracion del bundle de macOS
└── build.sh            # Script de compilacion
```

## Desinstalacion

```bash
# Quitar de Aplicaciones
rm -rf /Applications/ShutDownApps.app

# Quitar auto-inicio (si fue configurado)
launchctl unload ~/Library/LaunchAgents/com.user.shutdownapps.plist
rm ~/Library/LaunchAgents/com.user.shutdownapps.plist
```

## Licencia

Este proyecto es de uso libre.
