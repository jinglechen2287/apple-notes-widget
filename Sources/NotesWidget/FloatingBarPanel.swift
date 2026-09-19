import AppKit
import NotesWidgetCore

/// Borderless, non-activating panel that hosts the format bar. Never takes focus, so Notes keeps its selection.
final class FloatingBarPanel: NSPanel {
    let barView = FormatBarView(frame: .zero)

    static let gap: CGFloat = 6

    init() {
        super.init(
            contentRect: NSRect(x: 0, y: 0, width: 320, height: 36),
            styleMask: [.borderless, .nonactivatingPanel],
            backing: .buffered,
            defer: false
        )
        isFloatingPanel = true
        level = .floating
        hidesOnDeactivate = false
        isOpaque = false
        backgroundColor = .clear
        hasShadow = true
        isMovableByWindowBackground = false
        becomesKeyOnlyIfNeeded = true
        animationBehavior = .none
        collectionBehavior = [.canJoinAllSpaces, .transient, .ignoresCycle, .fullScreenAuxiliary]

        contentView = barView
        barView.layoutSubtreeIfNeeded()
        setContentSize(barView.fittingSize)
    }

    override var canBecomeKey: Bool { false }
    override var canBecomeMain: Bool { false }

    /// Positions the panel relative to an AppKit-space selection rect and fades it in.
    func show(near selection: CGRect) {
        let screen = NSScreen.screens.first { $0.frame.intersects(selection) } ?? NSScreen.main
        guard let visible = screen?.visibleFrame else { return }
        let size = barView.fittingSize
        let placement = BarPlacement.frame(barSize: size, selection: selection, visibleScreen: visible, gap: Self.gap)
        setFrame(placement.frame, display: true)

        guard !isVisible else { return }
        let reduceMotion = NSWorkspace.shared.accessibilityDisplayShouldReduceMotion
        alphaValue = reduceMotion ? 1 : 0
        orderFrontRegardless()
        guard !reduceMotion else { return }
        NSAnimationContext.runAnimationGroup { context in
            context.duration = 0.12
            animator().alphaValue = 1
        }
    }

    func hide() {
        guard isVisible else { return }
        orderOut(nil)
        alphaValue = 1
    }
}
