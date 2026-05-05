import ClipDockModels
import ClipDockViewModels
import SwiftUI

public struct ClipboardHistoryView: View {
    @ObservedObject var viewModel: ClipboardHistoryViewModel

    public init(viewModel: ClipboardHistoryViewModel) {
        self.viewModel = viewModel
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            ClipboardHistoryHeader(isPaused: viewModel.isTrackingPaused)

            TextField("Search clipboard history", text: $viewModel.searchText)
                .textFieldStyle(.roundedBorder)

            if viewModel.filteredItems.isEmpty {
                EmptyHistoryView(
                    title: viewModel.searchText.isEmpty ? "No Clipboard Items" : "No Matches",
                    message: viewModel.searchText.isEmpty ? "Copied text will appear here." : "Try a different search."
                )
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                ScrollView {
                    LazyVStack(spacing: 8) {
                        ForEach(viewModel.filteredItems) { item in
                            ClipboardItemRow(
                                item: item,
                                onCopy: { viewModel.copyBack(item) },
                                onDelete: { viewModel.delete(item) }
                            )
                        }
                    }
                    .padding(.vertical, 2)
                }
            }
        }
        .padding(14)
    }
}

private struct ClipboardHistoryHeader: View {
    let isPaused: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text("ClipDock")
                    .font(.headline)

                Spacer()

                Label(
                    isPaused ? "Paused" : "Tracking",
                    systemImage: isPaused ? "pause.circle" : "checkmark.circle"
                )
                .font(.caption)
                .foregroundStyle(isPaused ? .secondary : .green)
            }

            Text("Clipboard history is stored locally on this Mac.")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
    }
}

private struct EmptyHistoryView: View {
    let title: String
    let message: String

    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: "doc.on.clipboard")
                .font(.largeTitle)
                .foregroundStyle(.secondary)

            Text(title)
                .font(.headline)

            Text(message)
                .font(.callout)
                .foregroundStyle(.secondary)
        }
        .multilineTextAlignment(.center)
    }
}

private struct ClipboardItemRow: View {
    let item: ClipboardItem
    let onCopy: () -> Void
    let onDelete: () -> Void

    var body: some View {
        HStack(alignment: .top, spacing: 10) {
            Button(action: onCopy) {
                VStack(alignment: .leading, spacing: 6) {
                    Text(item.content)
                        .font(.body)
                        .foregroundStyle(.primary)
                        .lineLimit(3)
                        .multilineTextAlignment(.leading)
                        .frame(maxWidth: .infinity, alignment: .leading)

                    Text(item.createdAt, style: .relative)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            .buttonStyle(.plain)

            Button(action: onCopy) {
                Image(systemName: "doc.on.doc")
            }
            .help("Copy")
            .buttonStyle(.borderless)

            Button(role: .destructive, action: onDelete) {
                Image(systemName: "trash")
            }
            .help("Delete")
            .buttonStyle(.borderless)
        }
        .padding(10)
        .background(.quaternary.opacity(0.45), in: RoundedRectangle(cornerRadius: 8))
    }
}
