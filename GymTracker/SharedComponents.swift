import SwiftUI

// MARK: - Rename sheet
struct RenombreSheet: View {
    @Binding var texto: String
    let titulo: String
    let onSave: () -> Void
    let onCancel: () -> Void

    var body: some View {
        VStack(spacing: 20) {
            Text(titulo)
                .font(.system(size: 18, weight: .bold))
                .foregroundColor(.appText)

            TextField("Nombre", text: $texto)
                .foregroundColor(.appText)
                .padding(12)
                .overlay(RoundedRectangle(cornerRadius: 10).stroke(Color.brand, lineWidth: 1.5))
                .cornerRadius(10)

            HStack(spacing: 10) {
                Button("Cancelar", action: onCancel)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.appMuted)
                    .frame(maxWidth: .infinity).padding(.vertical, 12)
                    .overlay(RoundedRectangle(cornerRadius: 10).stroke(Color.appBorder, lineWidth: 1.5))

                Button("Guardar", action: onSave)
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity).padding(.vertical, 12)
                    .background(Color.brand).cornerRadius(10)
            }
        }
        .padding(24)
        .background(Color.appBg)
    }
}

// MARK: - Chip
struct Chip: View {
    let label: String
    let activo: Bool
    var compuesto: Bool = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                if compuesto {
                    Circle().fill(Color.brand).frame(width: 6, height: 6)
                }
                Text(label)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(activo ? .white : .appMuted)
            }
            .padding(.horizontal, 16).padding(.vertical, 9)
            .background(activo ? Color.brand : Color.appCard)
            .cornerRadius(20)
            .overlay(RoundedRectangle(cornerRadius: 20)
                .stroke(activo ? Color.brand : Color.appBorder, lineWidth: 1.5))
        }
    }
}

// MARK: - Page header
struct PageHeader: View {
    let titulo: String
    let subtitulo: String

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(titulo).font(.system(size: 28, weight: .heavy)).foregroundColor(.appText)
            Text(subtitulo).font(.system(size: 14)).foregroundColor(.appMuted)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 20).padding(.top, 8).padding(.bottom, 16)
    }
}

// MARK: - Input row
struct InputRow: View {
    @Binding var texto: String
    let placeholder: String
    let onAdd: () -> Void

    var body: some View {
        HStack(spacing: 10) {
            TextField(placeholder, text: $texto)
                .foregroundColor(.appText)
                .padding(.horizontal, 16).padding(.vertical, 14)
                .background(Color.appCard).cornerRadius(12)
                .shadow(color: .black.opacity(0.06), radius: 4, y: 2)
                .onSubmit { onAdd() }

            Button(action: onAdd) {
                Text("+")
                    .font(.system(size: 26, weight: .light))
                    .foregroundColor(.white)
                    .frame(width: 50, height: 50)
                    .background(Color.brand).cornerRadius(12)
            }
        }
        .padding(.horizontal, 20).padding(.bottom, 16)
    }
}

// MARK: - Haptics
enum Haptic {
    static func impacto(_ style: UIImpactFeedbackGenerator.FeedbackStyle = .medium) {
        UIImpactFeedbackGenerator(style: style).impactOccurred()
    }
    static func notificacion(_ type: UINotificationFeedbackGenerator.FeedbackType) {
        UINotificationFeedbackGenerator().notificationOccurred(type)
    }
    static func seleccion() { UISelectionFeedbackGenerator().selectionChanged() }
}
