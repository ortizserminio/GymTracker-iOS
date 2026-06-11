import SwiftUI

struct EjercicioCard: View {
    @EnvironmentObject var store: DataStore
    @Binding var ejercicio: EjercicioEntrenamiento
    let ultSeries: [Serie]
    let esUltimo: Bool
    let canDelete: Bool
    let onDelete: () -> Void
    let onMoveUp: (() -> Void)?
    let onMoveDown: (() -> Void)?
    let onSerieCompletada: () -> Void  // trigger rest timer

    private func esPR(serie: Serie) -> Bool {
        guard serie.completada else { return false }
        let p = Double(serie.peso.replacingOccurrences(of: ",", with: ".")) ?? 0
        let r = Double(serie.reps) ?? 0
        guard p > 0, r > 0 else { return false }
        let actual = p * r
        let mejor = store.mejorMarca(
            ejercicioRutinaId: ejercicio.ejercicioRutinaId,
            nombre: ejercicio.nombre
        )
        return actual > mejor && mejor > 0
    }

    private var volumenEjercicio: Double {
        ejercicio.series.filter { $0.completada }.reduce(0.0) {
            let p = Double($1.peso.replacingOccurrences(of: ",", with: ".")) ?? 0
            let r = Double($1.reps) ?? 0
            return $0 + p * r
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Header
            HStack(alignment: .center, spacing: 8) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(ejercicio.nombre)
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(.appText)
                    if let g = ejercicio.grupoMuscular {
                        Text(g.displayNombre)
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundColor(Color.brandFg)
                            .padding(.horizontal, 6).padding(.vertical, 2)
                            .background(Color.brandLight).cornerRadius(6)
                    }
                }
                Spacer()
                // Volumen
                if volumenEjercicio > 0 {
                    Text(String(format: "%.0f kg", volumenEjercicio))
                        .font(.system(size: 11, weight: .bold))
                        .foregroundColor(Color.brandFg)
                        .padding(.horizontal, 8).padding(.vertical, 3)
                        .background(Color.brandLight).cornerRadius(10)
                }
                if let up = onMoveUp {
                    Button(action: up) {
                        Image(systemName: "chevron.up")
                            .font(.system(size: 13, weight: .bold))
                            .foregroundColor(Color.brandFg)
                            .frame(width: 32, height: 32)
                            .background(Color.brandLight).cornerRadius(8)
                    }
                }
                if let down = onMoveDown {
                    Button(action: down) {
                        Image(systemName: "chevron.down")
                            .font(.system(size: 13, weight: .bold))
                            .foregroundColor(Color.brandFg)
                            .frame(width: 32, height: 32)
                            .background(Color.brandLight).cornerRadius(8)
                    }
                }
            }

            // Sesión anterior
            if !ultSeries.isEmpty {
                VStack(alignment: .leading, spacing: 6) {
                    Text("SESIÓN ANTERIOR")
                        .font(.system(size: 10, weight: .bold))
                        .foregroundColor(Color.brandFg)
                        .tracking(0.8)
                    ForEach(Array(ultSeries.enumerated()), id: \.element.id) { i, s in
                        HStack(spacing: 8) {
                            Text("Serie \(i+1)")
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundColor(.appMuted)
                                .frame(width: 52, alignment: .leading)
                            Text("\(s.peso) kg")
                                .font(.system(size: 13, weight: .bold))
                                .foregroundColor(.appText)
                            Text("×").font(.system(size: 12)).foregroundColor(.appMuted)
                            Text("\(s.reps) reps")
                                .font(.system(size: 13, weight: .bold))
                                .foregroundColor(.appText)
                        }
                    }
                }
                .padding(10)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color.brandLight).cornerRadius(10)
            }

            // Cabecera columnas
            HStack {
                Text("Serie")
                    .font(.system(size: 11, weight: .bold))
                    .foregroundColor(.appMuted)
                    .frame(width: 44)
                Spacer()
                Text("KG")
                    .font(.system(size: 11, weight: .bold))
                    .foregroundColor(.appMuted)
                    .frame(width: 80)
                Spacer()
                Text("REPS")
                    .font(.system(size: 11, weight: .bold))
                    .foregroundColor(.appMuted)
                    .frame(width: 80)
                Color.clear.frame(width: 36)
            }

            // Series (swipe-to-delete on each row)
            ForEach(Array(ejercicio.series.indices), id: \.self) { i in
                SwipeToDelete(
                    canDelete: ejercicio.series.count > 1,
                    onDelete: {
                        Haptic.notificacion(.warning)
                        ejercicio.series.remove(at: i)
                    }
                ) {
                    SerieRow(
                        serie: Binding(
                            get: { ejercicio.series[i] },
                            set: { ejercicio.series[i] = $0 }
                        ),
                        numero: i + 1,
                        ultSerie: i < ultSeries.count ? ultSeries[i] : nil,
                        esPR: esPR(serie: ejercicio.series[i]),
                        onCompletada: onSerieCompletada
                    )
                    .background(Color.appCard)
                }
            }
            .transaction { $0.animation = nil }

            // Añadir serie
            Button {
                ejercicio.series.append(Serie(peso: "", reps: "", completada: false))
                Haptic.impacto(.light)
            } label: {
                HStack(spacing: 6) {
                    Image(systemName: "plus")
                    Text("Añadir serie")
                }
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(Color.brandFg)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 10)
                .background(Color.brandLight).cornerRadius(10)
            }

            // Fila inferior: Superserie + Borrar
            if !esUltimo || canDelete {
                HStack(spacing: 8) {
                    if !esUltimo {
                        Button {
                            ejercicio.vinculadoConSiguiente.toggle()
                            Haptic.seleccion()
                        } label: {
                            HStack(spacing: 6) {
                                Image(systemName: ejercicio.vinculadoConSiguiente
                                      ? "link.circle.fill" : "link.circle")
                                    .font(.system(size: 14))
                                Text(ejercicio.vinculadoConSiguiente ? "Superserie ✓" : "Superserie")
                                    .font(.system(size: 13, weight: .semibold))
                            }
                            .foregroundColor(ejercicio.vinculadoConSiguiente ? .white : Color.brandFg)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 10)
                            .background(ejercicio.vinculadoConSiguiente ? Color.brand : Color.brandLight)
                            .cornerRadius(10)
                        }
                    }
                    if canDelete {
                        Button {
                            Haptic.notificacion(.warning)
                            onDelete()
                        } label: {
                            HStack(spacing: 5) {
                                Image(systemName: "trash").font(.system(size: 13))
                                if esUltimo {
                                    Text("Borrar ejercicio")
                                        .font(.system(size: 13, weight: .semibold))
                                }
                            }
                            .foregroundColor(.white)
                            .padding(.horizontal, esUltimo ? 0 : 14)
                            .padding(.vertical, 10)
                            .frame(maxWidth: esUltimo ? .infinity : nil)
                            .background(Color.danger).cornerRadius(10)
                        }
                    }
                }
            }
        }
        .padding(16).cardStyle()
        .padding(.horizontal, 20)
    }
}
