import Foundation

func installApp(from source: URL, to destination: URL) throws {
    let files = FileManager.default
    let staging = destination.deletingLastPathComponent()
        .appendingPathComponent(".notes-widget-install-\(UUID().uuidString)")
    try files.createDirectory(at: staging, withIntermediateDirectories: false)
    defer { try? files.removeItem(at: staging) }

    let candidate = staging.appendingPathComponent(destination.lastPathComponent)
    try files.copyItem(at: source, to: candidate)
    let verification = try Process.run(URL(fileURLWithPath: "/usr/bin/codesign"),
                                       arguments: ["--verify", "--strict", candidate.path])
    verification.waitUntilExit()
    guard verification.terminationStatus == 0 else {
        throw CocoaError(.fileWriteUnknown, userInfo: [NSLocalizedDescriptionKey: "App signature verification failed."])
    }

    if files.fileExists(atPath: destination.path) {
        _ = try files.replaceItemAt(destination, withItemAt: candidate, options: .usingNewMetadataOnly)
    } else {
        try files.moveItem(at: candidate, to: destination)
    }
}

guard CommandLine.arguments.count == 3 else {
    FileHandle.standardError.write(Data("Usage: install-app.swift <source.app> <destination.app>\n".utf8))
    exit(2)
}

do {
    try installApp(from: URL(fileURLWithPath: CommandLine.arguments[1]),
                   to: URL(fileURLWithPath: CommandLine.arguments[2]))
} catch {
    FileHandle.standardError.write(Data("Installation failed: \(error.localizedDescription)\n".utf8))
    exit(1)
}
