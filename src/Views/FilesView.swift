import SwiftUI

struct FilesView: View {
    @StateObject private var store = XSignStore.shared
    @State private var showingImport = false
    @State private var selectedFile: URL?
    @State private var renameTarget: URL?
    @State private var renameText: String = ""
    @State private var showRename = false
    @State private var toastTask: Task<Void, Never>?

    var body: some View {
        ZStack(alignment: .bottom) {
            background

            VStack(spacing: 0) {
                header
                fileList
            }

            bottomBar
            toastLayer
        }
        .animation(.spring(response: 0.3, dampingFraction: 0.85), value: store.toast)
        .sheet(isPresented: $showingImport) {
            ImportView { showingImport = false }
        }
        .sheet(item: $selectedFile) { file in
            SignModalView(ipaFile: file) { selectedFile = nil }
        }
        .sheet(isPresented: $showRename) {
            RenameSheet(name: $renameText) {
                if let t = renameTarget {
                    store.rename(t, to: renameText)
                }
            }
        }
        .onReceive(store.$toast) { toast in
            guard let toast else { return }
            toastTask?.cancel()
            toastTask = Task {
                try? await Task.sleep(nanoseconds: 2_200_000_000)
                if !Task.isCancelled {
                    withAnimation { store.toast = nil }
                }
            }
        }
        .preferredColorScheme(.dark)
    }

    // MARK: - Background

    private var background: some View {
        ZStack {
            Color.xsBackground
            LinearGradient(
                colors: [Color.xsRed.opacity(0.18), Color.clear],
                startPoint: .top, endPoint: .center
            )
            LinearGradient(
                colors: [Color.xsRedDeep.opacity(0.10), Color.clear],
                startPoint: .bottom, endPoint: .center
            )
        }
        .ignoresSafeArea()
    }

    // MARK: - Header

    private var header: some View {
        HStack(alignment: .center, spacing: 14) {
            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 8) {
                    Image(systemName: "flame.fill")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundStyle(LinearGradient.xsBrand)
                    Text("XSign")
                        .font(.system(size: 28, weight: .black, design: .rounded))
                        .foregroundStyle(Color.white)
                }
                if store.isRoot {
                    Text("My Library")
                        .font(.system(size: 13, weight: .medium))
                        .foregroundStyle(Color.xsTextDim)
                } else {
                    HStack(spacing: 6) {
                        Button {
                            store.goUp()
                        } label: {
                            HStack(spacing: 4) {
                                Image(systemName: "chevron.left").font(.system(size: 12, weight: .bold))
                                Text("Back").font(.system(size: 13, weight: .semibold))
                            }
                        }
                        .buttonStyle(.plain)
                        Text("/")
                            .foregroundStyle(Color.xsTextFaint)
                        Text(store.currentURL.lastPathComponent)
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(Color.xsTextDim)
                            .lineLimit(1)
                    }
                }
            }

            Spacer()

            refreshButton
        }
        .padding(.horizontal, 20)
        .padding(.top, 8)
        .padding(.bottom, 16)
    }

    private var refreshButton: some View {
        Button {
            withAnimation { store.reload() }
        } label: {
            Image(systemName: "arrow.triangle.2.circlepath")
                .font(.system(size: 16, weight: .bold))
                .foregroundColor(.xsTextDim)
                .frame(width: 40, height: 40)
                .background(
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .fill(Color.white.opacity(0.05))
                        .strokeBorder(Color.white.opacity(0.08), lineWidth: 1)
                )
        }
        .buttonStyle(.plain)
    }

    // MARK: - List

    private var fileList: some View {
        ScrollView(showsIndicators: false) {
            if store.isEmpty {
                emptyState
            } else {
                LazyVStack(spacing: 10) {
                    ForEach(store.files) { file in
                        FileRow(file: file) { url, isDir in
                            handleTap(url, isDir: isDir)
                        }
                        .contextMenu {
                            contextMenu(for: file)
                        }
                    }
                }
                .padding(.horizontal, 16)
                .padding(.top, 8)
            }
        }
    }

    private var emptyState: some View {
        VStack(spacing: 18) {
            ZStack {
                Circle()
                    .fill(LinearGradient.xsRedGlow)
                    .frame(width: 120, height: 120)
                    .blur(radius: 40)
                Image(systemName: "shippingbox.fill")
                    .font(.system(size: 44, weight: .medium))
                    .foregroundStyle(
                        LinearGradient(colors: [.white, .xsTextDim], startPoint: .top, endPoint: .bottom)
                    )
            }
            .padding(.bottom, 8)

            VStack(spacing: 6) {
                Text("Папка пуста")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundStyle(Color.white)
                Text("Импортируйте IPA или сертификаты,\nчтобы начать подпись")
                    .font(.system(size: 14))
                    .foregroundStyle(Color.xsTextDim)
                    .multilineTextAlignment(.center)
            }

            Button {
                showingImport = true
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: "plus.circle.fill").font(.system(size: 16, weight: .bold))
                    Text("Импортировать файлы").font(.system(size: 15, weight: .bold))
                }
            }
            .buttonStyle(BrandButtonStyle())
            .frame(maxWidth: 260)
        }
        .padding(.vertical, 60)
        .frame(maxWidth: .infinity)
    }

    private func handleTap(_ url: URL, isDir: Bool) {
        if isDir {
            store.navigate(into: url)
        } else if url.pathExtension.lowercased() == "ipa" {
            selectedFile = url
        }
    }

    @ViewBuilder
    private func contextMenu(for url: URL) -> some View {
        let isDir = store.service.isDirectory(url)
        if !isDir {
            Button {
                renameTarget = url
                renameText = url.deletingPathExtension().lastPathComponent
                showRename = true
            } label: {
                Label("Переименовать", systemImage: "pencil")
            }
        }
        Button(role: .destructive) {
            store.delete(url)
        } label: {
            Label("Удалить", systemImage: "trash")
        }
    }

    // MARK: - Bottom bar

    private var bottomBar: some View {
        HStack(spacing: 10) {
            Button {
                store.reload()
            } label: {
                bottomIcon("arrow.triangle.2.circlepath", "Обновить")
            }
            .buttonStyle(.plain)

            Button {
                showingImport = true
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: "tray.and.arrow.down.fill").font(.system(size: 15, weight: .bold))
                    Text("Импорт").font(.system(size: 15, weight: .bold))
                }
            }
            .buttonStyle(BrandButtonStyle())
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 12)
        .padding(.bottom, 6)
    }

    private func bottomIcon(_ symbol: String, _ label: String) -> some View {
        HStack(spacing: 8) {
            Image(systemName: symbol).font(.system(size: 15, weight: .bold))
            Text(label).font(.system(size: 15, weight: .semibold))
        }
        .padding(.horizontal, 14)
    }

    // MARK: - Toast layer

    @ViewBuilder
    private var toastLayer: some View {
        if let toast = store.toast {
            ToastView(kind: toast.kind, text: toast.text)
                .transition(.move(edge: .bottom).combined(with: .opacity))
                .padding(.horizontal, 20)
                .padding(.bottom, 90)
                .zIndex(10)
        }
    }
}

// MARK: - File row

struct FileRow: View {
    let file: URL
    let onTap: (URL, Bool) -> Void

    @State private var isDir: Bool = false
    @State private var sizeText: String = "—"
    @State private var type: FileType = .other

    var body: some View {
        HStack(spacing: 14) {
            iconBadge
            VStack(alignment: .leading, spacing: 3) {
                Text(file.lastPathComponent)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(Color.white)
                    .lineLimit(1)
                Text(metaText)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(Color.xsTextDim)
            }
            Spacer()
            chevron
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
        .glassCard(cornerRadius: 16)
        .contentShape(Rectangle())
        .onTapGesture { onTap(file, isDir) }
        .onAppear(perform: loadMeta)
        .animation(.spring(response: 0.35, dampingFraction: 0.8), value: file)
    }

    private var iconBadge: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(
                    type == .ipa
                        ? AnyShapeStyle(LinearGradient.xsRedGlow)
                        : AnyShapeStyle(Color.white.opacity(0.06))
                )
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .strokeBorder(
                    type == .ipa
                        ? Color.xsRed.opacity(0.45)
                        : Color.white.opacity(0.08),
                    lineWidth: 1
                )
            Image(systemName: type.systemImage)
                .font(.system(size: 18, weight: .semibold))
                .foregroundStyle(
                    type == .ipa
                        ? AnyShapeStyle(Color.white)
                        : AnyShapeStyle(Color.xsTextDim)
                )
        }
        .frame(width: 44, height: 44)
    }

    private var metaText: String {
        if isDir {
            return type.label
        }
        return "\(sizeText)  •  \(type.label)"
    }

    private var chevron: some View {
        Image(systemName: isDir ? "chevron.right" : "chevron.down")
            .font(.system(size: 12, weight: .bold))
            .foregroundStyle(Color.xsTextFaint)
            .opacity(0.6)
    }

    private func loadMeta() {
        let svc = FileService.shared
        isDir = svc.isDirectory(file)
        if isDir {
            type = .folder
            sizeText = ""
        } else {
            type = FileType(url: file, isDirectory: false)
            sizeText = svc.formatSize(svc.fileSize(file))
        }
    }
}

// MARK: - Rename sheet

struct RenameSheet: View {
    @Binding var name: String
    let onSave: () -> Void
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ZStack {
            Color.xsBackground.ignoresSafeArea()
            VStack(spacing: 18) {
                Text("Переименовать")
                    .font(.system(size: 22, weight: .bold))
                    .foregroundStyle(Color.white)
                    .padding(.top, 28)

                TextField("Новое имя", text: $name)
                    .font(.system(size: 16))
                    .foregroundStyle(Color.white)
                    .padding(14)
                    .background(
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .fill(Color.white.opacity(0.05))
                            .strokeBorder(Color.white.opacity(0.10), lineWidth: 1)
                    )
                    .autocorrectionDisabled()
                    .textInputAutocapitalization(.never)
                    .padding(.horizontal, 24)

                Button(action: {
                    onSave()
                    dismiss()
                }) {
                    Text("Сохранить")
                }
                .buttonStyle(BrandButtonStyle())
                .disabled(name.trimmingCharacters(in: .whitespaces).isEmpty)
                .padding(.horizontal, 24)

                Button("Отмена") { dismiss() }
                    .buttonStyle(GhostButtonStyle())
                    .padding(.horizontal, 24)

                Spacer()
            }
        }
        .preferredColorScheme(.dark)
    }
}
