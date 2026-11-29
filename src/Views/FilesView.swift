import SwiftUI

struct SignModalView: View {
    let ipaFile: URL
    let onDismiss: () -> Void
    
    @State private var appName: String = ""
    @State private var bundleId: String = ""
    @State private var selectedCert: String = "Не выбран"
    @State private var isSigning: Bool = false
    @State private var statusMessage: String?

    var body: some View {
        ZStack {
            Color.xsignBackground.ignoresSafeArea()
            
            VStack(spacing: 20) {
                // Шапка модального окна
                HStack {
                    Text("Подпись IPA")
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
                
                ScrollView {
                    VStack(spacing: 16) {
                        // Карточка выбранного файла
                        HStack(spacing: 14) {
                            Image(systemName: "shippingbox.fill")
                                .font(.system(size: 32))
                                .foregroundColor(.red)
                            
                            VStack(alignment: .leading, spacing: 4) {
                                Text(ipaFile.lastPathComponent)
                                    .font(.system(size: 16, weight: .bold))
                                    .foregroundColor(.white)
                                    .lineLimit(1)
                                
                                Text(formatSize(ipaFile))
                                    .font(.system(size: 13))
                                    .foregroundColor(.gray)
                            }
                            
                            Spacer()
                        }
                        .padding()
                        .modifier(GlassModifier())
                        
                        // Выбор сертификата
                        VStack(alignment: .leading, spacing: 10) {
                            Text("СЕРТИФИКАТ (.P12 / .MOBILEPROVISION)")
                                .font(.system(size: 12, weight: .bold))
                                .foregroundColor(.gray)
                            
                            HStack {
                                Image(systemName: "checkmark.shield.fill")
                                    .foregroundColor(.red)
                                Text(selectedCert)
                                    .foregroundColor(.white)
                                    .font(.system(size: 15, weight: .medium))
                                Spacer()
                                Text("Выбрать")
                                    .font(.system(size: 13, weight: .semibold))
                                    .foregroundColor(.red)
                            }
                            .padding()
                            .modifier(GlassModifier())
                        }
                        
                        // Настройки приложения
                        VStack(alignment: .leading, spacing: 10) {
                            Text("ПАРАМЕТРЫ ПРИЛОЖЕНИЯ")
                                .font(.system(size: 12, weight: .bold))
                                .foregroundColor(.gray)
                            
                            VStack(spacing: 12) {
                                TextField("Имя приложения (опционально)", text: $appName)
                                    .foregroundColor(.white)
                                    .padding()
                                    .modifier(GlassModifier())
                                
                                TextField("Bundle ID (опционально)", text: $bundleId)
                                    .foregroundColor(.white)
                                    .textInputAutocapitalization(.never)
                                    .autocorrectionDisabled()
                                    .padding()
                                    .modifier(GlassModifier())
                            }
                        }
                        
                        if let statusMessage {
                            Text(statusMessage)
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(.red)
                                .padding(.top, 4)
                        }
                    }
                    .padding(.horizontal, 20)
                }
                
                Spacer()
                
                // Кнопка запуска подписи
                Button(action: startSigning) {
                    HStack {
                        if isSigning {
                            ProgressView()
                                .tint(.white)
                        } else {
                            Image(systemName: "signature")
                            Text("Подписать")
                                .font(.system(size: 17, weight: .bold))
                        }
                    }
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(Color.red)
                    .cornerRadius(16)
                }
                .disabled(isSigning)
                .padding(.horizontal, 20)
                .padding(.bottom, 20)
            }
        }
    }
    
    private func startSigning() {
        isSigning = true
        statusMessage = "Подготовка к подписи \(ipaFile.lastPathComponent)..."
        
        // TODO: вызов твоего сервиса подписи (zsign / SigningService)
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
            isSigning = false
            onDismiss()
        }
    }
    
    private func formatSize(_ url: URL) -> String {
        let attrs = try? FileManager.default.attributesOfItem(atPath: url.path)
        let size = attrs?[.size] as? Int64 ?? 0
        return String(format: "%.1f MB", Double(size) / (1024 * 1024))
    }
}