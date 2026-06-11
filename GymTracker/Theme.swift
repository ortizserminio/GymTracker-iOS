import SwiftUI

// MARK: - UIColor hex helper (necesario para colores adaptativos)
extension UIColor {
    convenience init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3:  (a,r,g,b) = (255,(int>>8)*17,(int>>4 & 0xF)*17,(int & 0xF)*17)
        case 6:  (a,r,g,b) = (255,int>>16,int>>8 & 0xFF,int & 0xFF)
        case 8:  (a,r,g,b) = (int>>24,int>>16 & 0xFF,int>>8 & 0xFF,int & 0xFF)
        default: (a,r,g,b) = (255,255,255,255)
        }
        self.init(red: CGFloat(r)/255, green: CGFloat(g)/255,
                  blue: CGFloat(b)/255, alpha: CGFloat(a)/255)
    }
}

// MARK: - Colores SwiftUI (adaptativos claro/oscuro)
extension Color {
    // Fijos (no cambian con el modo)
    static let brand  = Color(hex: "#5B4FE8")
    static let danger = Color(hex: "#E24B4A")

    /// Usar como foreground SOBRE fondos brandLight:
    /// morado en modo claro, blanco en modo oscuro
    static let brandFg = Color(UIColor { tc in
        tc.userInterfaceStyle == .dark ? .white : UIColor(hex: "#5B4FE8")
    })

    // Adaptativos
    static let brandLight = Color(UIColor { tc in
        UIColor(hex: tc.userInterfaceStyle == .dark ? "#2D2860" : "#EEF0FF")
    })
    static let appBg = Color(UIColor { tc in
        UIColor(hex: tc.userInterfaceStyle == .dark ? "#111113" : "#F0F0F7")
    })
    static let appCard = Color(UIColor { tc in
        tc.userInterfaceStyle == .dark ? UIColor(hex: "#1E1E20") : .white
    })
    static let appText = Color(UIColor { tc in
        tc.userInterfaceStyle == .dark ? .white : UIColor(hex: "#1A1A1A")
    })
    static let appMuted = Color(UIColor { tc in
        UIColor(hex: tc.userInterfaceStyle == .dark ? "#8E8E93" : "#9E9EA7")
    })
    static let appBorder = Color(UIColor { tc in
        UIColor(hex: tc.userInterfaceStyle == .dark ? "#3A3A3C" : "#E8E8F0")
    })

    // Inicializador hex (para uso directo en la app)
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3:  (a,r,g,b) = (255,(int>>8)*17,(int>>4 & 0xF)*17,(int & 0xF)*17)
        case 6:  (a,r,g,b) = (255,int>>16,int>>8 & 0xFF,int & 0xFF)
        case 8:  (a,r,g,b) = (int>>24,int>>16 & 0xFF,int>>8 & 0xFF,int & 0xFF)
        default: (a,r,g,b) = (255,255,255,255)
        }
        self.init(.sRGB, red: Double(r)/255, green: Double(g)/255,
                  blue: Double(b)/255, opacity: Double(a)/255)
    }
}

// MARK: - Card style
struct CardStyle: ViewModifier {
    func body(content: Content) -> some View {
        content
            .background(Color.appCard)
            .cornerRadius(16)
            .shadow(color: .black.opacity(0.06), radius: 4, y: 2)
    }
}
extension View {
    func cardStyle() -> some View { modifier(CardStyle()) }
}
