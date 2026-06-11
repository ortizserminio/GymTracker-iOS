import SwiftUI

// MARK: - GymSelectorSheet
struct GymSelectorSheet: View {
    @EnvironmentObject var store: DataStore
    @Binding var seleccionado: Gimnasio?
    let onDone: () -> Void

    @State private var newName = ""
    @State private var renameTarget: Gimnasio?
    @State private var renameText = ""

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                if store.gimnasios.isEmpty {
                    Text("No hay gimnasios. Crea uno abajo.")
                        .foregroundColor(.appMuted).padding(.top, 40)
                }
                List {
                    ForEach(store.gimnasios) { gym in
                        Button {
                            seleccionado = gym; onDone()
                        } label: {
                            HStack {
                                Image(systemName: seleccionado?.id == gym.id
                                      ? "checkmark.circle.fill" : "circle")
                                    .foregroundColor(Color.brand)
                                Text(gym.nombre)
                                    .font(.system(size: 16, weight: .semibold))
                                    .foregroundColor(.appText)
                                Spacer()
                            }
                            .padding(.vertical, 4)
                        }
                        .swipeActions(edge: .leading, allowsFullSwipe: false) {
                            Button { renameTarget = gym; renameText = gym.nombre } label: {
                                Label("Editar", systemImage: "pencil")
                            }.tint(.blue)
                        }
                        .swipeActions(edge: .trailing) {
                            Button(role: .destructive) {
                                store.eliminarGimnasio(gym.id)
                            } label: {
                                Label("Eliminar", systemImage: "trash")
                            }
                        }
                        .listRowBackground(Color.appCard)
                        .listRowSeparator(.hidden)
                    }
                }
                .listStyle(.plain)
                .scrollContentBackground(.hidden)

                HStack(spacing: 10) {
                    TextField("Nuevo gimnasio...", text: $newName)
                        .foregroundColor(.appText)
                        .padding(.horizontal, 16).padding(.vertical, 12)
                        .background(Color.appCard).cornerRadius(10)
                        .shadow(color: .black.opacity(0.06), radius: 3, y: 2)
                        .onSubmit { crearGym() }
                    Button(action: crearGym) {
                        Text("+").font(.system(size: 22)).foregroundColor(.white)
                            .frame(width: 44, height: 44)
                            .background(Color.brand).cornerRadius(10)
                    }
                }
                .padding(20)
            }
            .background(Color.appBg.ignoresSafeArea())
            .navigationTitle("Seleccionar gimnasio")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Sin gimnasio") { seleccionado = nil; onDone() }
                        .foregroundColor(.appMuted)
                }
            }
        }
        .sheet(item: $renameTarget) { gym in
            RenombreSheet(texto: $renameText, titulo: "Renombrar gimnasio") {
                var g = gym
                let n = renameText.trimmingCharacters(in: .whitespaces)
                if !n.isEmpty { g.nombre = n; store.guardarGimnasio(g) }
                renameTarget = nil
            } onCancel: { renameTarget = nil }
            .presentationDetents([.height(220)])
        }
    }

    private func crearGym() {
        let n = newName.trimmingCharacters(in: .whitespaces)
        guard !n.isEmpty else { return }
        store.guardarGimnasio(Gimnasio(nombre: n))
        newName = ""
    }
}
