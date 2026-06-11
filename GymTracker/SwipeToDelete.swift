import SwiftUI

// MARK: - Swipe-to-delete wrapper
struct SwipeToDelete<Content: View>: View {
    let canDelete: Bool
    let onDelete: () -> Void
    @ViewBuilder let content: () -> Content

    @State private var offset: CGFloat = 0
    private let deleteWidth: CGFloat = 68

    var body: some View {
        ZStack(alignment: .trailing) {
            // Botón rojo detrás
            if canDelete {
                Button {
                    withAnimation(.easeInOut(duration: 0.15)) { offset = 0 }
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.12) { onDelete() }
                } label: {
                    Image(systemName: "trash.fill")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundColor(.white)
                        .frame(width: deleteWidth)
                        .frame(maxHeight: .infinity)
                        .background(Color.danger)
                        .cornerRadius(8)
                }
            }

            // Contenido deslizable
            content()
                .offset(x: canDelete ? offset : 0)
                .gesture(
                    canDelete ? DragGesture(minimumDistance: 12, coordinateSpace: .local)
                        .onChanged { v in
                            guard v.translation.width < 0 else {
                                if offset < 0 { offset = min(0, offset - v.translation.width) }
                                return
                            }
                            offset = max(v.translation.width, -deleteWidth)
                        }
                        .onEnded { v in
                            withAnimation(.easeInOut(duration: 0.2)) {
                                offset = v.translation.width < -(deleteWidth / 2) ? -deleteWidth : 0
                            }
                        }
                    : nil
                )
        }
        .clipped()
    }
}
