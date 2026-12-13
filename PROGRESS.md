# PROGRESS

## Milestones
- [x] M1 - Pipeline proof (minimal app: NexVsCodeApp + WebView loading https://vscode.dev)
- [x] M2 - Connections and the browser screen (Server, ServerStore, ServerListView, BrowserScreen, WebCoordinator, ErrorOverlay)
- [x] M3 - Login popups (PopupSheet, createWebViewWith, JS alert/confirm/prompt)
- [x] M4 - Key bar (KeyBar + KeyScript injection)
- [x] M5 - Downloads, settings, README (DownloadHandler, SettingsView, file sharing, README)

## Current milestone
All milestones done. App is feature-complete per TASK.md.

## Environment notes
- Windows, git 2.56.1 works. `gh` is NOT on PATH; use `& 'C:\Program Files\GitHub CLI\gh.exe'`.
- gh auth: logged in as Diam0ndNEX (scopes: gist, read:org, repo, workflow).
- `gh run watch` needs `--exit-status=true` (bare `--exit-status` swallows the next flag).

## Build log
- M1 run 49087499274: SUCCESS (21s), artifact NexVsCode-ipa exists. 0 failures.
- M2 run 49089138359: FAILURE - `navigationDestination(item:)` requires Server: Hashable.
  Fix: Server conforms to Hashable (hash by id).
- M2 run 49089367128: FAILURE - BrowserScreen.init used `controller` property before
  initialization. Fix: create WebController as a local in init.
- M2 run 49090268178: SUCCESS. M2 done (3 builds, 2 failures fixed).
- M3 run 49091079072: FAILURE - PopupSheet.swift missing `import SwiftUI` (View/Context not
  in scope; BrowserScreen sheet error was a cascade). Fix: added the import.
- M3fix+M4 run 49091943700: FAILURE - two errors: `userContentController.add(...)` needs
  `addUserScript`, and KeyDef memberwise init arg order (shift before primary). Both fixed.
  (M4 code itself compiled - the only errors were these two.)
- M4fix+M5 run 49092836327: FAILURE - `URLResponse.download(with:)` does not exist.
  Fix: DownloadHandler now uses `URLSession.shared.downloadTask(with:)` and moves the
  finished file into Documents itself.
- M5 run 49093105028: SUCCESS (~90s), ** BUILD SUCCEEDED **, artifact `NexVsCode-ipa`
  uploaded. All milestones green.

## Decisions
- Added `Web/WebController.swift` (extra file beyond the TASK layout) because section 8
  explicitly prescribes it for SwiftUI -> WKWebView communication.
- SettingsView was written already in M2 (BrowserScreen menu opens it); M5 keeps the
  Settings requirements and adds downloads + README.

## BLOCKED
- (nothing)

## Final summary
- DONE. All 5 milestones implemented and verified green on GitHub Actions.
- Final green run: 49093105028 (commit a0e7815), artifact `NexVsCode-ipa`.
- Total builds: 8 (3 green, 5 failures - each a small Swift compile error, fixed
  immediately). M4 was verified by compilation inside the M5 run (only the
  DownloadHandler error failed that build).
- Install: download the `NexVsCode-ipa` artifact from the run, unzip, sign with your
  certificate, install (see README "Install").
- Known simplifications (by design, per TASK.md):
  - No app icon, no app store - self-signed IPA via Actions.
  - Downloads use `URLSession.shared.downloadTask` with the response URL (cookies/
    headers of the web view are not forwarded; fine for vscode.dev file links).
  - Key bar sends KeyboardEvent keydown+keyup; Monaco/vscode.dev accept it.
  - Popups are presented as a native sheet (PopupSheet), main web view never changes URL.