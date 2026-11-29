import SwiftUI
import UniformTypeIdentifiers

struct ImportView: View {
    let onDismiss: () -> Void

    @StateObject private var store = XSignStore.shared
    @State private var showFileImporter = false
    @State private var status: (text: String, isError: Bool)?

    var body: some View {
        ZStack {
            background

            VStack(spacing: 22) {
                // Header
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Импорт файлов")
                            .font(.system(size: 26, weight: .black, design: .rounded))
                            .foregroundStyle(Color.white)
                        Text("Добавьте IPA или сертификаты")
                            .font(.system(size: 13))
                            .foregroundStyle(Color.xsTextDim)
                    }
                    Spacer()
                    Button(action: onDismiss) {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: 26))
                            .foregroundStyle(Color.xsTextFaint)
                    }
                    .buttonStyle(.plain)
                }
                .padding(.horizontal, 24)
                .padding(.top, 24)

                // Hero
                VStack(spacing: 16) {
                    ZStack {
                        Circle()
                            .fill(LinearGradient.xsRedGlow)
                            .frame(width: 140, height: 140)
                            .blur(radius: 50)
                        RoundedRectangle(cornerRadius: 24, style: .continuous)
                            .fill(Color.white.opacity(0.05))
                            .strokeBorder(Color.white.opacity(0.10), lineWidth: 1)
                            .frame(width: 100, height: 100)
                        Image(systemName: "tray.and.arrow.down.fill")
                            .font(.system(size: 44, weight: .medium))
                            .foregroundStyle(LinearGradient.xsBrand)
                    }
                    .padding(.vertical, 10)

                    Text("Поддерживаемые форматы")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundStyle(Color.xsTextFaint)

                    HStack(spacing: 8) {
                        chip("IPA", icon: "shippingbox.fill")
                        chip("P12", icon: "checkmark.seal.fill")
                        chip("PROVISION", icon: "doc.badge.gearshape.fill")
                    }
                }
                .glassCard(cornerRadius: 22, glow: true)
                .padding(.horizontal, 20)

                if let status {
                    HStack(spacing: 8) {
                        Image(systemName: status.isError ? "exclamationmark.triangle.fill" : "checkmark.circle.fill")
                            .foregroundStyle(status.isError ? Color.xsRed : Color.green)
                        Text(status.text)
                            .font(.system(size: 14, weight: .medium))
                            .foregroundStyle(Color.xsTextDim)
                    }
                    .padding(.horizontal, 24)
                    .transition(.opacity)
                }

                Spacer(minLength: 0)

                // CTA
                Button {
                    showFileImporter = true
                } label: {
                    HStack(spacing: 10) {
                        Image(systemName: "square.and.arrow.up.fill").font(.system(size: 16, weight: .bold))
                        Text("Выбрать из «Файлов»").font(.system(size: 16, weight: .bold))
                    }
                }
                .buttonStyle(BrandButtonStyle())
                .padding(.horizontal, 20)
                .padding(.bottom, 16)
            }
        }
        .fileImporter(
            isPresented: $showFileImporter,
            allowedContentTypes: [.item],
            allowsMultipleSelection: true
        ) { result in
            switch result {
            case .success(let urls):
                performImport(urls)
            case .failure(let error):
                status = ("Ошибка: \(error.localizedDescription)", true)
            }
        }
        .preferredColorScheme(.dark)
    }

    private var background: some View {
        ZStack {
            Color.xsBackground
            LinearGradient(
                colors: [Color.xsRed.opacity(0.22), Color.clear],
                startPoint: .top, endPoint: .center
            )
        }
        .ignoresSafeArea()
    }

    private func chip(_ label: String, icon: String) -> some View {
        HStack(spacing: 6) {
            Image(systemName: icon).font(.system(size: 11, weight: .bold)).foregroundStyle(Color.xsRed)
            Text(label).font(.system(size: 11, weight: .bold)).foregroundStyle(Color.white)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 7)
        .background(
            Capsule()
                .fill(Color.xsRed.opacity(0.12))
                .strokeBorder(Color.xsRed.opacity(0.30), lineWidth: 1)
        )
    }

    private func performImport(_ urls: [URL]) {
        let count = store.importFiles(urls)
        if count > 0 {
            status = ("Импортировано: \(count)", false)
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                onDismiss()
            }
        } else {
            status = ("Не удалось импортировать файлы", true)
        }
    }
}
