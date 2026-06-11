import SwiftUI

struct RutinasView: View {
    @EnvironmentObject var store: DataStore
    @State private var newName = ""
    @State private var renameTarget: Rutina?
    @State private var renameText = ""
    @State private var selectedRutina: Rutina?

    var body: some View {
        VStack(spacing: 0) {
            PageHeader(
                titulo: "Mis Rutinas",
                subtitulo: "\(store.rutinas.count) rutina\(store.rutinas.count != 1 ? "s" : "") guardada\(store.rutinas.count != 1 ? "s" : "")"
            )

            InputRow(texto: $newName, placeholder: "Nueva rutina...") { crear() }

            if store.rutinas.isEmpty {
                Spacer()
                VStack(spacing: 8) {
                    Text("🏋️").font(.system(size: 60))
                    Text("Sin rutinas aún").font(.system(size: 20, weight: .bold)).foregroundColor(.appText)
                    Text("¡Crea tu primera rutina arriba!").font(.system(size: 14)).foregroundColor(.appMuted)
                }
                Spacer()
            } else {
                List {
                    ForEach(store.rutinas) { rutina in
                        Button { selectedRutina = rutina } label: {
                            RutinaCard(rutina: rutina)
                        }
                        .buttonStyle(.plain)
                        .swipeActions(edge: .leading, allowsFullSwipe: false) {
                            Button {
                                renameTarget = rutina
                                renameText = rutina.nombre
                            } label: { Label("Editar", systemImage: "pencil") }
                                .tint(.blue)
                        }
                        .swipeActions(edge: .trailing) {
                            Button(role: .destructive) {
                                store.eliminarRutina(rutina.id)
                            } label: { Label("Eliminar", systemImage: "trash") }
                        }
                        .listRowInsets(EdgeInsets(top: 6, leading: 16, bottom: 6, trailing: 16))
                        .listRowBackground(Color.clear)
                        .listRowSeparator(.hidden)
                    }
                }
                .listStyle(.plain)
                .scrollContentBackground(.hidden)
            }
        }
        .background(Color.appBg.ignoresSafeArea())
        .navigationTitle("")
        .navigationBarTitleDisplayMode(.inline)
        .navigationDestination(item: $selectedRutina) { r in
            DetalleRutinaView(rutinaId: r.id)
        }
        .sheet(item: $renameTarget) { rutina in
            RenombreSheet(texto: $renameText, titulo: "Renombrar rutina") {
                var r = rutina; r.nombre = renameText.trimmingCharacters(in: .whitespaces)
                if !r.nombre.isEmpty { store.guardarRutina(r) }
                renameTarget = nil
            } onCancel: { renameTarget = nil }
            .presentationDetents([.height(220)])
        }
    }

    private func crear() {
        let n = newName.trimmingCharacters(in: .whitespaces)
        guard !n.isEmpty else { return }
        store.guardarRutina(Rutina(nombre: n))
        newName = ""
    }
}

struct RutinaCard: View {
    let rutina: Rutina
    var body: some View {
        HStack(spacing: 14) {
            RoundedRectangle(cornerRadius: 10)
                .fill(Color.brandLight)
                .frame(width: 48, height: 48)
                .overlay(Text("💪").font(.system(size: 22)))

            VStack(alignment: .leading, spacing: 2) {
                Text(rutina.nombre)
                    .font(.system(size: 16, weight: .bold)).foregroundColor(.appText)
                Text(rutina.ejercicios.isEmpty
                     ? "Sin ejercicios aún"
                     : "\(rutina.ejercicios.count) ejercicio\(rutina.ejercicios.count != 1 ? "s" : "")")
                    .font(.system(size: 13)).foregroundColor(.appMuted)
            }
            Spacer()
            Image(systemName: "chevron.right")
                .font(.system(size: 14, weight: .semibold)).foregroundColor(.appMuted)
        }
        .padding(16).cardStyle()
    }
}
