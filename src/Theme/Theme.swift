import SwiftUI

// MARK: - Palette (KSign / Feather — deep red on dark glass)

extension Color {
    static let xsBackground = Color(hex: "#0B0608")
    static let xsSurface2   = Color(hex: "#1F0E13")

    static let xsRed        = Color(hex: "#FF2D3F")
    static let xsRedDeep    = Color(hex: "#C41226")

    static let xsTextDim    = Color.white.opacity(0.55)
    static let xsTextFaint  = Color.white.opacity(0.30)

    static let xsGlassBorder = Color.white.opacity(0.10)
}

extension LinearGradient {
    static let xsBrand = LinearGradient(
        colors: [Color.xsRed, Color.xsRedDeep],
        startPoint: .topLeading, endPoint: .bottomTrailing
    )
    static let xsCard = LinearGradient(
        colors: [Color.white.opacity(0.10), Color.white.opacity(0.03)],
        startPoint: .top, endPoint: .bottom
    )
    static let xsRedGlow = LinearGradient(
        colors: [Color.xsRed.opacity(0.55), Color.xsRedDeep.opacity(0.15)],
        startPoint: .topLeading, endPoint: .bottomTrailing
    )
}

// MARK: - Hex initializer

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: (a, r, g, b) = (255, (int >> 16) & 0xFF, (int >> 8) & 0xFF, int & 0xFF)
        case 8: (a, r, g, b) = (int >> 24 & 0xFF, (int >> 16) & 0xFF, (int >> 8) & 0xFF, int & 0xFF)
        default: (a, r, g, b) = (255, 0, 0, 0)
        }
        self.init(.sRGB, red: Double(r)/255, green: Double(g)/255, blue: Double(b)/255, opacity: Double(a)/255)
    }
}

// MARK: - Glass card

struct GlassCard: ViewModifier {
    var cornerRadius: CGFloat = 22
    var stroke: Color = Color.xsGlassBorder
    var glow: Bool = false

    func body(content: Content) -> some View {
        content
            .padding()
            .background(
                ZStack {
                    RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                        .fill(LinearGradient.xsCard)
                        .background(
                            VisualEffectBlur(style: .systemMaterial)
                                .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
                        )
                    if glow {
                        RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                            .fill(LinearGradient.xsRedGlow)
                            .blur(radius: 24)
                            .opacity(0.45)
                    }
                    RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                        .strokeBorder(
                            LinearGradient(
                                colors: [stroke, Color.clear],
                                startPoint: .top, endPoint: .bottom
                            ),
                            lineWidth: 1
                        )
                }
            )
    }
}

extension View {
    func glassCard(cornerRadius: CGFloat = 22, stroke: Color = Color.xsGlassBorder, glow: Bool = false) -> some View {
        modifier(GlassCard(cornerRadius: cornerRadius, stroke: stroke, glow: glow))
    }
}

struct VisualEffectBlur: UIViewRepresentable {
    var style: UIBlurEffect.Style
    func makeUIView(context: Context) -> UIVisualEffectView {
        UIVisualEffectView(effect: UIBlurEffect(style: style))
    }
    func updateUIView(_ uiView: UIVisualEffectView, context: Context) {}
}

// MARK: - Buttons

struct BrandButtonStyle: ButtonStyle {
    var disabled: Bool = false
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 16, weight: .bold))
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(
                ZStack {
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .fill(LinearGradient.xsBrand)
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .strokeBorder(Color.white.opacity(0.12), lineWidth: 1)
                }
            )
            .shadow(color: Color.xsRed.opacity(0.45), radius: 14, y: 6)
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
            .opacity(disabled ? 0.5 : 1)
            .animation(.spring(response: 0.25, dampingFraction: 0.8), value: configuration.isPressed)
    }
}

struct GhostButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 15, weight: .semibold))
            .foregroundColor(.xsTextDim)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .background(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(Color.white.opacity(configuration.isPressed ? 0.10 : 0.04))
                    .strokeBorder(Color.white.opacity(0.08), lineWidth: 1)
            )
            .scaleEffect(configuration.isPressed ? 0.98 : 1)
            .animation(.spring(response: 0.2, dampingFraction: 0.85), value: configuration.isPressed)
    }
}

// MARK: - Toast

struct ToastView: View {
    let kind: XSignStore.ToastMessage.Kind
    let text: String

    var icon: String {
        switch kind {
        case .success: return "checkmark.circle.fill"
        case .error:   return "exclamationmark.triangle.fill"
        case .info:    return "info.circle.fill"
        }
    }
    var tint: Color {
        switch kind {
        case .success: return .green
        case .error:   return Color.xsRed
        case .info:    return Color.xsTextDim
        }
    }

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: icon).font(.system(size: 15, weight: .bold)).foregroundColor(tint)
            Text(text).font(.system(size: 14, weight: .semibold)).foregroundColor(.white).lineLimit(2)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(Color.xsSurface2.opacity(0.95))
                .strokeBorder(Color.white.opacity(0.10), lineWidth: 1)
        )
        .shadow(color: .black.opacity(0.5), radius: 18, y: 8)
    }
}
