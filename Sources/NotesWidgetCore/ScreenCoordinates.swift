import Foundation
import CoreGraphics

/// Accessibility reports rects with the origin at the top-left of the primary display; AppKit uses bottom-left.
public enum ScreenCoordinates {
    public static func appKitRect(fromAXRect rect: CGRect, primaryScreenHeight: CGFloat) -> CGRect {
        CGRect(x: rect.minX, y: primaryScreenHeight - rect.maxY, width: rect.width, height: rect.height)
    }

    public static func axRect(fromAppKitRect rect: CGRect, primaryScreenHeight: CGFloat) -> CGRect {
        CGRect(x: rect.minX, y: primaryScreenHeight - rect.maxY, width: rect.width, height: rect.height)
    }
}
