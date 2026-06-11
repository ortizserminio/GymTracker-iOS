import SwiftUI

struct EntrenarView: View {
    @EnvironmentObject var store: DataStore
    @Environment(\.dismiss) var dismiss

    let rutina: Rutina

    @AppStorage("restDuration") var restDuration: Int = 90

    @State private var gimnasio: Gimnasio?
    @State private var showGymSheet = false
    @State private var gymSheetMostrado = false
    @State private var ejercicios: [EjercicioEntrenamiento] = []
    @State private var ultimaSesion: Entrenamiento?
    @State private var showGuardado = false
    @State private var showDraftAlert = false
    @State private var showAddEjercicio = false
    @State private var nuevoEjercicioNombre = ""
    @State private var showLibrary = false
    @State private var fechaInicio = Date()

    // Temporizador de descanso (countdown)
    @State private var tiempoRestante: Int = 0
    @State private var timerRunning: Bool = false
    @State private var elapsed: Int = 0  // stopwatch elapsed for display when not counting down

    /// Total volumen de la sesión actual (series completadas)
    private var volumenTotal: Double {
        ejercicios.reduce(0) { $0 + $1.volumen }
    }

    var body: some View {
        ZStack {
            Color.appBg.ignoresSafeArea()
            VStack(spacing: 0) {
                timerBar

                ScrollView {
                    VStack(spacing: 0) {
                        gymChip.padding(.bottom, 12)

                        // Resumen grupos musculares + volumen total
                        if !resumenGrupos.isEmpty {
                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 8) {
                                    ForEach(resumenGrupos, id: \.grupo) { item in
                                        HStack(spacing: 4) {
                                            Text(item.grupo.displayNombre)
                                                .font(.system(size: 12, weight: .bold))
                                            Text("×\(item.series)")
                                                .font(.system(size: 12))
                                        }
                                        .foregroundColor(Color.brandFg)
                                        .padding(.horizontal, 10).padding(.vertical, 6)
                                        .background(Color.brandLight).cornerRadius(20)
                                    }
                                    if volumenTotal > 0 {
                                        HStack(spacing: 4) {
                                            Image(systemName: "bolt.fill").font(.system(size: 10))
                                            Text(String(format: "%.0f kg", volumenTotal))
                                                .font(.system(size: 12, weight: .bold))
                                        }
                                        .foregroundColor(.white)
                                        .padding(.horizontal, 10).padding(.vertical, 6)
                                        .background(Color.brand).cornerRadius(20)
                                    }
                                }
                                .padding(.horizontal, 20)
                            }
                            .padding(.bottom, 12)
                        }

                        // Ejercicios con conector de superserie
                        ForEach(ejercicios.indices, id: \.self) { i in
                            EjercicioCard(
                                ejercicio: Binding(
                                    get: { ejercicios[i] },
                                    set: { ejercicios[i] = $0 }
                                ),
                                ultSeries: ultSeriesParaEjercicio(i),
                                esUltimo: i == ejercicios.count - 1,
                                canDelete: ejercicios.count > 1,
                                onDelete: { ejercicios.remove(at: i) },
                                onMoveUp:   i > 0 ? { mover(from: i, to: i - 1) } : nil,
                                onMoveDown: i < ejercicios.count - 1 ? { mover(from: i, to: i + 1) } : nil,
                                onSerieCompletada: { iniciarDescanso() }
                            )

                            // Conector visual entre ejercicios
                            if i < ejercicios.count - 1 {
                                if ejercicios[i].vinculadoConSiguiente {
                                    supersetConector
                                } else {
                                    Color.clear.frame(height: 16)
                                }
                            }
                        }

                        // Añadir ejercicio → biblioteca
                        Button { showLibrary = true } label: {
                            HStack(spacing: 8) {
                                Image(systemName: "plus.circle.fill")
                                    .font(.system(size: 16))
                                Text("Añadir ejercicio")
                                    .font(.system(size: 16, weight: .semibold))
                            }
                            .foregroundColor(Color.brandFg)
                            .frame(maxWidth: .infinity).padding(.vertical, 16)
                            .background(Color.brandLight).cornerRadius(16)
                            .overlay(
                                RoundedRectangle(cornerRadius: 16)
                                    .stroke(Color.brand.opacity(0.3), lineWidth: 1.5)
                            )
                        }
                        .padding(.horizontal, 20).padding(.top, 16)

                        // Guardar
                        Button(action: guardar) {
                            Text("Guardar entrenamiento")
                                .font(.system(size: 17, weight: .bold)).foregroundColor(.white)
                                .frame(maxWidth: .infinity).padding(.vertical, 18)
                                .background(Color.brand).cornerRadius(16)
                        }
                        .padding(.horizontal, 20).padding(.top, 12).padding(.bottom, 40)
                    }
                    .padding(.top, 16)
                }
            }
        }
        .navigationTitle(rutina.nombre)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItemGroup(placement: .keyboard) {
                Spacer()
                Button("Listo ✓") {
                    UIApplication.shared.sendAction(
                        #selector(UIResponder.resignFirstResponder),
                        to: nil, from: nil, for: nil
                    )
                }
                .font(.system(size: 15, weight: .bold))
                .foregroundColor(Color.brand)
            }
        }
        .onReceive(Timer.publish(every: 1, on: .main, in: .common).autoconnect()) { _ in
            if timerRunning {
                if tiempoRestante > 0 {
                    tiempoRestante -= 1
                } else {
                    timerRunning = false
                    Haptic.notificacion(.success)
                }
                elapsed += 1
            }
        }
        .onAppear {
            if !gymSheetMostrado {
                gymSheetMostrado = true
                if let b = store.borrador,
                   b.rutinaId == rutina.id,
                   Calendar.current.isDateInToday(b.fecha) {
                    showDraftAlert = true
                } else {
                    showGymSheet = true
                }
            }
        }
        .alert("Borrador guardado", isPresented: $showDraftAlert) {
            Button("Continuar") {
                if let b = store.borrador {
                    gimnasio = store.gimnasios.first { $0.id == b.gimnasioId }
                    ejercicios = b.ejercicios
                    ultimaSesion = store.ultimaSesion(rutinaId: rutina.id, gimnasioId: b.gimnasioId)
                }
            }
            Button("Empezar de nuevo", role: .destructive) {
                store.descartarBorrador()
                showGymSheet = true
            }
        } message: {
            Text("Tienes un entrenamiento de hoy sin guardar. ¿Continuar donde lo dejaste?")
        }
        .sheet(isPresented: $showGymSheet) {
            GymSelectorSheet(seleccionado: $gimnasio) {
                showGymSheet = false
                ultimaSesion = store.ultimaSesion(rutinaId: rutina.id, gimnasioId: gimnasio?.id)
                inicializar()
            }
        }
        .onChange(of: ejercicios) {
            guard !ejercicios.isEmpty else { return }
            store.guardarBorrador(Borrador(
                rutinaId: rutina.id, rutinaNombre: rutina.nombre,
                gimnasioId: gimnasio?.id, gimnasioNombre: gimnasio?.nombre,
                ejercicios: ejercicios
            ))
        }
        .sheet(isPresented: $showLibrary) {
            EjercicioLibrarySheet(
                texto: $nuevoEjercicioNombre,
                grupoInicial: nil
            ) { nombre, grupo in
                ejercicios.append(EjercicioEntrenamiento(
                    nombre: nombre,
                    grupoMuscular: grupo,
                    series: [Serie(peso: "", reps: "", completada: false)]
                ))
                showLibrary = false
                nuevoEjercicioNombre = ""
            } onCancel: {
                showLibrary = false
                nuevoEjercicioNombre = ""
            }
        }
        .alert("¡Entrenamiento guardado!", isPresented: $showGuardado) {
            Button("OK") { dismiss() }
        } message: {
            Text("Buen trabajo. El entrenamiento ha sido registrado.")
        }
    }

    // MARK: - Timer bar
    private var timerBar: some View {
        VStack(spacing: 8) {
            HStack(spacing: 16) {
                VStack(alignment: .leading, spacing: 1) {
                    Text("DESCANSO")
                        .font(.system(size: 10, weight: .bold))
                        .foregroundColor(.appMuted).tracking(1)
                    Text(timerRunning ? timeString(tiempoRestante) : timeString(elapsed))
                        .font(.system(size: 30, weight: .bold, design: .monospaced))
                        .foregroundColor(timerRunning && tiempoRestante <= 10 ? .red : .appText)
                }
                Spacer()
                Button {
                    tiempoRestante = 0
                    elapsed = 0
                    timerRunning = false
                    NotificationService.shared.cancelRestTimer()
                } label: {
                    Image(systemName: "arrow.counterclockwise")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(Color.brandFg)
                        .frame(width: 44, height: 44)
                        .background(Color.brandLight).clipShape(Circle())
                }
                Button {
                    timerRunning.toggle()
                    if timerRunning && tiempoRestante == 0 {
                        tiempoRestante = restDuration
                        NotificationService.shared.scheduleRestTimer(seconds: restDuration)
                    } else if !timerRunning {
                        NotificationService.shared.cancelRestTimer()
                    }
                } label: {
                    Image(systemName: timerRunning ? "pause.fill" : "play.fill")
                        .font(.system(size: 18)).foregroundColor(.white)
                        .frame(width: 52, height: 52)
                        .background(timerRunning ? Color.danger : Color.brand).clipShape(Circle())
                        .shadow(color: (timerRunning ? Color.danger : Color.brand).opacity(0.4), radius: 6, y: 3)
                }
            }
            .padding(.horizontal, 20).padding(.top, 12)

            // Chips de duración
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach([60, 90, 120, 180, 240, 300], id: \.self) { seg in
                        Button {
                            restDuration = seg
                            Haptic.seleccion()
                        } label: {
                            Text(duracionLabel(seg))
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundColor(restDuration == seg ? .white : .appMuted)
                                .padding(.horizontal, 12).padding(.vertical, 6)
                                .background(restDuration == seg ? Color.brand : Color.appBg)
                                .cornerRadius(12)
                        }
                    }
                }
                .padding(.horizontal, 20)
            }
            .padding(.bottom, 10)
        }
        .background(Color.appCard)
        .shadow(color: .black.opacity(0.07), radius: 4, y: 2)
    }

    private func duracionLabel(_ seg: Int) -> String {
        if seg < 60 { return "\(seg)s" }
        if seg % 60 == 0 { return "\(seg/60)min" }
        return "\(seg/60):\(String(format:"%02d", seg%60))min"
    }

    private func timeString(_ s: Int) -> String {
        String(format: "%02d:%02d", s / 60, s % 60)
    }

    private func iniciarDescanso() {
        tiempoRestante = restDuration
        elapsed = 0
        timerRunning = true
        NotificationService.shared.scheduleRestTimer(seconds: restDuration)
        Haptic.impacto(.medium)
    }

    // MARK: - Superset connector
    private var supersetConector: some View {
        HStack(spacing: 10) {
            Rectangle()
                .fill(Color.brand)
                .frame(width: 3, height: 28)
                .padding(.leading, 48)
            Text("SUPERSERIE")
                .font(.system(size: 10, weight: .bold))
                .foregroundColor(.white)
                .tracking(0.5)
                .padding(.horizontal, 10).padding(.vertical, 4)
                .background(Color.brand).cornerRadius(8)
            Spacer()
        }
        .frame(height: 28)
    }

    // MARK: - Gym chip
    @ViewBuilder
    private var gymChip: some View {
        HStack {
            Image(systemName: "building.2").foregroundColor(Color.brandFg)
            Text(gimnasio?.nombre ?? "Sin gimnasio")
                .font(.system(size: 14, weight: .semibold)).foregroundColor(Color.brandFg)
            Spacer()
            Button("Cambiar") { showGymSheet = true }
                .font(.system(size: 13, weight: .semibold)).foregroundColor(Color.brandFg)
        }
        .padding(.horizontal, 16).padding(.vertical, 12)
        .background(Color.brandLight).cornerRadius(12)
        .padding(.horizontal, 20)
    }

    // MARK: - Resumen grupos musculares
    private var resumenGrupos: [(grupo: GrupoMuscular, series: Int)] {
        var map: [GrupoMuscular: Int] = [:]
        for ej in ejercicios {
            if let g = ej.grupoMuscular { map[g, default: 0] += ej.series.count }
        }
        return GrupoMuscular.allCases.filter { map[$0] != nil }.map { (grupo: $0, series: map[$0]!) }
    }

    // MARK: - Helpers
    private func ultSeriesParaEjercicio(_ i: Int) -> [Serie] {
        let ej = ejercicios[i]
        // Match by ejercicioRutinaId first, fallback to name
        if let rid = ej.ejercicioRutinaId {
            return ultimaSesion?.ejercicios.first { $0.ejercicioRutinaId == rid }?.series
                ?? ultimaSesion?.ejercicios.first { $0.nombre == ej.nombre }?.series ?? []
        }
        return ultimaSesion?.ejercicios.first { $0.nombre == ej.nombre }?.series ?? []
    }

    private func inicializar() {
        fechaInicio = Date()
        ejercicios = rutina.ejercicios.map { ej in
            EjercicioEntrenamiento(
                nombre: ej.nombre,
                grupoMuscular: ej.grupoMuscular,
                series: [Serie(peso: "", reps: "", completada: false)],
                ejercicioRutinaId: ej.id
            )
        }
    }

    private func mover(from: Int, to: Int) {
        guard to >= 0 && to < ejercicios.count else { return }
        withAnimation(.easeInOut(duration: 0.2)) {
            ejercicios.swapAt(from, to)
        }
    }

    private func guardar() {
        // Filter out exercises with no filled series
        let ejFiltrados = ejercicios.map { ej -> EjercicioEntrenamiento in
            var e = ej
            e.series = e.series.filter { !$0.peso.isEmpty || !$0.reps.isEmpty }
            if e.series.isEmpty { e.series = [Serie(peso: "", reps: "", completada: false)] }
            return e
        }

        let duracion = Date().timeIntervalSince(fechaInicio)
        let e = Entrenamiento(
            rutinaId: rutina.id,
            rutinaNombre: rutina.nombre,
            gimnasioId: gimnasio?.id,
            gimnasioNombre: gimnasio?.nombre,
            ejercicios: ejFiltrados
        )
        store.guardarEntrenamiento(e)
        store.descartarBorrador()

        // Sync to HealthKit (best-effort)
        let vol = volumenTotal
        HealthKitService.shared.saveWorkout(duracion: duracion, volumen: vol, fecha: fechaInicio)

        NotificationService.shared.cancelRestTimer()
        showGuardado = true
    }
}
