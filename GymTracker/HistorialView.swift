import SwiftUI

struct HistorialView: View {
    @EnvironmentObject var store: DataStore
    @State private var modoCalendario = false

    var body: some View {
        VStack(spacing: 0) {
            HStack(alignment: .top) {
                PageHeader(
                    titulo: "Historial",
                    subtitulo: "\(store.entrenamientos.count) entrenamiento\(store.entrenamientos.count != 1 ? "s" : "")"
                )
                Spacer()
                HStack(spacing: 4) {
                    toggleBtn(icon: "list.bullet", activo: !modoCalendario) { modoCalendario = false }
                    toggleBtn(icon: "calendar", activo: modoCalendario) { modoCalendario = true }
                }
                .padding(.top, 12).padding(.trailing, 20)
            }

            if modoCalendario {
                CalendarioView()
            } else {
                ListaHistorialView()
            }
        }
        .background(Color.appBg.ignoresSafeArea())
        .navigationTitle("")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func toggleBtn(icon: String, activo: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: icon)
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(activo ? .white : .appMuted)
                .frame(width: 36, height: 36)
                .background(activo ? Color.brand : Color.appBg)
                .cornerRadius(8)
        }
    }
}

// MARK: - Lista con borrado
struct ListaHistorialView: View {
    @EnvironmentObject var store: DataStore
    @State private var expanded: Set<String> = []
    @State private var borrarTarget: Entrenamiento?
    @State private var busqueda = ""

    private var entrenamientosFiltrados: [Entrenamiento] {
        let q = busqueda.trimmingCharacters(in: .whitespaces).lowercased()
        guard !q.isEmpty else { return store.entrenamientos }
        return store.entrenamientos.filter {
            $0.rutinaNombre.lowercased().contains(q) ||
            ($0.gimnasioNombre?.lowercased().contains(q) ?? false)
        }
    }

    var body: some View {
        Group {
            if store.entrenamientos.isEmpty {
                VStack(spacing: 8) {
                    Spacer()
                    Text("📋").font(.system(size: 60))
                    Text("Sin entrenamientos")
                        .font(.system(size: 20, weight: .bold)).foregroundColor(.appText)
                    Text("Completa tu primer entrenamiento")
                        .font(.system(size: 14)).foregroundColor(.appMuted)
                    Spacer()
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                VStack(spacing: 0) {
                    // Barra de búsqueda
                    HStack(spacing: 10) {
                        Image(systemName: "magnifyingglass").foregroundColor(.appMuted)
                        TextField("Buscar por rutina o gimnasio...", text: $busqueda)
                            .foregroundColor(.appText)
                        if !busqueda.isEmpty {
                            Button { busqueda = "" } label: {
                                Image(systemName: "xmark.circle.fill")
                                    .foregroundColor(.appMuted)
                            }
                        }
                    }
                    .padding(12)
                    .background(Color.appCard).cornerRadius(12)
                    .shadow(color: .black.opacity(0.04), radius: 3, y: 1)
                    .padding(.horizontal, 20).padding(.vertical, 8)

                    List {
                        ForEach(entrenamientosFiltrados) { e in
                            EntrenamientoCard(
                                entrenamiento: e,
                                isExpanded: expanded.contains(e.id)
                            ) {
                                if expanded.contains(e.id) { expanded.remove(e.id) }
                                else { expanded.insert(e.id) }
                            }
                            .listRowInsets(EdgeInsets(top: 6, leading: 20, bottom: 6, trailing: 20))
                            .listRowBackground(Color.clear)
                            .listRowSeparator(.hidden)
                            .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                                Button(role: .destructive) {
                                    borrarTarget = e
                                } label: {
                                    Label("Borrar", systemImage: "trash")
                                }
                            }
                        }
                    }
                    .listStyle(.plain)
                    .scrollContentBackground(.hidden)
                }
            }
        }
        .confirmationDialog(
            "¿Eliminar este entrenamiento?",
            isPresented: Binding(
                get: { borrarTarget != nil },
                set: { if !$0 { borrarTarget = nil } }
            ),
            titleVisibility: .visible
        ) {
            Button("Eliminar", role: .destructive) {
                if let e = borrarTarget { store.eliminarEntrenamiento(e.id) }
                borrarTarget = nil
            }
            Button("Cancelar", role: .cancel) { borrarTarget = nil }
        } message: {
            if let e = borrarTarget {
                Text(e.rutinaNombre + " · " + e.fecha.formatted(.dateTime.day().month().year().locale(Locale(identifier: "es_ES"))))
            }
        }
    }
}

// MARK: - Card
struct EntrenamientoCard: View {
    let entrenamiento: Entrenamiento
    let isExpanded: Bool
    let onToggle: () -> Void

    private var dateStr: String {
        let df = DateFormatter()
        df.locale = Locale(identifier: "es_ES")
        df.dateFormat = "EEEE, d MMM yyyy"
        return df.string(from: entrenamiento.fecha).capitalized
    }

    private var volumenSesion: Double {
        entrenamiento.ejercicios.reduce(0) { $0 + $1.volumen }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Button(action: onToggle) {
                HStack(spacing: 12) {
                    RoundedRectangle(cornerRadius: 10)
                        .fill(Color.brandLight).frame(width: 44, height: 44)
                        .overlay(
                            Image(systemName: "figure.strengthtraining.traditional")
                                .font(.system(size: 18)).foregroundColor(Color.brand)
                        )

                    VStack(alignment: .leading, spacing: 2) {
                        Text(entrenamiento.rutinaNombre)
                            .font(.system(size: 16, weight: .bold)).foregroundColor(.appText)
                        Text(dateStr)
                            .font(.system(size: 13)).foregroundColor(.appMuted)
                        HStack(spacing: 8) {
                            if let gym = entrenamiento.gimnasioNombre {
                                Text(gym).font(.system(size: 12)).foregroundColor(Color.brand)
                            }
                            if volumenSesion > 0 {
                                Text(String(format: "%.0f kg vol.", volumenSesion))
                                    .font(.system(size: 12, weight: .semibold))
                                    .foregroundColor(Color.brandFg)
                                    .padding(.horizontal, 6).padding(.vertical, 1)
                                    .background(Color.brandLight).cornerRadius(6)
                            }
                        }
                    }
                    Spacer()
                    Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                        .font(.system(size: 14)).foregroundColor(.appMuted)
                }
                .padding(16)
            }
            .buttonStyle(.plain)

            if isExpanded {
                Divider().padding(.horizontal, 16)
                VStack(spacing: 8) {
                    ForEach(entrenamiento.ejercicios) { ej in
                        VStack(alignment: .leading, spacing: 4) {
                            Text(ej.nombre)
                                .font(.system(size: 14, weight: .semibold)).foregroundColor(.appText)
                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 6) {
                                    ForEach(ej.series) { s in
                                        let textoDrops = s.drops.map { "→\($0.peso)×\($0.reps)" }.joined()
                                        Text("\(s.peso)×\(s.reps)" + textoDrops)
                                            .font(.system(size: 12)).foregroundColor(Color.brand)
                                            .padding(.horizontal, 8).padding(.vertical, 3)
                                            .background(Color.brandLight).cornerRadius(20)
                                    }
                                }
                            }
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }
                }
                .padding(16)
            }
        }
        .cardStyle()
    }
}

// MARK: - Fase del ciclo
enum FaseCiclo {
    case regla, fuerte, debil, neutro
    var color: Color? {
        switch self {
        case .regla:  return Color(hex: "#EF4444")
        case .fuerte: return Color(hex: "#22C55E")
        case .debil:  return Color(hex: "#F97316")
        case .neutro: return nil
        }
    }
    var emoji: String {
        switch self {
        case .regla:  return "🔴"
        case .fuerte: return "💚"
        case .debil:  return "🟠"
        case .neutro: return ""
        }
    }
    var nombre: String {
        switch self {
        case .regla:  return "Período"
        case .fuerte: return "Semana fuerte"
        case .debil:  return "Semana previa al período"
        case .neutro: return ""
        }
    }
    var descripcion: String {
        switch self {
        case .regla:  return "Durante la menstruación el cuerpo puede tener menos energía. Escúchate."
        case .fuerte: return "Semana de pico de fuerza: estrógenos altos, recuperación rápida. ¡A tope!"
        case .debil:  return "Semana previa a la regla. Puede haber retención y menos energía. Ajusta la carga."
        case .neutro: return "Fase folicular/lútea media. Rendimiento estable."
        }
    }
}

// MARK: - Calendario
struct CalendarioView: View {
    @EnvironmentObject var store: DataStore
    @AppStorage("esMujer") var esMujer = false
    @AppStorage("cicloUltimaRegla") var cicloUltimaReglaStr = ""
    @AppStorage("cicloDuracion") var cicloDuracion = 28
    @AppStorage("cicloDuracionRegla") var cicloDuracionRegla = 5

    @State private var mesActual = Date()
    @State private var diaSeleccionado: Date?

    private let cal = Calendar.current
    private let diasSemana = ["L", "M", "X", "J", "V", "S", "D"]
    private let dfKey: DateFormatter = { let f = DateFormatter(); f.dateFormat = "yyyy-MM-dd"; return f }()

    private var diasConEntreno: Set<String> {
        Set(store.entrenamientos.map { dfKey.string(from: $0.fecha) })
    }

    private var entrenosDelDia: [Entrenamiento] {
        guard let d = diaSeleccionado else { return [] }
        return store.entrenamientos.filter { cal.isDate($0.fecha, inSameDayAs: d) }
    }

    // Día de inicio de ciclo más cercano antes o en la fecha dada
    private func faseCiclo(para fecha: Date) -> FaseCiclo {
        guard esMujer, !cicloUltimaReglaStr.isEmpty,
              let ref = dfKey.date(from: cicloUltimaReglaStr) else { return .neutro }
        let diff = cal.dateComponents([.day], from: ref, to: fecha).day ?? 0
        let mod = ((diff % cicloDuracion) + cicloDuracion) % cicloDuracion
        let dia = mod + 1  // 1-based day in cycle
        if dia <= cicloDuracionRegla             { return .regla }
        if dia <= cicloDuracionRegla + 7         { return .fuerte }
        if dia >= cicloDuracion - 6              { return .debil }
        return .neutro
    }

    // Próximo período
    private var proximoInicioPeriodo: Date? {
        guard esMujer, !cicloUltimaReglaStr.isEmpty,
              let ref = dfKey.date(from: cicloUltimaReglaStr) else { return nil }
        let hoy = cal.startOfDay(for: Date())
        let diff = cal.dateComponents([.day], from: ref, to: hoy).day ?? 0
        let mod = ((diff % cicloDuracion) + cicloDuracion) % cicloDuracion
        let daysLeft = cicloDuracion - mod
        return cal.date(byAdding: .day, value: daysLeft, to: hoy)
    }

    private var faseDiaSeleccionado: FaseCiclo {
        guard let d = diaSeleccionado else { return .neutro }
        return faseCiclo(para: d)
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                // Navegación mes
                HStack {
                    navBtn("chevron.left") {
                        mesActual = cal.date(byAdding: .month, value: -1, to: mesActual) ?? mesActual
                    }
                    Spacer()
                    Text(mesStr).font(.system(size: 18, weight: .bold)).foregroundColor(.appText)
                    Spacer()
                    navBtn("chevron.right") {
                        mesActual = cal.date(byAdding: .month, value: 1, to: mesActual) ?? mesActual
                    }
                }
                .padding(.horizontal, 20)

                // Cuadrícula calendario
                VStack(spacing: 8) {
                    HStack(spacing: 0) {
                        ForEach(diasSemana, id: \.self) { d in
                            Text(d).font(.system(size: 12, weight: .bold)).foregroundColor(.appMuted)
                                .frame(maxWidth: .infinity)
                        }
                    }
                    let grid = buildGrid()
                    LazyVGrid(
                        columns: Array(repeating: GridItem(.flexible(), spacing: 0), count: 7),
                        spacing: 4
                    ) {
                        ForEach(0..<grid.count, id: \.self) { i in
                            if let fecha = grid[i] {
                                DiaCal(
                                    fecha: fecha,
                                    tieneEntreno: diasConEntreno.contains(dfKey.string(from: fecha)),
                                    esHoy: cal.isDateInToday(fecha),
                                    seleccionado: diaSeleccionado.map { cal.isDate($0, inSameDayAs: fecha) } ?? false,
                                    fase: esMujer ? faseCiclo(para: fecha) : .neutro
                                ) { diaSeleccionado = fecha }
                            } else {
                                Color.clear.frame(height: 44)
                            }
                        }
                    }

                    // Leyenda ciclo
                    if esMujer && !cicloUltimaReglaStr.isEmpty {
                        HStack(spacing: 12) {
                            leyendaItem(color: Color(hex: "#EF4444"), label: "Período")
                            leyendaItem(color: Color(hex: "#22C55E"), label: "Semana fuerte")
                            leyendaItem(color: Color(hex: "#F97316"), label: "Semana débil")
                        }
                        .padding(.top, 4)
                    }
                }
                .padding(16).cardStyle()
                .padding(.horizontal, 20)

                // Bloque próximo período
                if esMujer, !cicloUltimaReglaStr.isEmpty, let prox = proximoInicioPeriodo {
                    let df2 = DateFormatter()
                    let _ = { df2.locale = Locale(identifier: "es_ES"); df2.dateFormat = "d MMM" }()
                    let diasFalta = cal.dateComponents([.day], from: cal.startOfDay(for: Date()), to: prox).day ?? 0
                    HStack(spacing: 12) {
                        ZStack {
                            RoundedRectangle(cornerRadius: 10)
                                .fill(Color(hex: "#EF4444").opacity(0.15))
                                .frame(width: 44, height: 44)
                            Text("🗓️").font(.system(size: 22))
                        }
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Próximo período estimado")
                                .font(.system(size: 13, weight: .semibold)).foregroundColor(.appText)
                            Text("\(df2.string(from: prox)) · en \(diasFalta) día\(diasFalta != 1 ? "s" : "")")
                                .font(.system(size: 12)).foregroundColor(Color(hex: "#EF4444"))
                        }
                        Spacer()
                    }
                    .padding(14)
                    .background(Color.appCard).cornerRadius(14)
                    .shadow(color: .black.opacity(0.05), radius: 4, y: 2)
                    .padding(.horizontal, 20)
                }

                // Info fase día seleccionado
                if esMujer, !cicloUltimaReglaStr.isEmpty, diaSeleccionado != nil,
                   faseDiaSeleccionado != .neutro {
                    let fase = faseDiaSeleccionado
                    HStack(spacing: 12) {
                        ZStack {
                            RoundedRectangle(cornerRadius: 10)
                                .fill((fase.color ?? Color.brand).opacity(0.15))
                                .frame(width: 44, height: 44)
                            Text(fase.emoji).font(.system(size: 22))
                        }
                        VStack(alignment: .leading, spacing: 2) {
                            Text(fase.nombre)
                                .font(.system(size: 13, weight: .semibold)).foregroundColor(.appText)
                            Text(fase.descripcion)
                                .font(.system(size: 12)).foregroundColor(.appMuted)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        Spacer()
                    }
                    .padding(14)
                    .background(Color.appCard).cornerRadius(14)
                    .shadow(color: .black.opacity(0.05), radius: 4, y: 2)
                    .padding(.horizontal, 20)
                }

                // Entrenamientos del día seleccionado
                ForEach(entrenosDelDia) { e in
                    EntrenamientoCard(entrenamiento: e, isExpanded: false, onToggle: {})
                        .padding(.horizontal, 20)
                }
            }
            .padding(.bottom, 40)
        }
    }

    private var mesStr: String {
        let df = DateFormatter(); df.locale = Locale(identifier: "es_ES"); df.dateFormat = "MMMM yyyy"
        return df.string(from: mesActual).capitalized
    }

    private func navBtn(_ icon: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: icon).font(.system(size: 16, weight: .semibold)).foregroundColor(Color.brand)
                .frame(width: 36, height: 36).background(Color.brandLight).cornerRadius(8)
        }
    }

    private func leyendaItem(color: Color, label: String) -> some View {
        HStack(spacing: 4) {
            Circle().fill(color).frame(width: 8, height: 8)
            Text(label).font(.system(size: 10)).foregroundColor(.appMuted)
        }
    }

    private func buildGrid() -> [Date?] {
        let comps = cal.dateComponents([.year, .month], from: mesActual)
        let primerDia = cal.date(from: comps)!
        let count = cal.range(of: .day, in: .month, for: mesActual)!.count
        var offset = cal.component(.weekday, from: primerDia) - 2
        if offset < 0 { offset = 6 }
        var grid: [Date?] = Array(repeating: nil, count: offset)
        for d in 1...count { grid.append(cal.date(byAdding: .day, value: d - 1, to: primerDia)) }
        while grid.count % 7 != 0 { grid.append(nil) }
        return grid
    }
}

struct DiaCal: View {
    let fecha: Date
    let tieneEntreno: Bool
    let esHoy: Bool
    let seleccionado: Bool
    let fase: FaseCiclo
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            VStack(spacing: 2) {
                ZStack {
                    // Fondo de fase del ciclo (sutil, debajo del círculo de selección)
                    if !seleccionado, let fc = fase.color {
                        Circle().fill(fc.opacity(0.18)).frame(width: 32, height: 32)
                    }
                    Text("\(Calendar.current.component(.day, from: fecha))")
                        .font(.system(size: 14, weight: esHoy ? .bold : .regular))
                        .foregroundColor(
                            seleccionado ? .white :
                            esHoy ? Color.brand :
                            (fase != .neutro && !seleccionado ? (fase.color ?? .appText) : .appText)
                        )
                        .frame(width: 32, height: 32)
                        .background(
                            Group {
                                if seleccionado { Color.brand }
                                else if esHoy { Color.brandLight }
                                else { Color.clear }
                            }
                        )
                        .clipShape(Circle())
                }
                // Punto inferior: entreno (brand) o fase (si no hay entreno)
                if tieneEntreno {
                    Circle().fill(Color.brand).frame(width: 4, height: 4)
                } else if let fc = fase.color {
                    Circle().fill(fc).frame(width: 4, height: 4)
                } else {
                    Circle().fill(Color.clear).frame(width: 4, height: 4)
                }
            }
            .frame(height: 44)
        }
        .buttonStyle(.plain)
    }
}
