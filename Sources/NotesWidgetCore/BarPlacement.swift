import Foundation
import CoreGraphics

/// Computes where the floating bar goes relative to the selection. All rects are AppKit (bottom-left origin).
public enum BarPlacement {
    public enum Edge { case above, below }

    public struct Result: Equatable {
        public let frame: CGRect
        public let edge: Edge
    }

    /// Minimum distance from the visible screen edges.
    public static let screenMargin: CGFloat = 8

    public static func frame(barSize: CGSize, selection: CGRect, visibleScreen: CGRect, gap: CGFloat) -> Result {
        let fitsAbove = selection.maxY + gap + barSize.height <= visibleScreen.maxY - screenMargin
        let edge: Edge = fitsAbove ? .above : .below
        let proposedY = fitsAbove ? selection.maxY + gap : selection.minY - gap - barSize.height
        let minY = visibleScreen.minY + screenMargin
        let maxY = visibleScreen.maxY - screenMargin - barSize.height
        let y = min(max(proposedY, minY), maxY)

        let minX = visibleScreen.minX + screenMargin
        let maxX = visibleScreen.maxX - screenMargin - barSize.width
        let x = min(max(selection.midX - barSize.width / 2, minX), maxX)

        return Result(frame: CGRect(x: x, y: y, width: barSize.width, height: barSize.height), edge: edge)
    }
}
