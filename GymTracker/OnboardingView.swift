import SwiftUI

struct OnboardingView: View {
    let done: () -> Void
    @State private var pagina = 0

    private let slides: [(emoji: String, titulo: String, desc: String)] = [
        (
            "🏋️",
            "Tu gym en tu bolsillo",
            "Registra tus rutinas, series y pesos desde el móvil. Todo sincronizado y siempre disponible."
        ),
        (
            "📈",
            "Controla tu progreso",
            "Visualiza tu evolución ejercicio a ejercicio. Detecta récords personales y mide tu volumen por sesión."
        ),
        (
            "⏱",
            "Entrena más inteligente",
            "Timer de descanso integrado, notas de sesión anterior en pantalla y seguimiento del ciclo de fuerza."
        )
    ]

    var body: some View {
        ZStack {
            Color.appBg.ignoresSafeArea()
            VStack(spacing: 0) {
                TabView(selection: $pagina) {
                    ForEach(slides.indices, id: \.self) { i in
                        VStack(spacing: 24) {
                            Spacer()
                            Text(slides[i].emoji).font(.system(size: 90))
                            Text(slides[i].titulo)
                                .font(.system(size: 28, weight: .heavy))
                                .foregroundColor(.appText)
                                .multilineTextAlignment(.center)
                            Text(slides[i].desc)
                                .font(.system(size: 16))
                                .foregroundColor(.appMuted)
                                .multilineTextAlignment(.center)
                                .padding(.horizontal, 32)
                            Spacer()
                        }
                        .tag(i)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .never))

                // Indicadores
                HStack(spacing: 8) {
                    ForEach(slides.indices, id: \.self) { i in
                        Capsule()
                            .fill(i == pagina ? Color.brand : Color.appMuted.opacity(0.4))
                            .frame(width: i == pagina ? 24 : 8, height: 8)
                            .animation(.easeInOut, value: pagina)
                    }
                }
                .padding(.bottom, 32)

                // Botón
                Button {
                    if pagina < slides.count - 1 {
                        withAnimation { pagina += 1 }
                    } else {
                        done()
                    }
                } label: {
                    Text(pagina < slides.count - 1 ? "Siguiente" : "¡Empezar!")
                        .font(.system(size: 17, weight: .bold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 18)
                        .background(Color.brand)
                        .cornerRadius(16)
                        .shadow(color: Color.brand.opacity(0.4), radius: 8, y: 4)
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 48)
            }
        }
    }
}
