import Foundation

class DataStore: ObservableObject {
    @Published var rutinas: [Rutina] = []          { didSet { guardar(rutinas,        clave: "rutinas") } }
    @Published var entrenamientos: [Entrenamiento] = [] { didSet { guardar(entrenamientos, clave: "entrenamientos") } }
    @Published var gimnasios: [Gimnasio] = []      { didSet { guardar(gimnasios,      clave: "gimnasios") } }
    @Published var registrosPeso: [PesoRegistro] = [] { didSet { guardar(registrosPeso, clave: "registrosPeso") } }
    @Published var borrador: Borrador? {
        didSet {
            if let b = borrador { guardar(b, clave: "borrador") }
            else { UserDefaults.standard.removeObject(forKey: "borrador") }
        }
    }

    init() {
        rutinas        = cargar(clave: "rutinas")        ?? []
        entrenamientos = cargar(clave: "entrenamientos") ?? []
        gimnasios      = cargar(clave: "gimnasios")      ?? []
        registrosPeso  = cargar(clave: "registrosPeso")  ?? []
        borrador       = cargar(clave: "borrador")
    }

    // MARK: - Persistence
    private func cargar<T: Codable>(clave: String) -> T? {
        guard let data = UserDefaults.standard.data(forKey: clave) else { return nil }
        return try? JSONDecoder().decode(T.self, from: data)
    }
    private func guardar<T: Codable>(_ v: T, clave: String) {
        if let data = try? JSONEncoder().encode(v) { UserDefaults.standard.set(data, forKey: clave) }
    }

    // MARK: - Rutinas
    func guardarRutina(_ r: Rutina) {
        if let i = rutinas.firstIndex(where: { $0.id == r.id }) { rutinas[i] = r } else { rutinas.append(r) }
    }
    func eliminarRutina(_ id: String) { rutinas.removeAll { $0.id == id } }

    // MARK: - Entrenamientos
    func guardarEntrenamiento(_ e: Entrenamiento) {
        if let i = entrenamientos.firstIndex(where: { $0.id == e.id }) { entrenamientos[i] = e }
        else { entrenamientos.insert(e, at: 0) }
    }
    func eliminarEntrenamiento(_ id: String) { entrenamientos.removeAll { $0.id == id } }

    // MARK: - Gimnasios
    func guardarGimnasio(_ g: Gimnasio) {
        if let i = gimnasios.firstIndex(where: { $0.id == g.id }) { gimnasios[i] = g } else { gimnasios.append(g) }
    }
    func eliminarGimnasio(_ id: String) { gimnasios.removeAll { $0.id == id } }

    // MARK: - Borrador
    func guardarBorrador(_ b: Borrador) { borrador = b }
    func descartarBorrador() { borrador = nil }

    // MARK: - Peso corporal
    func guardarPeso(_ r: PesoRegistro) {
        // Un registro por día (sustituye si ya hay uno de hoy)
        let cal = Calendar.current
        registrosPeso.removeAll { cal.isDate($0.fecha, inSameDayAs: r.fecha) }
        registrosPeso.append(r)
    }
    func eliminarPeso(_ id: String) { registrosPeso.removeAll { $0.id == id } }

    // MARK: - Helpers
    func ultimaSesion(rutinaId: String, gimnasioId: String?) -> Entrenamiento? {
        entrenamientos.first { e in
            e.rutinaId == rutinaId && (gimnasioId == nil || e.gimnasioId == gimnasioId)
        }
    }

    /// Returns the best single-serie volume (peso*reps) ever recorded for an exercise.
    /// Matches by ejercicioRutinaId when available, otherwise falls back to name comparison.
    func mejorMarca(ejercicioRutinaId: String?, nombre: String) -> Double {
        entrenamientos
            .flatMap { $0.ejercicios }
            .filter { ej in
                if let rid = ejercicioRutinaId, let rid2 = ej.ejercicioRutinaId {
                    return rid == rid2
                }
                return ej.nombre.lowercased() == nombre.lowercased()
            }
            .flatMap { $0.series }
            .compactMap { s -> Double? in
                let p = Double(s.peso.replacingOccurrences(of: ",", with: ".")) ?? 0
                let r = Double(s.reps.replacingOccurrences(of: ",", with: ".")) ?? 0
                return (p > 0 && r > 0) ? p * r : nil
            }
            .max() ?? 0
    }
}
