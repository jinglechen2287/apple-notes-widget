import Foundation

public enum BarVisibility {
    public static func shouldShow(notesFrontmost: Bool, selectionLength: Int, enabled: Bool, hasBounds: Bool) -> Bool {
        enabled && notesFrontmost && selectionLength > 0 && hasBounds
    }
}
