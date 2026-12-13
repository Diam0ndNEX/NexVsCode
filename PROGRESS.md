# PROGRESS

## Milestones
- [x] M1 - Pipeline proof (minimal app: NexVsCodeApp + WebView loading https://vscode.dev)
- [x] M2 - Connections and the browser screen (Server, ServerStore, ServerListView, BrowserScreen, WebCoordinator, ErrorOverlay)
- [ ] M3 - Login popups (PopupSheet, createWebViewWith, JS alert/confirm/prompt)
- [ ] M4 - Key bar (KeyBar + KeyScript injection)
- [ ] M5 - Downloads, settings, README (DownloadHandler, SettingsView, file sharing, README)

## Current milestone
M3 - Login popups.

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

## Decisions
- Added `Web/WebController.swift` (extra file beyond the TASK layout) because section 8
  explicitly prescribes it for SwiftUI -> WKWebView communication.
- SettingsView was written already in M2 (BrowserScreen menu opens it); M5 keeps the
  Settings requirements and adds downloads + README.

## BLOCKED
- (nothing)

## Final summary
- (pending)