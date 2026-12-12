import SwiftUI
import UniformTypeIdentifiers

struct ImportedItem: Identifiable, Codable {
    var id = UUID()
    var name: String
    var kind: String
    var date: Date
    var relativePath: String
}

@MainActor
final class NoxisStore: ObservableObject {
    @Published var items: [ImportedItem] = []
    @Published var darkMode = true
    @Published var accentName = "Violet"
    @Published var status = "Готово"

    var accent: Color {
        switch accentName {
        case "Blue": return .blue
        case "Mint": return .mint
        case "Orange": return .orange
        case "Pink": return .pink
        default: return Color(red: 0.62, green: 0.42, blue: 1.0)
        }
    }

    let root = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
    var importsURL: URL { root.appendingPathComponent("Imports", isDirectory: true) }
    var logURL: URL { root.appendingPathComponent("hotdog_wallet.log") }

    init() {
        try? FileManager.default.createDirectory(at: importsURL, withIntermediateDirectories: true)
        loadIndex()
        log("Noxis launched")
    }

    func importFile(_ source: URL) throws {
        let allowed = ["passthm", "tendies", "zip", "plist", "png", "jpg", "jpeg", "heic"]
        guard allowed.contains(source.pathExtension.lowercased()) else {
            throw NSError(domain: "Noxis", code: 1, userInfo: [NSLocalizedDescriptionKey: "Этот тип файла не поддерживается"])
        }
        let access = source.startAccessingSecurityScopedResource()
        defer { if access { source.stopAccessingSecurityScopedResource() } }

        let destination = uniqueDestination(for: source.lastPathComponent)
        try FileManager.default.copyItem(at: source, to: destination)

        let item = ImportedItem(name: destination.lastPathComponent,
                                kind: destination.pathExtension.uppercased(),
                                date: Date(),
                                relativePath: destination.lastPathComponent)
        items.insert(item, at: 0)
        saveIndex()
        status = "Импортировано: \(item.name)"
        log("Imported \(item.name)")
    }

    func fileURL(for item: ImportedItem) -> URL {
        importsURL.appendingPathComponent(item.relativePath)
    }

    func delete(_ item: ImportedItem) {
        try? FileManager.default.removeItem(at: fileURL(for: item))
        items.removeAll { $0.id == item.id }
        saveIndex()
        log("Deleted \(item.name)")
    }

    func readPlist(_ item: ImportedItem) -> String {
        do {
            let data = try Data(contentsOf: fileURL(for: item))
            let object = try PropertyListSerialization.propertyList(from: data, options: [], format: nil)
            return String(describing: object)
        } catch {
            return "Файл не является читаемым plist или имеет другой формат.\n\n\(error.localizedDescription)"
        }
    }

    func log(_ message: String) {
        let line = "[\(ISO8601DateFormatter().string(from: Date()))] \(message)\n"
        if let data = line.data(using: .utf8) {
            if FileManager.default.fileExists(atPath: logURL.path),
               let handle = try? FileHandle(forWritingTo: logURL) {
                try? handle.seekToEnd()
                try? handle.write(contentsOf: data)
                try? handle.close()
            } else {
                try? data.write(to: logURL)
            }
        }
    }

    func readLog() -> String {
        (try? String(contentsOf: logURL, encoding: .utf8)) ?? "Лог пока пуст."
    }

    private func uniqueDestination(for name: String) -> URL {
        let base = URL(fileURLWithPath: name)
        var candidate = importsURL.appendingPathComponent(name)
        var index = 1
        while FileManager.default.fileExists(atPath: candidate.path) {
            candidate = importsURL.appendingPathComponent("\(base.deletingPathExtension().lastPathComponent)-\(index).\(base.pathExtension)")
            index += 1
        }
        return candidate
    }

    private func indexURL() -> URL { root.appendingPathComponent("noxis-index.json") }

    private func loadIndex() {
        guard let data = try? Data(contentsOf: indexURL()),
              let decoded = try? JSONDecoder().decode([ImportedItem].self, from: data) else { return }
        items = decoded.filter { FileManager.default.fileExists(atPath: fileURL(for: $0).path) }
    }

    private func saveIndex() {
        guard let data = try? JSONEncoder().encode(items) else { return }
        try? data.write(to: indexURL(), options: .atomic)
    }
}
