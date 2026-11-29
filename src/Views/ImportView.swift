import SwiftUI
import UniformTypeIdentifiers

struct ImportView: View {
    let onDismiss: () -> Void
    
    @State private var showFileImporter = false
    @State private var statusText: String?

    var body: some View {
        ZStack {
            Color.xsignBackground.ignoresSafeArea()
            
            VStack(spacing: 24) {
                HStack {
                    Text("Импорт файлов")
                        .font(.system(size: 28, weight: .black))
                        .foregroundColor(.white)
                    
                    Spacer()
                    
                    Button(action: onDismiss) {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: 28))
                            .foregroundColor(.gray)
                    }
                }
                .padding(.horizontal, 24)
                .padding(.top, 20)
                
                VStack(spacing: 16) {
                    Image(systemName: "tray.and.arrow.down.fill")
                        .font(.system(size: 44))
                        .foregroundColor(.red)
                    
                    Text("Добавить .IPA, .P12 или .MOBILEPROVISION")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(.white)
                        .multilineTextAlignment(.center)
                    
                    Text("Файлы будут скопированы в локальную папку XSign.")
                        .font(.system(size: 13))
                        .foregroundColor(.gray)
                        .multilineTextAlignment(.center)
                    
                    Button(action: { showFileImporter = true }) {
                        Text("Выбрать из «Файлов»")
                            .font(.system(size: 16, weight: .bold))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(Color.red)
                            .cornerRadius(14)
                    }
                    .padding(.top, 8)
                }
                .padding(24)
                .modifier(GlassModifier())
                .padding(.horizontal, 20)
                
                if let statusText {
                    Text(statusText)
                        .font(.system(size: 13, weight: .medium))
                        .foregroundColor(.gray)
                        .padding(.horizontal, 24)
                }
                
                Spacer()
            }
        }
        .fileImporter(
            isPresented: $showFileImporter,
            allowedContentTypes: [.item],
            allowsMultipleSelection: true
        ) { result in
            switch result {
            case .success(let urls):
                importFiles(urls)
            case .failure(let error):
                statusText = "Ошибка выбора: \(error.localizedDescription)"
            }
        }
    }
    
            private func importFiles(_ urls: [URL]) {
                var importedCount = 0
                for url in urls {
                    let accessing = url.startAccessingSecurityScopedResource()
                    defer {
                        if accessing { url.stopAccessingSecurityScopedResource() }
                    }
                    
                    let destination = FileService.shared.rootURL.appendingPathComponent(url.lastPathComponent)
                    do {
                        if FileManager.default.fileExists(atPath: destination.path) {
                            try FileManager.default.removeItem(at: destination)
                        }
                        try FileManager.default.copyItem(at: url, to: destination)
                        importedCount += 1
                    } catch {
                        print("❌ Import error: \(error.localizedDescription)")
                        statusText = "Ошибка: \(url.lastPathComponent)"
                    }
                }
                
                if importedCount > 0 {
                    statusText = "✅ Импортировано: \(importedCount)"
                    DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                        self.onDismiss()
                    }
                } else {
                    statusText = "❌ Не удалось импортировать файлы"
                }
            }
}