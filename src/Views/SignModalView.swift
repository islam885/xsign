import SwiftUI

struct SignModalView: View {
    let ipaFile: URL
    let onDismiss: () -> Void

    @StateObject private var store = XSignStore.shared
    @State private var appName: String = ""
    @State private var bundleId: String = ""
    @State private var selectedCert: String?
    @State private var isSigning = false
    @State private var status: (text: String, isError: Bool)?
    @State private var showCertPicker = false

    private var certificates: [URL] {
        store.files.filter { !store.service.isDirectory($0) && FileType(url: $0, isDirectory: false) == .certificate }
    }

    var body: some View {
        ZStack {
            background

            VStack(spacing: 16) {
                // Header
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Подпись IPA")
                            .font(.system(size: 26, weight: .black, design: .rounded))
                            .foregroundStyle(Color.white)
                        Text(ipaFile.lastPathComponent)
                            .font(.system(size: 13))
                            .foregroundStyle(Color.xsTextDim)
                            .lineLimit(1)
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

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 14) {
                        // File card
                        HStack(spacing: 14) {
                            ZStack {
                                RoundedRectangle(cornerRadius: 12, style: .continuous)
                                    .fill(LinearGradient.xsRedGlow)
                                RoundedRectangle(cornerRadius: 12, style: .continuous)
                                    .strokeBorder(Color.xsRed.opacity(0.45), lineWidth: 1)
                                Image(systemName: "shippingbox.fill")
                                    .font(.system(size: 18, weight: .semibold))
                                    .foregroundStyle(Color.white)
                            }
                            .frame(width: 44, height: 44)

                            VStack(alignment: .leading, spacing: 3) {
                                Text(ipaFile.lastPathComponent)
                                    .font(.system(size: 15, weight: .semibold))
                                    .foregroundStyle(Color.white)
                                    .lineLimit(1)
                                Text(FileService.shared.formatSize(FileService.shared.fileSize(ipaFile)))
                                    .font(.system(size: 12, weight: .medium))
                                    .foregroundStyle(Color.xsTextDim)
                            }
                            Spacer()
                        }
                        .glassCard(cornerRadius: 16, glow: true)

                        // Certificate picker
                        VStack(alignment: .leading, spacing: 10) {
                            sectionLabel("СЕРТИФИКАТ")
                            if let selectedCert {
                                HStack(spacing: 10) {
                                    Image(systemName: "checkmark.seal.fill").foregroundStyle(Color.xsRed)
                                    Text(selectedCert)
                                        .font(.system(size: 14, weight: .semibold))
                                        .foregroundStyle(Color.white)
                                        .lineLimit(1)
                                    Spacer()
                                    Button {
                                        self.selectedCert = nil
                                    } label: {
                                        Image(systemName: "xmark.circle.fill")
                                            .font(.system(size: 18))
                                            .foregroundStyle(Color.xsTextFaint)
                                    }
                                    .buttonStyle(.plain)
                                }
                                .padding(.horizontal, 14)
                                .padding(.vertical, 12)
                                .glassCard(cornerRadius: 14)
                            } else {
                                Button {
                                    showCertPicker = true
                                } label: {
                                    HStack(spacing: 10) {
                                        Image(systemName: "plus.circle.fill").font(.system(size: 16)).foregroundStyle(Color.xsRed)
                                        Text("Выбрать сертификат")
                                            .font(.system(size: 14, weight: .semibold))
                                            .foregroundStyle(Color.white)
                                        Spacer()
                                        Image(systemName: "chevron.right").font(.system(size: 12, weight: .bold)).foregroundStyle(Color.xsTextFaint)
                                    }
                                    .padding(.horizontal, 14)
                                    .padding(.vertical, 14)
                                    .glassCard(cornerRadius: 14)
                                }
                                .buttonStyle(.plain)
                            }
                        }

                        // App parameters
                        VStack(alignment: .leading, spacing: 10) {
                            sectionLabel("ПАРАМЕТРЫ ПРИЛОЖЕНИЯ")
                            VStack(spacing: 10) {
                                field("Имя приложения", placeholder: "My App", text: $appName)
                                field("Bundle ID", placeholder: "com.example.app", text: $bundleId, mono: true)
                            }
                        }

                        if let status {
                            HStack(spacing: 8) {
                                Image(systemName: status.isError ? "exclamationmark.triangle.fill" : "checkmark.circle.fill")
                                    .foregroundStyle(status.isError ? Color.xsRed : Color.green)
                                Text(status.text)
                                    .font(.system(size: 13, weight: .medium))
                                    .foregroundStyle(status.isError ? Color.xsRed : Color.xsTextDim)
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.top, 4)
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 12)
                }

                Spacer(minLength: 0)

                // Sign CTA
                Button {
                    startSigning()
                } label: {
                    HStack(spacing: 10) {
                        if isSigning {
                            ProgressView().tint(.white)
                        } else {
                            Image(systemName: "signature").font(.system(size: 16, weight: .bold))
                        }
                        Text(isSigning ? "Подписание…" : "Подписать")
                            .font(.system(size: 16, weight: .bold))
                    }
                }
                .buttonStyle(BrandButtonStyle(disabled: isSigning))
                .disabled(isSigning)
                .padding(.horizontal, 20)
                .padding(.bottom, 14)
            }
        }
        .sheet(isPresented: $showCertPicker) {
            CertPickerView(certificates: certificates) { name in
                selectedCert = name
                showCertPicker = false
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

    private func sectionLabel(_ text: String) -> some View {
        Text(text)
            .font(.system(size: 11, weight: .bold))
            .foregroundStyle(Color.xsTextFaint)
            .kerning(1.2)
    }

    private func field(_ label: String, placeholder: String, text: Binding<String>, mono: Bool = false) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(label)
                .font(.system(size: 11, weight: .semibold))
                .foregroundStyle(Color.xsTextDim)
            TextField(placeholder, text: text)
                .font(.system(size: 15, design: mono ? .monospaced : .default))
                .foregroundStyle(Color.white)
                .padding(.horizontal, 14)
                .padding(.vertical, 14)
                .background(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .fill(Color.white.opacity(0.04))
                        .strokeBorder(Color.white.opacity(0.08), lineWidth: 1)
                )
                .autocorrectionDisabled()
                .textInputAutocapitalization(.never)
        }
    }

    private func startSigning() {
        isSigning = true
        status = ("Подготовка \(ipaFile.lastPathComponent)…", false)
        Task { @MainActor in
            try? await Task.sleep(nanoseconds: 1_200_000_000)
            status = ("Готово (демо)", false)
            isSigning = false
        }
    }
}

struct CertPickerView: View {
    let certificates: [URL]
    let onPick: (String) -> Void
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ZStack {
            Color.xsBackground.ignoresSafeArea()
            VStack(spacing: 16) {
                Text("Выберите сертификат")
                    .font(.system(size: 22, weight: .bold))
                    .foregroundStyle(Color.white)
                    .padding(.top, 28)

                if certificates.isEmpty {
                    VStack(spacing: 8) {
                        Image(systemName: "checkmark.seal.fill").font(.system(size: 36)).foregroundStyle(Color.xsRed.opacity(0.6))
                        Text("Нет доступных сертификатов")
                            .font(.system(size: 14))
                            .foregroundStyle(Color.xsTextDim)
                        Text("Импортируйте .p12 или .mobileprovision в корне XSign.")
                            .font(.system(size: 12))
                            .foregroundStyle(Color.xsTextFaint)
                            .multilineTextAlignment(.center)
                    }
                    .padding(30)
                } else {
                    ScrollView {
                        VStack(spacing: 10) {
                            ForEach(certificates) { cert in
                                Button {
                                    onPick(cert.lastPathComponent)
                                } label: {
                                    HStack(spacing: 12) {
                                        Image(systemName: "checkmark.seal.fill").font(.system(size: 18)).foregroundStyle(Color.xsRed)
                                        Text(cert.lastPathComponent)
                                            .font(.system(size: 14, weight: .semibold))
                                            .foregroundStyle(Color.white)
                                            .lineLimit(1)
                                        Spacer()
                                        Image(systemName: "chevron.right").font(.system(size: 11, weight: .bold)).foregroundStyle(Color.xsTextFaint)
                                    }
                                    .padding(.horizontal, 14)
                                    .padding(.vertical, 14)
                                    .glassCard(cornerRadius: 14)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding(.horizontal, 20)
                    }
                }

                Button("Отмена") { dismiss() }
                    .buttonStyle(GhostButtonStyle())
                    .padding(.horizontal, 24)
                    .padding(.top, 8)

                Spacer()
            }
        }
        .preferredColorScheme(.dark)
    }
}
