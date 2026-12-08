// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "NotesWidget",
    platforms: [.macOS(.v14)],
    products: [
        .executable(name: "NotesWidget", targets: ["NotesWidget"]),
        .library(name: "NotesWidgetCore", targets: ["NotesWidgetCore"]),
    ],
    targets: [
        .target(name: "NotesWidgetCore"),
        .executableTarget(
            name: "NotesWidget",
            dependencies: ["NotesWidgetCore"],
            linkerSettings: [
                .linkedFramework("AppKit"),
                .linkedFramework("ApplicationServices"),
                .linkedFramework("ServiceManagement"),
            ]
        ),
        .testTarget(name: "NotesWidgetCoreTests", dependencies: ["NotesWidgetCore"]),
        .testTarget(name: "NotesWidgetTests", dependencies: ["NotesWidget"]),
    ]
)
