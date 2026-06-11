import SwiftUI

struct DetalleRutinaView: View {
    @EnvironmentObject var store: DataStore
    let rutinaId: String

    @State private var newName = ""
    @State private var renameTarget: EjercicioRutina?
    @State private var editNombre = ""
    @State private var editGrupo: GrupoMuscular? = nil
    @State private var goEntrenar = false
    @State private var modoOrden: EditMode = .inactive

    var rutina: Rutina? { store.rutinas.first { $0.id == rutinaId } }

    var body: some View {
        VStack(spacing: 0) {
            // Botón empezar
            Button { goEntrenar = true } label: {
                HStack(spacing: 10) {
                    Image(systemName: "play.fill")
                    Text("Empezar entrenamiento").font(.system(size: 17, weight: .bold))
                }
                .foregroundColor(.white)
                .frame(maxWidth: .infinity).padding(.vertical, 18)
                .background(Color.brand).cornerRadius(16)
                .shadow(color: Color.brand.opacity(0.4), radius: 8, y: 4)
            }
            .padding(.horizontal, 20).padding(.top, 16).padding(.bottom, 16)

            Text("Ejercicios")
                .font(.system(size: 18, weight: .bold)).foregroundColor(.appText)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 20).padding(.bottom, 10)

            InputRow(texto: $newName, placeholder: "Nuevo ejercicio...") { agregar() }

            if let rutina = rutina {
                if rutina.ejercicios.isEmpty {
                    Spacer()
                    VStack(spacing: 8) {
                        Text("🏃").font(.system(size: 50))
                        Text("Sin ejercicios aún").font(.system(size: 18, weight: .bold)).foregroundColor(.appText)
                        Text("Añade tu primer ejercicio arriba").font(.system(size: 13)).foregroundColor(.appMuted)
                    }
                    Spacer()
                } else {
                    List {
                        ForEach(Array(rutina.ejercicios.enumerated()), id: \.element.id) { index, ej in
                            EjercicioRutinaRow(ej: ej, index: index) { eliminar(ej) }
                                .swipeActions(edge: .leading, allowsFullSwipe: false) {
                                    Button {
                                        renameTarget = ej
                                        editNombre = ej.nombre
                                        editGrupo = ej.grupoMuscular
                                    } label: { Label("Editar", systemImage: "pencil") }
                                        .tint(.blue)
                                }
                                .listRowInsets(EdgeInsets(top: 5, leading: 20, bottom: 5, trailing: 20))
                                .listRowBackground(Color.clear)
                                .listRowSeparator(.hidden)
                        }
                        .onMove { from, to in
                            var r = rutina
                            r.ejercicios.move(fromOffsets: from, toOffset: to)
                            store.guardarRutina(r)
                        }
                    }
                    .listStyle(.plain)
                    .scrollContentBackground(.hidden)
                    .environment(\.editMode, $modoOrden)
                }
            }
        }
        .background(Color.appBg.ignoresSafeArea())
        .navigationTitle(rutina?.nombre ?? "")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button {
                    withAnimation { modoOrden = modoOrden == .active ? .inactive : .active }
                } label: {
                    Text(modoOrden == .active ? "Listo" : "Ordenar")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundColor(Color.brand)
                }
            }
        }
        .navigationDestination(isPresented: $goEntrenar) {
            if let r = rutina { EntrenarView(rutina: r) }
        }
        .sheet(item: $renameTarget) { ej in
            EjercicioEditSheet(nombre: $editNombre, grupo: $editGrupo) {
                guard var r = rutina,
                      let i = r.ejercicios.firstIndex(where: { $0.id == ej.id }) else { return }
                let n = editNombre.trimmingCharacters(in: .whitespaces)
                if !n.isEmpty {
                    r.ejercicios[i].nombre = n
                    r.ejercicios[i].grupoMuscular = editGrupo
                    store.guardarRutina(r)
                }
                renameTarget = nil
            } onCancel: { renameTarget = nil }
            .presentationDetents([.height(400)])
            .presentationDragIndicator(.visible)
        }
    }

    private func agregar() {
        let n = newName.trimmingCharacters(in: .whitespaces)
        guard !n.isEmpty, var r = rutina else { return }
        r.ejercicios.append(EjercicioRutina(nombre: n))
        store.guardarRutina(r)
        newName = ""
    }

    private func eliminar(_ ej: EjercicioRutina) {
        guard var r = rutina else { return }
        r.ejercicios.removeAll { $0.id == ej.id }
        store.guardarRutina(r)
    }
}

// MARK: - Edit sheet con nombre + grupo muscular
struct EjercicioEditSheet: View {
    @Binding var nombre: String
    @Binding var grupo: GrupoMuscular?
    let onSave: () -> Void
    let onCancel: () -> Void

    private let cols = Array(repeating: GridItem(.flexible(), spacing: 8), count: 4)

    var body: some View {
        VStack(spacing: 20) {
            Text("Editar ejercicio")
                .font(.system(size: 18, weight: .bold)).foregroundColor(.appText)

            TextField("Nombre del ejercicio", text: $nombre)
                .foregroundColor(.appText)
                .padding(12)
                .overlay(RoundedRectangle(cornerRadius: 10).stroke(Color.brand, lineWidth: 1.5))
                .cornerRadius(10)

            VStack(alignment: .leading, spacing: 10) {
                Text("Grupo muscular")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundColor(.appMuted).textCase(.uppercase).tracking(0.5)

                LazyVGrid(columns: cols, spacing: 8) {
                    ForEach(GrupoMuscular.allCases, id: \.self) { g in
                        Button {
                            grupo = grupo == g ? nil : g
                        } label: {
                            Text(g.displayNombre)
                                .font(.system(size: 11, weight: .semibold))
                                .foregroundColor(grupo == g ? .white : .appMuted)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 7)
                                .background(grupo == g ? Color.brand : Color.appCard)
                                .cornerRadius(8)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 8)
                                        .stroke(grupo == g ? Color.brand : Color.appBorder, lineWidth: 1.5)
                                )
                        }
                    }
                }
            }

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

// MARK: - Fila ejercicio en rutina
struct EjercicioRutinaRow: View {
    let ej: EjercicioRutina
    let index: Int
    let onDelete: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            Circle()
                .fill(Color.brandLight).frame(width: 32, height: 32)
                .overlay(Text("\(index+1)").font(.system(size: 14, weight: .bold)).foregroundColor(Color.brandFg))

            VStack(alignment: .leading, spacing: 3) {
                Text(ej.nombre)
                    .font(.system(size: 15, weight: .semibold)).foregroundColor(.appText)
                if let g = ej.grupoMuscular {
                    Text(g.displayNombre)
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundColor(Color.brandFg)
                        .padding(.horizontal, 7).padding(.vertical, 2)
                        .background(Color.brandLight).cornerRadius(6)
                }
            }

            Spacer()

            Button(action: onDelete) {
                Image(systemName: "trash")
                    .font(.system(size: 14)).foregroundColor(.white)
                    .frame(width: 36, height: 36)
                    .background(Color.danger).clipShape(Circle())
            }
            .buttonStyle(.plain)
        }
        .padding(16).cardStyle()
    }
}
