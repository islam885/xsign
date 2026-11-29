import Foundation

final class FileService {
    static let shared = FileService()

    var rootURL: URL {
        let dir = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("XSign", isDirectory: true)
        if !FileManager.default.fileExists(atPath: dir.path) {
            try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        }
        return dir
    }

    func listFiles(at url: URL? = nil) throws -> [URL] {
        let target = url ?? rootURL
        var isDir: ObjCBool = false
        guard FileManager.default.fileExists(atPath: target.path, isDirectory: &isDir), isDir.boolValue else {
            return []
        }
        let urls = try FileManager.default.contentsOfDirectory(
            at: target,
            includingPropertiesForKeys: [.isDirectoryKey, .fileSizeKey, .contentModificationDateKey]
        )
        let folders = urls.filter { isDirectory($0) }.sorted { $0.lastPathComponent.localizedCaseInsensitiveCompare($1.lastPathComponent) == .orderedAscending }
        let files = urls.filter { !isDirectory($0) }.sorted { $0.lastPathComponent.localizedCaseInsensitiveCompare($1.lastPathComponent) == .orderedAscending }
        return folders + files
    }

    func isDirectory(_ url: URL) -> Bool {
        var isDir: ObjCBool = false
        return FileManager.default.fileExists(atPath: url.path, isDirectory: &isDir) && isDir.boolValue
    }

    func delete(at url: URL) throws {
        try FileManager.default.removeItem(at: url)
    }

    func rename(at url: URL, to newName: String) throws {
        let cleaned = newName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !cleaned.isEmpty else { throw CocoaError(.fileWriteInvalidFileName) }
        let destination = url.deletingLastPathComponent().appendingPathComponent(cleaned)
        if FileManager.default.fileExists(atPath: destination.path) {
            throw CocoaError(.fileWriteFileExists)
        }
        try FileManager.default.moveItem(at: url, to: destination)
    }

    @discardableResult
    func importFile(from sourceURL: URL, into targetURL: URL? = nil) throws -> URL {
        let target = targetURL ?? rootURL
        let destination = target.appendingPathComponent(sourceURL.lastPathComponent)
        if FileManager.default.fileExists(atPath: destination.path) {
            try FileManager.default.removeItem(at: destination)
        }
        try FileManager.default.copyItem(at: sourceURL, to: destination)
        return destination
    }

    func fileSize(_ url: URL) -> Int64 {
        (try? FileManager.default.attributesOfItem(atPath: url.path))?[.size] as? Int64 ?? 0
    }

    func formatSize(_ bytes: Int64) -> String {
        let mb = Double(bytes) / 1_048_576.0
        if mb >= 1024 {
            return String(format: "%.2f GB", mb / 1024)
        }
        if mb >= 1 {
            return String(format: "%.1f MB", mb)
        }
        let kb = Double(bytes) / 1024
        if kb >= 1 {
            return String(format: "%.0f KB", kb)
        }
        return "\(bytes) B"
    }
}

extension URL: Identifiable {
    public var id: String { absoluteString }
}

enum FileType {
    case ipa
    case certificate
    case other
    case folder

    init(url: URL, isDirectory: Bool) {
        if isDirectory { self = .folder; return }
        let ext = url.pathExtension.lowercased()
        switch ext {
        case "ipa", "app":
            self = .ipa
        case "p12", "p12bundle", "cer", "crt", "mobileprovision", "provisionprofile":
            self = .certificate
        default:
            self = .other
        }
    }

    var systemImage: String {
        switch self {
        case .ipa: return "shippingbox.fill"
        case .certificate: return "checkmark.seal.fill"
        case .folder: return "folder.fill"
        case .other: return "doc.fill"
        }
    }

    var label: String {
        switch self {
        case .ipa: return "IPA"
        case .certificate: return "CERT"
        case .folder: return "FOLDER"
        case .other: return "FILE"
        }
    }
}
