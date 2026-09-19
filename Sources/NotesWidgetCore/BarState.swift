import CoreGraphics
import Foundation

/// What the selection reader saw on one poll. Bounds are AppKit screen coordinates.
public struct SelectionSnapshot: Equatable {
    public let length: Int
    public let bounds: CGRect?

    public init(length: Int, bounds: CGRect?) {
        self.length = length
        self.bounds = bounds
    }

    /// Bounds compared at integer precision so layout jitter doesn't count as a change.
    public static func == (lhs: SelectionSnapshot, rhs: SelectionSnapshot) -> Bool {
        lhs.length == rhs.length && lhs.bounds.map(rounded) == rhs.bounds.map(rounded)
    }

    private static func rounded(_ rect: CGRect) -> CGRect {
        CGRect(x: rect.minX.rounded(), y: rect.minY.rounded(), width: rect.width.rounded(), height: rect.height.rounded())
    }
}

public enum BarDecision: Equatable {
    case hide
    case show(CGRect)
}

/// Decides, on every poll, whether the bar should be visible and where.
public enum BarState {
    public static func decide(
        enabled: Bool,
        notesFrontmost: Bool,
        mouseButtonDown: Bool,
        selection: SelectionSnapshot?
    ) -> BarDecision {
        guard enabled, notesFrontmost, !mouseButtonDown, let selection, let bounds = selection.bounds else { return .hide }
        guard BarVisibility.shouldShow(notesFrontmost: true, selectionLength: selection.length, enabled: true, hasBounds: true) else {
            return .hide
        }
        return .show(bounds)
    }
}
