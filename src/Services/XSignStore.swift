import Foundation
import Combine
import Dispatch

final class XSignStore: ObservableObject {
    static let shared = XSignStore()

    @Published private(set) var files: [URL] = []
    @Published private(set) var currentURL: URL = FileService.shared.rootURL
    @Published var toast: ToastMessage?

    let service = FileService.shared
    private var observer: FileSystemObserver?

    struct ToastMessage: Equatable {
        enum Kind { case success, error, info }
        let kind: Kind
        let text: String
    }

    private init() {
        reload()
        startObserving()
    }

    var isRoot: Bool { currentURL == service.rootURL }
    var isEmpty: Bool { files.isEmpty }

    func reload() {
        do {
            files = try service.listFiles(at: currentURL)
        } catch {
            files = []
        }
    }

    func navigate(into url: URL) {
        currentURL = url
        refreshObservation()
        reload()
    }

    func goUp() {
        guard !isRoot else { return }
        currentURL = currentURL.deletingLastPathComponent()
        refreshObservation()
        reload()
    }

    func delete(_ url: URL) {
        let name = url.lastPathComponent
        do {
            try service.delete(at: url)
            reload()
            showToast(.success, "Удалено: \(name)")
        } catch {
            showToast(.error, "Ошибка: \(error.localizedDescription)")
        }
    }

    func rename(_ url: URL, to newName: String) {
        do {
            try service.rename(at: url, to: newName)
            reload()
            showToast(.success, "Переименовано")
        } catch {
            showToast(.error, error.localizedDescription)
        }
    }

    @discardableResult
    func importFiles(_ urls: [URL]) -> Int {
        var ok = 0
        for url in urls {
            let scoped = url.startAccessingSecurityScopedResource()
            do {
                _ = try service.importFile(from: url, into: currentURL)
                ok += 1
            } catch {
                if scoped { url.stopAccessingSecurityScopedResource() }
                showToast(.error, "Не удалось: \(url.lastPathComponent)")
                continue
            }
            if scoped { url.stopAccessingSecurityScopedResource() }
        }
        reload()
        if ok > 0 {
            showToast(.success, "Импортировано: \(ok)")
        }
        return ok
    }

    func showToast(_ kind: ToastMessage.Kind, _ text: String) {
        toast = ToastMessage(kind: kind, text: text)
    }

    // MARK: - Live directory watching

    private func startObserving() {
        stopObserving()
        let fd = open(currentURL.path, O_EVTONLY)
        guard fd >= 0 else { return }
        let source = DispatchSource.makeFileSystemObjectSource(
            fileDescriptor: fd,
            eventMask: [.write, .rename, .delete],
            queue: .main
        )
        source.setEventHandler { [weak self] in
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) { [weak self] in
                self?.reload()
            }
        }
        source.setCancelHandler { }
        source.resume()
        observer = FileSystemObserver(source: source, fd: fd)
    }

    private func stopObserving() {
        if let observer {
            observer.source.cancel()
            close(observer.fd)
            self.observer = nil
        }
    }

    func refreshObservation() {
        stopObserving()
        startObserving()
    }
}

final class FileSystemObserver {
    let source: DispatchSourceFileSystemObject
    let fd: Int32
    init(source: DispatchSourceFileSystemObject, fd: Int32) {
        self.source = source
        self.fd = fd
    }
}
