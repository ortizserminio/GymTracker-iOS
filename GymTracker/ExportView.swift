import SwiftUI

struct ExportView: View {
    @EnvironmentObject var store: DataStore
    @Environment(\.dismiss) var dismiss
    @State private var showShare = false
    @State private var exportURL: URL?
    @State private var exportando = false

    var body: some View {
        VStack(spacing: 24) {
            Capsule()
                .fill(Color.appMuted.opacity(0.4))
                .frame(width: 40, height: 4)
                .padding(.top, 12)

            Text("Exportar datos")
                .font(.system(size: 18, weight: .bold))
                .foregroundColor(.appText)

            VStack(spacing: 12) {
                exportCard(
                    icono: "figure.strengthtraining.traditional",
                    titulo: "\(store.entrenamientos.count) entrenamientos",
                    subtitulo: "Historial completo de sesiones"
                )
                exportCard(
                    icono: "list.bullet.clipboard",
                    titulo: "\(store.rutinas.count) rutinas",
                    subtitulo: "Configuración de ejercicios"
                )
                exportCard(
                    icono: "scalemass",
                    titulo: "\(store.registrosPeso.count) registros de peso",
                    subtitulo: "Evolución peso corporal"
                )
            }
            .padding(.horizontal, 20)

            Text("Los datos se exportan en formato JSON.\nPuedes guardarlos en Archivos, compartirlos\no usarlos como copia de seguridad.")
                .font(.system(size: 13))
                .foregroundColor(.appMuted)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 24)

            Button {
                exportar()
            } label: {
                HStack(spacing: 8) {
                    if exportando {
                        ProgressView().tint(.white)
                    } else {
                        Image(systemName: "square.and.arrow.up")
                    }
                    Text(exportando ? "Preparando..." : "Exportar y compartir")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(.white)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .background(Color.brand)
                .cornerRadius(14)
            }
            .padding(.horizontal, 20)
            .disabled(exportando)
        }
        .padding(.bottom, 32)
        .background(Color.appBg.ignoresSafeArea())
        .sheet(isPresented: $showShare) {
            if let url = exportURL { ShareSheet(url: url) }
        }
    }

    private func exportCard(icono: String, titulo: String, subtitulo: String) -> some View {
        HStack(spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 10)
                    .fill(Color.brandLight)
                    .frame(width: 44, height: 44)
                Image(systemName: icono)
                    .font(.system(size: 18))
                    .foregroundColor(Color.brand)
            }
            VStack(alignment: .leading, spacing: 2) {
                Text(titulo)
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(.appText)
                Text(subtitulo)
                    .font(.system(size: 12))
                    .foregroundColor(.appMuted)
            }
            Spacer()
        }
        .padding(14)
        .background(Color.appCard)
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.05), radius: 3, y: 2)
    }

    private func exportar() {
        exportando = true
        DispatchQueue.global().async {
            let enc = JSONEncoder()
            enc.dateEncodingStrategy = .iso8601

            let payload: [String: Any] = [
                "version": 1,
                "fecha_exportacion": ISO8601DateFormatter().string(from: Date()),
                "entrenamientos": (try? enc.encode(store.entrenamientos)).flatMap {
                    try? JSONSerialization.jsonObject(with: $0)
                } ?? [],
                "rutinas": (try? enc.encode(store.rutinas)).flatMap {
                    try? JSONSerialization.jsonObject(with: $0)
                } ?? [],
                "registros_peso": (try? enc.encode(store.registrosPeso)).flatMap {
                    try? JSONSerialization.jsonObject(with: $0)
                } ?? []
            ]

            let url = FileManager.default.temporaryDirectory
                .appendingPathComponent("GymTracker_\(Int(Date().timeIntervalSince1970)).json")

            if let data = try? JSONSerialization.data(withJSONObject: payload, options: .prettyPrinted) {
                try? data.write(to: url)
            }

            DispatchQueue.main.async {
                exportando = false
                exportURL = url
                showShare = true
            }
        }
    }
}

struct ShareSheet: UIViewControllerRepresentable {
    let url: URL
    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: [url], applicationActivities: nil)
    }
    func updateUIViewController(_ uvc: UIActivityViewController, context: Context) {}
}
