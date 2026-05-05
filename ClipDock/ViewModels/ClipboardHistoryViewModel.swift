import AppKit
import ClipDockModels
import ClipDockServices
import ClipDockUtilities
import Combine
import Foundation

public final class ClipboardHistoryViewModel: ObservableObject {
    @Published public private(set) var items: [ClipboardItem] = []
    @Published public var searchText = ""
    @Published public var isTrackingPaused = false {
        didSet {
            isTrackingPaused ? monitor.stopMonitoring() : monitor.startMonitoring()
        }
    }

    public let maxHistoryCount = 100

    private let monitor: ClipboardMonitor
    private let pasteboard: NSPasteboard
    private let storageKey = "ClipDock.clipboardItems"
    private var suppressNextContent: String?

    public init(
        monitor: ClipboardMonitor = ClipboardMonitor(),
        pasteboard: NSPasteboard = .general
    ) {
        self.monitor = monitor
        self.pasteboard = pasteboard
        loadItems()

        monitor.onNewText = { [weak self] text in
            DispatchQueue.main.async {
                self?.addNewItem(text)
            }
        }

        monitor.startMonitoring()
    }

    public var filteredItems: [ClipboardItem] {
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !query.isEmpty else { return items }

        return items.filter { item in
            item.content.localizedCaseInsensitiveContains(query)
        }
    }

    public func addNewItem(_ content: String) {
        let trimmedContent = content.trimmingCharacters(in: .whitespacesAndNewlines)

        guard !SensitiveContentDetector.shouldSkip(trimmedContent) else { return }

        if suppressNextContent == trimmedContent {
            suppressNextContent = nil
            return
        }

        guard items.first?.content != trimmedContent else { return }

        items.insert(ClipboardItem(content: trimmedContent), at: 0)

        if items.count > maxHistoryCount {
            items.removeLast(items.count - maxHistoryCount)
        }

        saveItems()
    }

    public func delete(_ item: ClipboardItem) {
        items.removeAll { $0.id == item.id }
        saveItems()
    }

    public func clearAll() {
        items.removeAll()
        saveItems()
    }

    public func copyBack(_ item: ClipboardItem) {
        suppressNextContent = item.content
        pasteboard.clearContents()
        pasteboard.setString(item.content, forType: .string)
    }

    private func loadItems() {
        guard let data = UserDefaults.standard.data(forKey: storageKey) else { return }

        do {
            items = try JSONDecoder().decode([ClipboardItem].self, from: data)
        } catch {
            items = []
        }
    }

    private func saveItems() {
        do {
            let data = try JSONEncoder().encode(items)
            UserDefaults.standard.set(data, forKey: storageKey)
        } catch {
            UserDefaults.standard.removeObject(forKey: storageKey)
        }
    }
}
