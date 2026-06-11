import SwiftUI

struct SerieRow: View {
    @Binding var serie: Serie
    let numero: Int
    let ultSerie: Serie?
    let esPR: Bool
    let onCompletada: () -> Void  // called when user marks serie as done

    private var dotColor: Color {
        if serie.completada { return .green }
        guard let u = ultSerie,
              let pa = Double(serie.peso.replacingOccurrences(of: ",", with: ".")),
              let ra = Double(serie.reps),
              let pu = Double(u.peso.replacingOccurrences(of: ",", with: ".")),
              let ru = Double(u.reps),
              !serie.peso.isEmpty, !serie.reps.isEmpty, pu > 0, ru > 0
        else { return Color.brand }
        let ratio = (pa * ra) / (pu * ru)
        if ratio >= 1.0 { return .green }
        if ratio >= 0.9 { return Color(hex: "#F59E0B") }
        return .red
    }

    var body: some View {
        VStack(spacing: 6) {
            HStack {
                // Número / check
                Button {
                    Haptic.impacto(serie.completada ? .light : .medium)
                    withAnimation(.spring(response: 0.3)) {
                        serie.completada.toggle()
                    }
                    if serie.completada { onCompletada() }
                } label: {
                    ZStack {
                        Circle()
                            .fill(dotColor.opacity(serie.completada ? 0.2 : 0.12))
                            .frame(width: 32, height: 32)
                        if serie.completada {
                            Image(systemName: "checkmark")
                                .font(.system(size: 13, weight: .bold))
                                .foregroundColor(.green)
                        } else {
                            Text("\(numero)")
                                .font(.system(size: 14, weight: .bold))
                                .foregroundColor(dotColor)
                        }
                    }
                }
                .frame(width: 44)

                Spacer()

                TextField(ultSerie?.peso ?? "0", text: $serie.peso)
                    .foregroundColor(.appText)
                    .keyboardType(.decimalPad)
                    .multilineTextAlignment(.center)
                    .padding(.vertical, 8)
                    .frame(width: 80)
                    .background(serie.completada ? Color.green.opacity(0.1) : Color.appBg)
                    .cornerRadius(8)

                Spacer()

                TextField(ultSerie?.reps ?? "0", text: $serie.reps)
                    .foregroundColor(.appText)
                    .keyboardType(.numberPad)
                    .multilineTextAlignment(.center)
                    .padding(.vertical, 8)
                    .frame(width: 80)
                    .background(serie.completada ? Color.green.opacity(0.1) : Color.appBg)
                    .cornerRadius(8)

                // Dropset button
                Button { serie.drops.append(Drop(peso: "", reps: "")) } label: {
                    Image(systemName: "arrow.down.to.line")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(serie.drops.isEmpty ? .appMuted : Color.brandFg)
                        .frame(width: 36, height: 36)
                        .background(serie.drops.isEmpty ? Color.appBg : Color.brandLight)
                        .cornerRadius(8)
                }
            }

            // PR badge
            if esPR && serie.completada {
                HStack(spacing: 4) {
                    Text("🏆 ¡Nuevo récord personal!")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundColor(Color(hex: "#F59E0B"))
                }
                .padding(.horizontal, 8).padding(.vertical, 3)
                .background(Color(hex: "#F59E0B").opacity(0.12))
                .cornerRadius(8)
                .transition(.scale.combined(with: .opacity))
            }

            // Drops
            ForEach(serie.drops.indices, id: \.self) { di in
                HStack(spacing: 0) {
                    VStack(spacing: 0) {
                        Rectangle().fill(Color.brand.opacity(0.35)).frame(width: 2)
                        Image(systemName: "arrowtriangle.down.fill")
                            .font(.system(size: 7))
                            .foregroundColor(Color.brand.opacity(0.5))
                    }
                    .frame(width: 44, height: 38)
                    Spacer()
                    TextField("0", text: Binding(
                        get: { serie.drops[di].peso },
                        set: { serie.drops[di].peso = $0 }
                    ))
                    .foregroundColor(.appText)
                    .keyboardType(.decimalPad)
                    .multilineTextAlignment(.center)
                    .padding(.vertical, 8).frame(width: 80)
                    .background(Color.brandLight).cornerRadius(8)
                    Spacer()
                    TextField("0", text: Binding(
                        get: { serie.drops[di].reps },
                        set: { serie.drops[di].reps = $0 }
                    ))
                    .foregroundColor(.appText)
                    .keyboardType(.numberPad)
                    .multilineTextAlignment(.center)
                    .padding(.vertical, 8).frame(width: 80)
                    .background(Color.brandLight).cornerRadius(8)
                    Button { serie.drops.remove(at: di) } label: {
                        Image(systemName: "minus.circle.fill")
                            .font(.system(size: 18))
                            .foregroundColor(Color.danger.opacity(0.8))
                            .frame(width: 36)
                    }
                }
            }
            .transaction { $0.animation = nil }
        }
    }
}
