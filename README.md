# NexVsCode

A personal iPhone + iPad app that shows **VS Code running on your Windows laptop**
through VS Code Remote Tunnels (`https://vscode.dev/tunnel/<machine-name>`) in a
full-screen web view, plus what Safari lacks:

- Saved connections (tunnel name or any http/https URL, e.g. a local code-server)
- A key bar: Esc, Tab, arrows, F1, Quick Open, Save, Undo/Redo, Find, Terminal,
  Comment, plus sticky Ctrl/Alt
- Login that stays saved (shared website data store)
- Keep-screen-awake, zoom (0.5x-2.0x, remembered per server), desktop/mobile site
- A clear "laptop not reachable" screen with Retry
- Downloads saved to the app's Documents folder (visible in the Files app)

The app does NOT run VS Code itself - all code, extensions and terminals run on
the laptop. The main use: watch and chat with the Cline extension from the phone.

## Install

1. Open the repo on GitHub -> **Actions** -> latest green **Build IPA** run.
2. Download the `NexVsCode-ipa` artifact and unzip it -> `Payload/NexVsCode.app`.
3. Sign it with your certificate and install on the device (self-signed IPA;
   e.g. Sideloadly / esign / Xcode devices window - whatever you prefer).
4. First launch: trust the certificate in Settings -> General -> VPN & Device
   Management (iOS may ask once).

App icon: navy-blue gradient tile with a white `</>` glyph - regenerate or tweak
the whole set with `powershell -File tools\make-icon.ps1`.

## Laptop setup

1. VS Code on the laptop: **Accounts menu (bottom left) -> "Turn on Remote
   Tunnel Access"** -> sign in with GitHub -> choose **"Install as a service"**
   so the tunnel runs even when VS Code is closed. Give the machine a short name
   (e.g. `legion`).
2. On the phone/iPad in NexVsCode: add a connection with tunnel name `legion`
   (-> `https://vscode.dev/tunnel/legion`), sign in with the same GitHub account.
3. Windows power settings: when plugged in, **never sleep** (the tunnel stops
   when the laptop sleeps).
4. LM Studio must be running with the model loaded; Cline runs on the laptop, so
   its LM Studio connection (localhost) keeps working.

## Troubleshooting

- **"Can't reach ..." screen** - the laptop is asleep, offline, or the tunnel is
  off. Open `https://vscode.dev/tunnel/<name>` in a desktop browser to check;
  restart VS Code / re-login if the tunnel died.
- **Sign-in popup does nothing** - update to the newest build; the popup is a
  native sheet now (M3).
- **Logged out every time** - Settings -> "Clear website data" was used, or the
  app was reinstalled (data store lives with the app).
- **Key bar missing** - tap the menu button (top right) -> "Show key bar".
- **Editor shortcuts send the wrong modifier** - "primary" is Cmd on Apple
  devices and Ctrl elsewhere; decided in JavaScript from the user agent.
- **Build failed on GitHub** - open the run -> "Error summary" step; fix the
  Swift error and push again.

## Build

Push to `main`; the GitHub Actions workflow (macOS runner) generates the Xcode
project with XcodeGen from `project.yml` and builds an unsigned IPA. No
dependencies, deployment target iOS 17.0.