import ClipDockViewModels
import ClipDockViews
import SwiftUI

@main
struct ClipDockApp: App {
    @StateObject private var viewModel = ClipboardHistoryViewModel()

    var body: some Scene {
        MenuBarExtra("ClipDock", systemImage: "doc.on.clipboard") {
            MenuBarView(viewModel: viewModel)
        }
        .menuBarExtraStyle(.window)

        Settings {
            SettingsView(maxHistoryCount: viewModel.maxHistoryCount)
        }
    }
}
