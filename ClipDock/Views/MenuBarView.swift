import AppKit
import ClipDockViewModels
import SwiftUI

public struct MenuBarView: View {
    @ObservedObject var viewModel: ClipboardHistoryViewModel

    public init(viewModel: ClipboardHistoryViewModel) {
        self.viewModel = viewModel
    }

    public var body: some View {
        VStack(spacing: 0) {
            ClipboardHistoryView(viewModel: viewModel)

            Divider()

            MenuBarFooter(
                isPaused: viewModel.isTrackingPaused,
                isClearDisabled: viewModel.items.isEmpty,
                onToggleTracking: { viewModel.isTrackingPaused.toggle() },
                onSettings: openSettings,
                onClear: viewModel.clearAll
            )
        }
        .frame(width: 420, height: 580)
    }

    private func openSettings() {
        NSApp.sendAction(Selector(("showSettingsWindow:")), to: nil, from: nil)
        NSApp.activate(ignoringOtherApps: true)
    }
}

private struct MenuBarFooter: View {
    let isPaused: Bool
    let isClearDisabled: Bool
    let onToggleTracking: () -> Void
    let onSettings: () -> Void
    let onClear: () -> Void

    private var trackingTitle: String {
        isPaused ? "Resume Tracking" : "Pause Tracking"
    }

    private var trackingImageName: String {
        isPaused ? "play.fill" : "pause.fill"
    }

    var body: some View {
        HStack(spacing: 10) {
            Button(action: onToggleTracking) {
                Label(trackingTitle, systemImage: trackingImageName)
            }
            .buttonStyle(.borderless)

            Spacer()

            Button(action: onSettings) {
                Label("Settings", systemImage: "gearshape")
            }
            .buttonStyle(.borderless)

            Button(role: .destructive, action: onClear) {
                Label("Clear All", systemImage: "trash")
            }
            .buttonStyle(.borderless)
            .disabled(isClearDisabled)
        }
        .padding(12)
    }
}
