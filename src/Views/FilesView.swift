import SwiftUI

struct FilesView: View {
    @State private var files: [URL] = []
    @State private var currentURL: URL = FileService.shared.rootURL
    @State private var showingImport = false
    @State private var selectedFile: URL?
    @State private var showingSignModal = false

    var body: some View {
        ZStack {
            Color.xsignBackground.ignoresSafeArea()
            
            VStack(spacing: 20) {
                headerView
                
                ScrollView {
                    LazyVStack(spacing: 12) {
                        ForEach(files, id: \.self) { file in
                            FileRow(file: file)
                                .onTapGesture {
                                    if isDirectory(file) {
                                        currentURL = file
                                        loadFiles()
                                    } else if file.pathExtension.lowercased() == "ipa" {
                                        selectedFile = file
                                        showingSignModal = true
                                    }
                                }
                                .onLongPressGesture {
                                    selectedFile = file
                                }
                        }
                    }
                    .padding(.horizontal, 20)
                }
                
                Spacer()
            }
            .padding(.top, 60)
        }
        .sheet(isPresented: $showingImport) {
            ImportView { showingImport = false }
        }
        .fullScreenCover(isPresented: $showingSignModal) {
            if let file = selectedFile {
                SignModalView(ipaFile: file) { showingSignModal = false }
            }
        }
        .onAppear(perform: loadFiles)
    }
    
    var headerView: some View {
        HStack {
            VStack(alignment: .leading) {
                Text("XSign")
                    .font(.system(size: 32, weight: .black))
                    .foregroundColor(.white)
                
                HStack {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 14))
                    Text(currentURL.lastPathComponent == "XSign" ? "Root" : currentURL.lastPathComponent)
                }
                .foregroundColor(.gray)
                .onTapGesture {
                    if currentURL != FileService.shared.rootURL {
                        currentURL = currentURL.deletingLastPathComponent()
                        loadFiles()
                    }
                }
            }
            Spacer()
            Button(action: { showingImport = true }) {
                Image(systemName: "plus.circle.fill")
                    .font(.system(size: 32))
                    .foregroundColor(.white)
            }
        }
        .padding(.horizontal, 24)
    }
    
    func loadFiles() {
        do {
            files = try FileService.shared.listFiles(at: currentURL)
        } catch {
            print("Error loading files: \(error)")
        }
    }
    
    func isDirectory(_ url: URL) -> Bool {
        var isDir: ObjCBool = false
        return FileManager.default.fileExists(atPath: url.path, isDirectory: &isDir) && isDir.boolValue
    }
}

struct FileRow: View {
    let file: URL
    
    var body: some View {
        HStack {
            Image(systemName: isDirectory ? "folder.fill" : (file.pathExtension.lowercased() == "ipa" ? "shippingbox.fill" : "doc.fill"))
                .foregroundColor(.white)
                .font(.system(size: 24))
            
            Text(file.lastPathComponent)
                .foregroundColor(.white)
                .font(.system(size: 16, weight: .medium))
            
            Spacer()
            
            if !isDirectory {
                Text("\(formatSize(file))")
                    .foregroundColor(.gray)
                    .font(.system(size: 12))
            }
        }
        .padding()
        .modifier(GlassModifier())
    }
    
    var isDirectory: Bool {
        var isDir: ObjCBool = false
        return FileManager.default.fileExists(atPath: file.path, isDirectory: &isDir) && isDir.boolValue
    }
    
    func formatSize(_ url: URL) -> String {
        let attrs = try? FileManager.default.attributesOfItem(atPath: url.path)
        let size = attrs?[.size] as? Int64 ?? 0
        return "\(size / 1024) KB"
    }
}
