import SwiftUI
import UIKit

/// Horizontal scrollable row of editor shortcuts, shown above the keyboard.
/// Plain SwiftUI buttons styled as key caps with 44pt+ tap targets; on iPad the
/// buttons are centered instead of stretched.
struct KeyBar: View {
    let controller: WebController
    /// Hides the bar (used by the built-in "x" button). Optional.
    var onHide: (() -> Void)? = nil

    @State private var stickyCtrl = false
    @State private var stickyAlt = false

    private struct KeyDef: Identifiable {
        let id = UUID()
        let title: String
        let key: String
        let code: String
        let keyCode: Int
        var ctrl = false
        var alt = false
        var shift = false
        var primary = false
    }

    private let definitions: [KeyDef] = [
        KeyDef(title: "Esc", key: "Escape", code: "Escape", keyCode: 27),
        KeyDef(title: "Tab", key: "Tab", code: "Tab", keyCode: 9),
        KeyDef(title: "⇧Tab", key: "Tab", code: "Tab", keyCode: 9, shift: true),
        KeyDef(title: "←", key: "ArrowLeft", code: "ArrowLeft", keyCode: 37),
        KeyDef(title: "↑", key: "ArrowUp", code: "ArrowUp", keyCode: 38),
        KeyDef(title: "↓", key: "ArrowDown", code: "ArrowDown", keyCode: 40),
        KeyDef(title: "→", key: "ArrowRight", code: "ArrowRight", keyCode: 39),
        KeyDef(title: "F1", key: "F1", code: "F1", keyCode: 112),
        KeyDef(title: "Quick Open", key: "p", code: "KeyP", keyCode: 80, primary: true),
        KeyDef(title: "Save", key: "s", code: "KeyS", keyCode: 83, primary: true),
        KeyDef(title: "Undo", key: "z", code: "KeyZ", keyCode: 90, primary: true),
        KeyDef(title: "Redo", key: "z", code: "KeyZ", keyCode: 90, shift: true, primary: true),
        KeyDef(title: "Find", key: "f", code: "KeyF", keyCode: 70, primary: true),
        KeyDef(title: "Terminal", key: "`", code: "Backquote", keyCode: 192, ctrl: true),
        KeyDef(title: "Comment", key: "/", code: "Slash", keyCode: 191, primary: true)
    ]

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                modifierButton(title: "Ctrl", active: stickyCtrl) { stickyCtrl.toggle() }
                modifierButton(title: "Alt", active: stickyAlt) { stickyAlt.toggle() }
                ForEach(definitions) { definition in
                    Button(definition.title) {
                        send(definition)
                    } label: {
                        keyCap(definition.title)
                    }
                    .buttonStyle(.plain)
                }
                if let onHide {
                    Button(action: onHide) {
                        Image(systemName: "xmark")
                            .font(.subheadline.weight(.semibold))
                            .frame(minWidth: 44, minHeight: 44)
                            .background(Color.gray.opacity(0.25), in: Capsule())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Hide key bar")
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .frame(maxWidth: .infinity)
        }
        .background(.thinMaterial)
    }

    /// Key-cap styled label with a comfortable tap target.
    private func keyCap(_ title: String) -> some View {
        Text(title)
            .font(.system(.subheadline, design: .rounded).weight(.medium))
            .frame(minWidth: 52, minHeight: 44)
            .padding(.horizontal, 8)
            .background(.quaternary, in: RoundedRectangle(cornerRadius: 10))
    }

    private func modifierButton(title: String, active: Bool,
                                action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .fontWeight(.bold)
                .frame(minWidth: 52, minHeight: 44)
                .padding(.horizontal, 10)
                .background(
                    active ? Color.accentColor.opacity(0.6) : Color.gray.opacity(0.25),
                    in: Capsule()
                )
        }
        .buttonStyle(.plain)
        .accessibilityLabel(title)
    }

    private func send(_ definition: KeyDef) {
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
        // Sticky modifiers apply to the next button only.
        let ctrl = definition.ctrl || stickyCtrl
        let alt = definition.alt || stickyAlt
        controller.sendKey(key: definition.key, code: definition.code,
                           keyCode: definition.keyCode, ctrl: ctrl, alt: alt,
                           shift: definition.shift, primary: definition.primary)
        stickyCtrl = false
        stickyAlt = false
    }
}