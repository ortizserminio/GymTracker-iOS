import SwiftUI
import Charts

private let COMPUESTOS = ["sentadilla", "peso muerto", "press de banca", "press inclinado",
                          "press plano", "press decline", "press militar", "dominadas",
                          "remo", "fondos", "hip thrust", "prensa", "jalón", "jalon"]

private func esCompuesto(_ nombre: String) -> Bool {
    let n = nombre.lowercased()
    return COMPUESTOS.contains { n.contains($0) }
}

struct PuntoProgreso: Identifiable {
    let id = UUID()
    let fecha: Date
    let pesoMax: Double
    let series: Int
    let volumen: Double
    let esPR: Bool
}

// MARK: - ProgresoView (contenedor con segmentos)
struct ProgresoView: View {
    @State private var segmento = 0   // 0 = Ejercicios, 1 = Volumen, 2 = Peso corporal

    private var subtitulo: String {
        switch segmento {
        case 1:  return "Series semanales por grupo muscular"
        case 2:  return "Control de peso corporal"
        default: return "Evolución de tu peso máximo"
        }
    }

    var body: some View {
        VStack(spacing: 0) {
            PageHeader(titulo: "Progreso", subtitulo: subtitulo)

            Picker("", selection: $segmento) {
                Text("Ejercicios").tag(0)
                Text("Volumen").tag(1)
                Text("Peso").tag(2)
            }
            .pickerStyle(.segmented)
            .padding(.horizontal, 20).padding(.bottom, 12)

            switch segmento {
            case 1:  VolumenSemanalView()
            case 2:  PesoCorpView()
            default: EjerciciosProgresoView()
            }
        }
        .background(Color.appBg.ignoresSafeArea())
        .navigationTitle("")
        .navigationBarTitleDisplayMode(.inline)
    }
}

// MARK: - Modelos de detalle de volumen
private struct EjercicioVolumen: Identifiable {
    let id = UUID()
    let nombre: String
    let series: Int
}
private struct GrupoVolumen: Identifiable {
    let id = UUID()
    let grupo: GrupoMuscular
    let totalSeries: Int
    let ejercicios: [EjercicioVolumen]  // ordenados por series desc
}

// MARK: - Volumen semanal por grupo muscular
struct VolumenSemanalView: View {
    @EnvironmentObject var store: DataStore
    @State private var semanaOffset = 0
    @State private var expandidos: Set<GrupoMuscular> = []

    private let cal: Calendar = {
        var c = Calendar(identifier: .iso8601)
        c.locale = Locale(identifier: "es_ES")
        return c
    }()

    private var inicioSemana: Date {
        let base = cal.date(byAdding: .weekOfYear, value: semanaOffset, to: Date()) ?? Date()
        return cal.dateInterval(of: .weekOfYear, for: base)?.start ?? base
    }
    private var finSemana: Date {
        cal.date(byAdding: .second, value: 7 * 86400 - 1, to: inicioSemana) ?? inicioSemana
    }
    private var sesionesEnSemana: [Entrenamiento] {
        store.entrenamientos.filter { $0.fecha >= inicioSemana && $0.fecha <= finSemana }
    }

    // Agrupa ejercicios por grupo muscular con desglose por ejercicio
    private var detalles: [GrupoVolumen] {
        // mapa: grupo → [nombreEjercicio: seriesCount]
        var mapa: [GrupoMuscular: [String: Int]] = [:]
        for sesion in sesionesEnSemana {
            for ej in sesion.ejercicios {
                let grupo = ej.grupoMuscular
                    ?? BibliotecaEjercicios.detectarGrupo(ej.nombre)
                guard let g = grupo else { continue }
                let completadas = ej.series.filter { $0.completada }.count
                let count = completadas > 0 ? completadas : ej.series.count
                mapa[g, default: [:]][ej.nombre, default: 0] += count
            }
        }
        return GrupoMuscular.allCases.compactMap { g -> GrupoVolumen? in
            guard let ejMap = mapa[g], !ejMap.isEmpty else { return nil }
            let total = ejMap.values.reduce(0, +)
            let ejercicios = ejMap.map { EjercicioVolumen(nombre: $0.key, series: $0.value) }
                .sorted { $0.series > $1.series }
            return GrupoVolumen(grupo: g, totalSeries: total, ejercicios: ejercicios)
        }.sorted { $0.totalSeries > $1.totalSeries }
    }

    private var totalSeries: Int { detalles.reduce(0) { $0 + $1.totalSeries } }
    private var maxSeries: Int { detalles.map { $0.totalSeries }.max() ?? 1 }

    private var rangoStr: String {
        let df = DateFormatter(); df.locale = Locale(identifier: "es_ES"); df.dateFormat = "d MMM"
        return "\(df.string(from: inicioSemana)) – \(df.string(from: finSemana))"
    }
    private var labelSemana: String {
        if semanaOffset == 0  { return "Esta semana" }
        if semanaOffset == -1 { return "Semana pasada" }
        return "Hace \(-semanaOffset) semanas"
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {

                // ── Navegador semana ──────────────────────────────────
                HStack {
                    Button { semanaOffset -= 1 } label: {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 16, weight: .semibold)).foregroundColor(Color.brand)
                            .frame(width: 36, height: 36).background(Color.brandLight).cornerRadius(8)
                    }
                    Spacer()
                    VStack(spacing: 2) {
                        Text(labelSemana).font(.system(size: 16, weight: .bold)).foregroundColor(.appText)
                        Text(rangoStr).font(.system(size: 12)).foregroundColor(.appMuted)
                    }
                    Spacer()
                    Button { semanaOffset += 1 } label: {
                        Image(systemName: "chevron.right")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(semanaOffset < 0 ? Color.brand : Color.appMuted)
                            .frame(width: 36, height: 36)
                            .background(semanaOffset < 0 ? Color.brandLight : Color.appCard)
                            .cornerRadius(8)
                    }
                    .disabled(semanaOffset >= 0)
                }
                .padding(.horizontal, 20)

                // ── Tarjetas resumen ──────────────────────────────────
                HStack(spacing: 12) {
                    resumenCard(valor: "\(sesionesEnSemana.count)", label: "Sesiones",
                                icono: "calendar.badge.clock", color: Color.brand)
                    resumenCard(valor: "\(totalSeries)", label: "Series totales",
                                icono: "chart.bar.fill", color: Color(hex: "#7C3AED"))
                }
                .padding(.horizontal, 20)

                // ── Grupos musculares (expandibles) ───────────────────
                if detalles.isEmpty {
                    VStack(spacing: 12) {
                        Text("🏋️").font(.system(size: 56)).padding(.top, 40)
                        Text("Sin datos esta semana")
                            .font(.system(size: 18, weight: .bold)).foregroundColor(.appText)
                        Text("Completa entrenamientos para ver el volumen semanal.")
                            .font(.system(size: 13)).foregroundColor(.appMuted)
                            .multilineTextAlignment(.center).padding(.horizontal, 32)
                    }
                } else {
                    VStack(spacing: 10) {
                        ForEach(detalles) { detalle in
                            grupoCard(detalle: detalle)
                        }
                    }

                    // Leyenda
                    HStack(spacing: 14) {
                        leyendaItem(color: Color(hex: "#22C55E"), label: "≥10 óptimo")
                        leyendaItem(color: Color(hex: "#F97316"), label: "6–9 moderado")
                        leyendaItem(color: Color(hex: "#EF4444"), label: "<6 bajo")
                    }
                    .padding(.horizontal, 20)
                }
            }
            .padding(.top, 8).padding(.bottom, 40)
        }
    }

    // ── Card expandible de grupo muscular ────────────────────────────────────
    @ViewBuilder
    private func grupoCard(detalle: GrupoVolumen) -> some View {
        let expandido = expandidos.contains(detalle.grupo)
        let fraccion = CGFloat(detalle.totalSeries) / CGFloat(max(maxSeries, 1))
        let color = colorBarra(series: detalle.totalSeries)

        VStack(spacing: 0) {
            // Cabecera — tap para expandir
            Button {
                withAnimation(.easeInOut(duration: 0.25)) {
                    if expandido { expandidos.remove(detalle.grupo) }
                    else         { expandidos.insert(detalle.grupo) }
                }
                Haptic.seleccion()
            } label: {
                VStack(spacing: 8) {
                    HStack {
                        Text(detalle.grupo.displayNombre)
                            .font(.system(size: 15, weight: .bold)).foregroundColor(.appText)
                        Spacer()
                        Text("\(detalle.totalSeries) series")
                            .font(.system(size: 13, weight: .semibold)).foregroundColor(color)
                        Image(systemName: expandido ? "chevron.up" : "chevron.down")
                            .font(.system(size: 11, weight: .bold)).foregroundColor(.appMuted)
                    }
                    // Barra de progreso
                    GeometryReader { geo in
                        ZStack(alignment: .leading) {
                            RoundedRectangle(cornerRadius: 5).fill(Color.appBg).frame(height: 10)
                            RoundedRectangle(cornerRadius: 5).fill(color)
                                .frame(width: max(geo.size.width * fraccion, 6), height: 10)
                        }
                    }
                    .frame(height: 10)
                }
                .padding(14)
            }
            .buttonStyle(.plain)

            // Ejercicios del grupo (expandible)
            if expandido {
                Divider().padding(.horizontal, 14)
                VStack(spacing: 0) {
                    ForEach(detalle.ejercicios) { ej in
                        HStack(spacing: 10) {
                            Circle().fill(color.opacity(0.25))
                                .frame(width: 6, height: 6)
                            Text(ej.nombre)
                                .font(.system(size: 13)).foregroundColor(.appText)
                            Spacer()
                            Text("\(ej.series)")
                                .font(.system(size: 13, weight: .bold)).foregroundColor(color)
                            + Text(" ser.")
                                .font(.system(size: 11)).foregroundColor(.appMuted)
                        }
                        .padding(.horizontal, 16).padding(.vertical, 9)

                        if ej.id != detalle.ejercicios.last?.id {
                            Divider().padding(.horizontal, 16)
                        }
                    }
                }
                .transition(.opacity.combined(with: .move(edge: .top)))
            }
        }
        .background(Color.appCard).cornerRadius(14)
        .shadow(color: .black.opacity(0.05), radius: 4, y: 2)
        .padding(.horizontal, 20)
        .clipped()
    }

    private func resumenCard(valor: String, label: String, icono: String, color: Color) -> some View {
        HStack(spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 10).fill(color.opacity(0.12)).frame(width: 40, height: 40)
                Image(systemName: icono).font(.system(size: 18)).foregroundColor(color)
            }
            VStack(alignment: .leading, spacing: 2) {
                Text(valor).font(.system(size: 22, weight: .heavy)).foregroundColor(.appText)
                Text(label).font(.system(size: 11)).foregroundColor(.appMuted)
            }
            Spacer()
        }
        .padding(14).background(Color.appCard).cornerRadius(14)
        .shadow(color: .black.opacity(0.05), radius: 4, y: 2)
        .frame(maxWidth: .infinity)
    }

    private func leyendaItem(color: Color, label: String) -> some View {
        HStack(spacing: 4) {
            RoundedRectangle(cornerRadius: 3).fill(color).frame(width: 10, height: 7)
            Text(label).font(.system(size: 10)).foregroundColor(.appMuted)
        }
    }

    private func colorBarra(series: Int) -> Color {
        if series >= 10 { return Color(hex: "#22C55E") }
        if series >= 6  { return Color(hex: "#F97316") }
        return Color(hex: "#EF4444")
    }
}

// MARK: - Ejercicios
struct EjerciciosProgresoView: View {
    @EnvironmentObject var store: DataStore

    @State private var gymFiltro: String? = nil
    @State private var rutinaSelec: String? = nil
    @State private var ejSelec: String? = nil

    private var gymsList: [(id: String, nombre: String)] {
        var map: [String: String] = [:]
        for e in store.entrenamientos {
            if let gid = e.gimnasioId, let gnombre = e.gimnasioNombre { map[gid] = gnombre }
        }
        return map.map { (id: $0.key, nombre: $0.value) }.sorted { $0.nombre < $1.nombre }
    }

    private func sesionesBase() -> [Entrenamiento] {
        guard let gf = gymFiltro else { return store.entrenamientos }
        return store.entrenamientos.filter { $0.gimnasioId == gf }
    }

    private var rutinaEjs: [String: [String]] {
        var map: [String: [String]] = [:]
        for e in sesionesBase() {
            if map[e.rutinaNombre] == nil { map[e.rutinaNombre] = [] }
            for ej in e.ejercicios {
                if !(map[e.rutinaNombre]!.contains(ej.nombre)) {
                    map[e.rutinaNombre]!.append(ej.nombre)
                }
            }
        }
        for key in map.keys {
            map[key]?.sort { a, b in esCompuesto(a) && !esCompuesto(b) }
        }
        return map
    }

    private var rutinas: [String] { rutinaEjs.keys.sorted() }
    private var ejsDeRutina: [String] { rutinaSelec.flatMap { rutinaEjs[$0] } ?? [] }

    private func puntoDeEjercicio(sesion: Entrenamiento, ej: String) -> PuntoProgreso? {
        guard let datos = sesion.ejercicios.first(where: { $0.nombre == ej }) else { return nil }
        let pesos = datos.series.compactMap { Double($0.peso.replacingOccurrences(of: ",", with: ".")) }.filter { $0 > 0 }
        let vol = datos.volumen
        return PuntoProgreso(
            fecha: sesion.fecha,
            pesoMax: pesos.max() ?? 0,
            series: datos.series.count,
            volumen: vol,
            esPR: false  // will be set after sorting
        )
    }

    private var puntos: [PuntoProgreso] {
        guard let ej = ejSelec else { return [] }
        let sesiones = sesionesBase().filter { s in s.ejercicios.contains { $0.nombre == ej } }
        var pts = sesiones.compactMap { puntoDeEjercicio(sesion: $0, ej: ej) }.sorted { $0.fecha < $1.fecha }
        // Mark PR for each point (best pesoMax so far)
        var mejorHastaAhora = 0.0
        for i in pts.indices {
            let esPR = pts[i].pesoMax > mejorHastaAhora && pts[i].pesoMax > 0
            pts[i] = PuntoProgreso(
                fecha: pts[i].fecha,
                pesoMax: pts[i].pesoMax,
                series: pts[i].series,
                volumen: pts[i].volumen,
                esPR: esPR
            )
            if pts[i].pesoMax > mejorHastaAhora { mejorHastaAhora = pts[i].pesoMax }
        }
        return pts
    }

    /// Sessions per week (last 4 weeks)
    private var sesionesSemanales: Double {
        let now = Date()
        let hace4Semanas = Calendar.current.date(byAdding: .weekOfYear, value: -4, to: now) ?? now
        let recientes = sesionesBase().filter { $0.fecha >= hace4Semanas }
        return Double(recientes.count) / 4.0
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                if !gymsList.isEmpty {
                    seccionFiltro("Gimnasio") {
                        HStack(spacing: 8) {
                            Chip(label: "Todos", activo: gymFiltro == nil) { gymFiltro = nil }
                            ForEach(gymsList, id: \.id) { g in
                                Chip(label: g.nombre, activo: gymFiltro == g.id) { gymFiltro = g.id }
                            }
                        }
                    }
                }

                if rutinas.isEmpty {
                    VStack(spacing: 8) {
                        Text("📈").font(.system(size: 60)).padding(.top, 80)
                        Text("Sin datos aún")
                            .font(.system(size: 20, weight: .bold)).foregroundColor(.appText)
                        Text("Completa entrenamientos para ver tu progreso")
                            .font(.system(size: 14)).foregroundColor(.appMuted)
                            .multilineTextAlignment(.center).padding(.horizontal, 40)
                    }
                } else {
                    seccionFiltro("Rutina") {
                        HStack(spacing: 8) {
                            ForEach(rutinas, id: \.self) { r in
                                Chip(label: r, activo: rutinaSelec == r) { rutinaSelec = r }
                            }
                        }
                    }

                    if !ejsDeRutina.isEmpty {
                        seccionFiltro("Ejercicio") {
                            HStack(spacing: 8) {
                                ForEach(ejsDeRutina, id: \.self) { ej in
                                    Chip(label: ej, activo: ejSelec == ej,
                                         compuesto: esCompuesto(ej) && ejSelec != ej) { ejSelec = ej }
                                }
                            }
                        }
                    }

                    if !puntos.isEmpty {
                        frecuenciaView
                        graficaEjercicioView
                        tablaView
                    }
                }
            }
            .padding(.bottom, 40)
        }
        .onAppear { refrescarSeleccion() }
        .onChange(of: gymFiltro) { refrescarSeleccion() }
        .onChange(of: rutinaSelec) {
            guard let r = rutinaSelec, let primero = rutinaEjs[r]?.first else { return }
            ejSelec = primero
        }
    }

    private var frecuenciaView: some View {
        HStack(spacing: 10) {
            statCard(label: "Sesiones totales", valor: "\(sesionesBase().filter { s in s.ejercicios.contains { $0.nombre == ejSelec ?? "" } }.count)", icono: "calendar.badge.clock")
            statCard(label: "Sesiones/semana", valor: String(format: "%.1f", sesionesSemanales), icono: "chart.bar.fill")
        }
        .padding(.horizontal, 20)
        .padding(.top, 16)
    }

    private func statCard(label: String, valor: String, icono: String) -> some View {
        VStack(spacing: 4) {
            Image(systemName: icono)
                .font(.system(size: 18))
                .foregroundColor(Color.brand)
            Text(valor)
                .font(.system(size: 20, weight: .heavy))
                .foregroundColor(.appText)
            Text(label)
                .font(.system(size: 11))
                .foregroundColor(.appMuted)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 14)
        .background(Color.appCard).cornerRadius(12)
        .shadow(color: .black.opacity(0.05), radius: 3, y: 2)
    }

    private func seccionFiltro(_ titulo: String, @ViewBuilder chips: () -> some View) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(titulo)
                .font(.system(size: 12, weight: .bold)).foregroundColor(.appMuted)
                .textCase(.uppercase).tracking(0.5).padding(.horizontal, 20)
            ScrollView(.horizontal, showsIndicators: false) { chips().padding(.horizontal, 20) }
        }
        .padding(.top, 16)
    }

    private var graficaEjercicioView: some View {
        VStack(alignment: .leading, spacing: 0) {
            VStack(alignment: .leading, spacing: 2) {
                Text(ejSelec ?? "").font(.system(size: 16, weight: .bold)).foregroundColor(.white)
                Text("Peso máximo por sesión (kg)").font(.system(size: 12)).foregroundColor(.white.opacity(0.7))
            }
            .padding(.horizontal, 20).padding(.top, 18).padding(.bottom, 10)

            Chart(puntos) { p in
                LineMark(x: .value("Fecha", p.fecha), y: .value("Peso", p.pesoMax))
                    .foregroundStyle(.white).interpolationMethod(.catmullRom)
                PointMark(x: .value("Fecha", p.fecha), y: .value("Peso", p.pesoMax))
                    .foregroundStyle(.white).symbolSize(35)
            }
            .chartXAxis {
                AxisMarks(values: .automatic(desiredCount: 4)) { _ in
                    AxisValueLabel().foregroundStyle(Color.white.opacity(0.8)).font(.system(size: 10))
                }
            }
            .chartYAxis {
                AxisMarks { _ in
                    AxisValueLabel().foregroundStyle(Color.white.opacity(0.8)).font(.system(size: 10))
                    AxisGridLine().foregroundStyle(Color.white.opacity(0.2))
                }
            }
            .frame(height: 200)
            .padding(.horizontal, 16).padding(.bottom, 16)
        }
        .background(LinearGradient(colors: [Color.brand, Color(hex: "#7B6FFF")],
                                   startPoint: .topLeading, endPoint: .bottomTrailing))
        .cornerRadius(16)
        .shadow(color: Color.brand.opacity(0.3), radius: 8, y: 4)
        .padding(.horizontal, 20).padding(.top, 20)
    }

    private var tablaView: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Resumen").font(.system(size: 16, weight: .bold)).foregroundColor(.appText)
            HStack {
                Text("Fecha").font(.system(size: 11, weight: .bold)).foregroundColor(.appMuted)
                    .frame(maxWidth: .infinity, alignment: .leading)
                Text("Peso máx.").font(.system(size: 11, weight: .bold)).foregroundColor(.appMuted)
                    .frame(width: 80, alignment: .center)
                Text("Series").font(.system(size: 11, weight: .bold)).foregroundColor(.appMuted)
                    .frame(width: 60, alignment: .center)
            }
            ForEach(Array(puntos.reversed().enumerated()), id: \.element.id) { i, p in
                HStack {
                    HStack(spacing: 4) {
                        Text(p.fecha.formatted(.dateTime.day().month(.abbreviated).year(.twoDigits)
                            .locale(Locale(identifier: "es_ES"))))
                            .font(.system(size: 13)).foregroundColor(.appText)
                        if p.esPR {
                            Text("🏆")
                                .font(.system(size: 12))
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    Text(String(format: "%.1fkg", p.pesoMax))
                        .font(.system(size: 12, weight: .bold))
                        .foregroundColor(p.esPR ? Color(hex: "#F59E0B") : Color.brand)
                        .padding(.horizontal, 8).padding(.vertical, 3)
                        .background(p.esPR ? Color(hex: "#F59E0B").opacity(0.12) : Color.brandLight)
                        .cornerRadius(20)
                        .frame(width: 80, alignment: .center)
                    Text("\(p.series)").font(.system(size: 13)).foregroundColor(.appText)
                        .frame(width: 60, alignment: .center)
                }
                .padding(.vertical, 8).padding(.horizontal, 4)
                .background(i % 2 == 0 ? Color.appBg : Color.clear).cornerRadius(6)
            }
        }
        .padding(16).cardStyle()
        .padding(.horizontal, 20).padding(.top, 16)
    }

    private func refrescarSeleccion() {
        guard !rutinas.isEmpty else { rutinaSelec = nil; ejSelec = nil; return }
        if rutinaSelec == nil || !rutinas.contains(rutinaSelec!) { rutinaSelec = rutinas.first }
        if let r = rutinaSelec {
            let ejs = rutinaEjs[r] ?? []
            if ejSelec == nil || !ejs.contains(ejSelec!) { ejSelec = ejs.first }
        }
    }
}

// MARK: - Peso corporal
struct PesoCorpView: View {
    @EnvironmentObject var store: DataStore
    @State private var inputPeso = ""

    private var registrosOrdenados: [PesoRegistro] {
        store.registrosPeso.sorted { $0.fecha < $1.fecha }
    }

    private var pesoActual: Double? { registrosOrdenados.last?.peso }

    private var cambioUltimo: Double? {
        guard registrosOrdenados.count >= 2 else { return nil }
        return registrosOrdenados.last!.peso - registrosOrdenados[registrosOrdenados.count - 2].peso
    }

    private var cambioTotal: Double? {
        guard registrosOrdenados.count >= 2 else { return nil }
        return registrosOrdenados.last!.peso - registrosOrdenados.first!.peso
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {

                // Input
                HStack(spacing: 10) {
                    HStack(spacing: 6) {
                        TextField("Peso de hoy", text: $inputPeso)
                            .foregroundColor(.appText)
                            .keyboardType(.decimalPad)
                        Text("kg").foregroundColor(.appMuted).font(.system(size: 14))
                    }
                    .padding(.horizontal, 16).padding(.vertical, 14)
                    .background(Color.appCard).cornerRadius(12)
                    .shadow(color: .black.opacity(0.06), radius: 4, y: 2)

                    Button(action: registrar) {
                        Text("+").font(.system(size: 26, weight: .light)).foregroundColor(.white)
                            .frame(width: 50, height: 50)
                            .background(Color.brand).cornerRadius(12)
                    }
                }
                .padding(.horizontal, 20).padding(.bottom, 16)

                // Tarjetas resumen
                if let actual = pesoActual {
                    HStack(spacing: 10) {
                        pesoCard(label: "Actual",
                                 valor: String(format: "%.1f kg", actual),
                                 color: .appText)

                        if let d = cambioUltimo {
                            pesoCard(label: "Último cambio",
                                     valor: (d > 0 ? "+" : "") + String(format: "%.1f kg", d),
                                     color: d < 0 ? Color(hex: "#22C55E") : d > 0 ? Color(hex: "#EF4444") : .appMuted)
                        }

                        if let d = cambioTotal {
                            pesoCard(label: "Total",
                                     valor: (d > 0 ? "+" : "") + String(format: "%.1f kg", d),
                                     color: d < 0 ? Color(hex: "#22C55E") : d > 0 ? Color(hex: "#EF4444") : .appMuted)
                        }
                    }
                    .padding(.horizontal, 20).padding(.bottom, 16)
                }

                // Gráfica
                if registrosOrdenados.count >= 2 {
                    chartView
                }

                // Historial
                if !store.registrosPeso.isEmpty {
                    historyView
                }

                // Estado vacío
                if store.registrosPeso.isEmpty {
                    VStack(spacing: 8) {
                        Text("⚖️").font(.system(size: 60)).padding(.top, 60)
                        Text("Sin registros aún").font(.system(size: 20, weight: .bold)).foregroundColor(.appText)
                        Text("Anota tu peso de hoy arriba").font(.system(size: 14)).foregroundColor(.appMuted)
                    }
                }
            }
            .padding(.bottom, 40)
        }
    }

    private func pesoCard(label: String, valor: String, color: Color) -> some View {
        VStack(spacing: 4) {
            Text(label).font(.system(size: 11, weight: .bold)).foregroundColor(.appMuted)
                .multilineTextAlignment(.center)
            Text(valor).font(.system(size: 15, weight: .bold)).foregroundColor(color)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .background(Color.appCard).cornerRadius(12)
        .shadow(color: .black.opacity(0.05), radius: 3, y: 2)
    }

    private var chartView: some View {
        VStack(alignment: .leading, spacing: 0) {
            VStack(alignment: .leading, spacing: 2) {
                Text("Evolución del peso").font(.system(size: 16, weight: .bold)).foregroundColor(.white)
                Text("Peso registrado (kg)").font(.system(size: 12)).foregroundColor(.white.opacity(0.7))
            }
            .padding(.horizontal, 20).padding(.top, 18).padding(.bottom, 10)

            Chart(registrosOrdenados) { r in
                LineMark(x: .value("Fecha", r.fecha), y: .value("Peso", r.peso))
                    .foregroundStyle(.white).interpolationMethod(.catmullRom)
                PointMark(x: .value("Fecha", r.fecha), y: .value("Peso", r.peso))
                    .foregroundStyle(.white).symbolSize(35)
                AreaMark(x: .value("Fecha", r.fecha), y: .value("Peso", r.peso))
                    .foregroundStyle(.white.opacity(0.15))
                    .interpolationMethod(.catmullRom)
            }
            .chartXAxis {
                AxisMarks(values: .automatic(desiredCount: 4)) { _ in
                    AxisValueLabel().foregroundStyle(Color.white.opacity(0.8)).font(.system(size: 10))
                }
            }
            .chartYAxis {
                AxisMarks { _ in
                    AxisValueLabel().foregroundStyle(Color.white.opacity(0.8)).font(.system(size: 10))
                    AxisGridLine().foregroundStyle(Color.white.opacity(0.2))
                }
            }
            .frame(height: 200)
            .padding(.horizontal, 16).padding(.bottom, 16)
        }
        .background(LinearGradient(colors: [Color(hex: "#059669"), Color(hex: "#34D399")],
                                   startPoint: .topLeading, endPoint: .bottomTrailing))
        .cornerRadius(16)
        .shadow(color: Color(hex: "#059669").opacity(0.3), radius: 8, y: 4)
        .padding(.horizontal, 20).padding(.bottom, 16)
    }

    private var historyView: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("Historial").font(.system(size: 16, weight: .bold)).foregroundColor(.appText)
                .padding(.bottom, 10)

            let sorted = store.registrosPeso.sorted { $0.fecha > $1.fecha }
            ForEach(Array(sorted.enumerated()), id: \.element.id) { i, r in
                HStack {
                    Text(r.fecha.formatted(.dateTime.day().month(.abbreviated).year(.twoDigits)
                        .locale(Locale(identifier: "es_ES"))))
                        .font(.system(size: 13)).foregroundColor(.appText)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    Text(String(format: "%.1f kg", r.peso))
                        .font(.system(size: 14, weight: .bold)).foregroundColor(Color.brand)
                        .padding(.horizontal, 10).padding(.vertical, 3)
                        .background(Color.brandLight).cornerRadius(20)

                    Button { store.eliminarPeso(r.id) } label: {
                        Image(systemName: "trash")
                            .font(.system(size: 13)).foregroundColor(.appMuted)
                            .frame(width: 32, height: 32)
                    }
                }
                .padding(.vertical, 8).padding(.horizontal, 4)
                .background(i % 2 == 0 ? Color.appBg : Color.clear).cornerRadius(6)
            }
        }
        .padding(16).cardStyle()
        .padding(.horizontal, 20).padding(.bottom, 16)
    }

    private func registrar() {
        let str = inputPeso.replacingOccurrences(of: ",", with: ".")
        guard let p = Double(str), p > 0 else { return }
        store.guardarPeso(PesoRegistro(peso: p))
        inputPeso = ""
        UIApplication.shared.sendAction(
            #selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil
        )
    }
}
