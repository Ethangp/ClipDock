import SwiftUI

public struct SettingsView: View {
    let maxHistoryCount: Int

    public init(maxHistoryCount: Int) {
        self.maxHistoryCount = maxHistoryCount
    }

    public var body: some View {
        Form {
            Section("Privacy") {
                Text("ClipDock stores clipboard history locally on this Mac. No clipboard content is sent to a server.")
                    .foregroundStyle(.secondary)
            }

            Section("History") {
                LabeledContent("Maximum items", value: "\(maxHistoryCount)")
            }

            Section("Future") {
                Text("App exclusions can be added here later.")
                    .foregroundStyle(.secondary)
            }
        }
        .formStyle(.grouped)
        .padding()
        .frame(width: 420)
    }
}
