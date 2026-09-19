import AppKit

/// Borderless button that draws a subtle rounded fill under the cursor and a stronger one while pressed,
/// matching the hover style of the buttons in Notes' Format popover.
final class HoverButton: NSButton {
    private var isHovered = false {
        didSet { needsDisplay = true }
    }
    private var trackingArea: NSTrackingArea?

    private static let cornerRadius: CGFloat = 6
    private static let hoverAlpha: CGFloat = 0.08
    private static let pressedAlpha: CGFloat = 0.16

    /// NSButton pads its alignment rect per symbol baseline, which makes the real frame (and the hover fill)
    /// vary in height between glyphs. Zero it so the layout constraint is the actual frame.
    override var alignmentRectInsets: NSEdgeInsets { NSEdgeInsets() }

    override func updateTrackingAreas() {
        super.updateTrackingAreas()
        if let trackingArea { removeTrackingArea(trackingArea) }
        let area = NSTrackingArea(
            rect: bounds,
            options: [.mouseEnteredAndExited, .activeAlways, .inVisibleRect],
            owner: self,
            userInfo: nil
        )
        addTrackingArea(area)
        trackingArea = area
    }

    override func mouseEntered(with event: NSEvent) { isHovered = true }
    override func mouseExited(with event: NSEvent) { isHovered = false }

    override func draw(_ dirtyRect: NSRect) {
        if isHighlighted || isHovered {
            let alpha = isHighlighted ? Self.pressedAlpha : Self.hoverAlpha
            NSColor.labelColor.withAlphaComponent(alpha).setFill()
            NSBezierPath(roundedRect: bounds, xRadius: Self.cornerRadius, yRadius: Self.cornerRadius).fill()
        }
        super.draw(dirtyRect)
    }
}
