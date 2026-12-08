// Renders the app icon (a Notes-style sheet with the floating format bar) and writes an .icns.
// Usage: swift scripts/make-icon.swift <output.icns>
import AppKit

let canvas: CGFloat = 1024

func render(size: Int) -> NSBitmapImageRep {
    let bitmap = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: size, pixelsHigh: size,
                                  bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false,
                                  colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
    NSGraphicsContext.saveGraphicsState()
    defer { NSGraphicsContext.restoreGraphicsState() }
    NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: bitmap)!

    let s = CGFloat(size) / canvas   // scale from the 1024 design grid
    NSGraphicsContext.current?.imageInterpolation = .high

    // macOS icon grid: the squircle occupies 824 of 1024 with transparent margins.
    let squircle = NSRect(x: 100 * s, y: 100 * s, width: 824 * s, height: 824 * s)
    let shape = NSBezierPath(roundedRect: squircle, xRadius: 184 * s, yRadius: 184 * s)

    // Paper
    NSGradient(starting: NSColor(calibratedRed: 1, green: 0.995, blue: 0.975, alpha: 1),
               ending: NSColor(calibratedRed: 0.965, green: 0.955, blue: 0.93, alpha: 1))!
        .draw(in: shape, angle: -90)

    NSGraphicsContext.saveGraphicsState()
    shape.addClip()

    // Notes-style yellow header band
    let band = NSRect(x: squircle.minX, y: squircle.maxY - 190 * s, width: squircle.width, height: 190 * s)
    NSGradient(starting: NSColor(calibratedRed: 1, green: 0.84, blue: 0.24, alpha: 1),
               ending: NSColor(calibratedRed: 1, green: 0.76, blue: 0.14, alpha: 1))!
        .draw(in: band, angle: -90)

    // Ruled lines
    NSColor(calibratedWhite: 0, alpha: 0.08).setStroke()
    for i in 0..<5 {
        let y = squircle.minY + (120 + CGFloat(i) * 108) * s
        let line = NSBezierPath()
        line.move(to: NSPoint(x: squircle.minX + 90 * s, y: y))
        line.line(to: NSPoint(x: squircle.maxX - 90 * s, y: y))
        line.lineWidth = 6 * s
        line.stroke()
    }

    // Floating format bar with shadow
    let bar = NSRect(x: squircle.minX + 112 * s, y: squircle.minY + 300 * s, width: 600 * s, height: 190 * s)
    let barPath = NSBezierPath(roundedRect: bar, xRadius: 48 * s, yRadius: 48 * s)
    let shadow = NSShadow()
    shadow.shadowColor = NSColor(calibratedWhite: 0, alpha: 0.28)
    shadow.shadowBlurRadius = 40 * s
    shadow.shadowOffset = NSSize(width: 0, height: -18 * s)
    NSGraphicsContext.saveGraphicsState()
    shadow.set()
    NSColor.white.setFill()
    barPath.fill()
    NSGraphicsContext.restoreGraphicsState()
    NSColor(calibratedWhite: 0, alpha: 0.10).setStroke()
    barPath.lineWidth = 3 * s
    barPath.stroke()

    // B I U glyphs
    let ink = NSColor(calibratedWhite: 0.13, alpha: 1)
    let glyphs: [(String, NSFont, [NSAttributedString.Key: Any])] = [
        ("B", NSFont.systemFont(ofSize: 120 * s, weight: .heavy), [:]),
        ("I", NSFont(name: "Georgia-BoldItalic", size: 124 * s) ?? NSFont.systemFont(ofSize: 120 * s, weight: .semibold), [:]),
        ("U", NSFont.systemFont(ofSize: 120 * s, weight: .semibold), [.underlineStyle: NSUnderlineStyle.single.rawValue]),
    ]
    let slot = bar.width / CGFloat(glyphs.count)
    for (i, (text, font, extra)) in glyphs.enumerated() {
        var attrs: [NSAttributedString.Key: Any] = [.font: font, .foregroundColor: ink]
        attrs.merge(extra) { $1 }
        let str = NSAttributedString(string: text, attributes: attrs)
        let size = str.size()
        let x = bar.minX + slot * CGFloat(i) + (slot - size.width) / 2
        let y = bar.midY - size.height / 2 + 6 * s
        str.draw(at: NSPoint(x: x, y: y))
    }
    NSGraphicsContext.restoreGraphicsState()
    return bitmap
}

func makeIcon(at output: URL) throws -> Int32 {
    let files = FileManager.default
    let workspace = files.temporaryDirectory.appendingPathComponent("notes-widget-\(UUID().uuidString)")
    let iconset = workspace.appendingPathComponent("NotesWidget.iconset")
    try files.createDirectory(at: iconset, withIntermediateDirectories: true)
    defer { try? files.removeItem(at: workspace) }
    try files.createDirectory(at: output.deletingLastPathComponent(), withIntermediateDirectories: true)

    for base in [16, 32, 128, 256, 512] {
        try render(size: base).representation(using: .png, properties: [:])!
            .write(to: iconset.appendingPathComponent("icon_\(base)x\(base).png"))
        try render(size: base * 2).representation(using: .png, properties: [:])!
            .write(to: iconset.appendingPathComponent("icon_\(base)x\(base)@2x.png"))
    }

    let task = try Process.run(URL(fileURLWithPath: "/usr/bin/iconutil"),
                               arguments: ["-c", "icns", iconset.path, "-o", output.path])
    task.waitUntilExit()
    return task.terminationStatus
}

let output = CommandLine.arguments.dropFirst().first ?? "build/AppIcon.icns"
let status = try makeIcon(at: URL(fileURLWithPath: output))
if status == 0 { print("Wrote \(output)") }
exit(status)
