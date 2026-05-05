// swift-tools-version: 5.9

import PackageDescription

let package = Package(
    name: "ClipDock",
    platforms: [
        .macOS(.v13)
    ],
    products: [
        .executable(name: "ClipDock", targets: ["ClipDock"])
    ],
    targets: [
        .target(
            name: "ClipDockModels",
            path: ".",
            sources: ["ClipDock/Models/ClipboardItem.swift"]
        ),
        .target(
            name: "ClipDockUtilities",
            path: ".",
            sources: ["ClipDock/Utilities/SensitiveContentDetector.swift"]
        ),
        .target(
            name: "ClipDockServices",
            path: ".",
            sources: ["ClipDock/Services/ClipboardMonitor.swift"]
        ),
        .target(
            name: "ClipDockViewModels",
            dependencies: [
                "ClipDockModels",
                "ClipDockServices",
                "ClipDockUtilities"
            ],
            path: ".",
            sources: ["ClipDock/ViewModels/ClipboardHistoryViewModel.swift"]
        ),
        .target(
            name: "ClipDockViews",
            dependencies: [
                "ClipDockModels",
                "ClipDockViewModels"
            ],
            path: ".",
            sources: [
                "ClipDock/Views/MenuBarView.swift",
                "ClipDock/Views/ClipboardHistoryView.swift",
                "ClipDock/Views/SettingsView.swift"
            ]
        ),
        .executableTarget(
            name: "ClipDock",
            dependencies: [
                "ClipDockViewModels",
                "ClipDockViews"
            ],
            path: "ClipDock",
            sources: ["App/ClipDockApp.swift"],
            resources: [
                .process("Resources")
            ]
        )
    ]
)
