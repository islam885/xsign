import Foundation

class FileService {
    static let shared = FileService()
    
    var rootURL: URL {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0].appendingPathComponent("XSign")
    }
    
    init() {
        createRootDirectory()
    }
    
    private func createRootDirectory() {
        if !FileManager.default.fileExists(atPath: rootURL.path) {
            try? FileManager.default.createDirectory(at: rootURL, withIntermediateDirectories: true)
        }
    }
    
    func listFiles(at url: URL? = nil) throws -> [URL] {
        let targetURL = url ?? rootURL
        return try FileManager.default.contentsOfDirectory(at: targetURL, includingPropertiesForKeys: [.isDirectoryKey, .fileSizeKey])
    }
    
    func deleteFile(at url: URL) throws {
        try FileManager.default.removeItem(at: url)
    }
    
    func renameFile(at url: URL, to newName: String) throws {
        let destinationURL = url.deletingLastPathComponent().appendingPathComponent(newName)
        try FileManager.default.moveItem(at: url, to: destinationURL)
    }
    
    func importFile(from sourceURL: URL) throws -> URL {
        let destinationURL = rootURL.appendingPathComponent(sourceURL.lastPathComponent)
        if FileManager.default.fileExists(atPath: destinationURL.path) {
            try FileManager.default.removeItem(at: destinationURL)
        }
        try FileManager.default.copyItem(at: sourceURL, to: destinationURL)
        return destinationURL
    }
}
