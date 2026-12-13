import WebKit

/// Injected at document start into every frame. Defines the helpers the key
/// bar calls: `window.__nexKey(...)` and `window.__nexPrimary(...)`.
enum KeyScript {
    static let source = """
    (function () {
      window.__nexKey = function (key, code, keyCode, ctrl, alt, shift, meta) {
        var target = document.activeElement || document.body;
        if (!target || !target.dispatchEvent) { return; }
        var init = {
          key: key, code: code, keyCode: keyCode, which: keyCode,
          bubbles: true, cancelable: true,
          ctrlKey: !!ctrl, altKey: !!alt, shiftKey: !!shift, metaKey: !!meta
        };
        target.dispatchEvent(new KeyboardEvent('keydown', init));
        target.dispatchEvent(new KeyboardEvent('keyup', init));
      };
      window.__nexPrimary = function (key, code, keyCode, ctrl, alt, shift) {
        // "primary" = Meta on Mac/iPhone/iPad, Ctrl elsewhere (decided here).
        var isApple = /Mac|iPhone|iPad/.test(navigator.userAgent);
        window.__nexKey(key, code, keyCode, ctrl, alt, shift, isApple);
      };
    })();
    """

    /// Escapes a Swift string for embedding in a JS double-quoted literal.
    /// Handles backslash, quote, backtick and newline.
    static func jsString(_ value: String) -> String {
        var out = "\""
        for ch in value {
            switch ch {
            case "\\": out += "\\\\"
            case "\"": out += "\\\""
            case "`": out += "\\`"
            case "\n": out += "\\n"
            default: out.append(ch)
            }
        }
        out += "\""
        return out
    }
}