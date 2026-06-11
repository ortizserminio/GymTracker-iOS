import Foundation

func crearId() -> String { UUID().uuidString }

// MARK: - Grupo muscular
enum GrupoMuscular: String, Codable, CaseIterable {
    case espalda = "Espalda"
    case piernas = "Piernas"   // rawValue kept for data compat; display via displayNombre
    case pecho   = "Pecho"
    case hombros = "Hombros"   // rawValue kept for data compat; display via displayNombre
    case triceps = "Tríceps"
    case biceps  = "Bíceps"
    case core    = "Core"
    case gluteos = "Glúteos"
    case gemelo  = "Gemelo"

    /// Nombre para mostrar en UI (singular, sin 's' en piernas/hombros)
    var displayNombre: String {
        switch self {
        case .piernas: return "Pierna"
        case .hombros: return "Hombro"
        default:       return rawValue
        }
    }
}

// MARK: - Rutinas
struct Rutina: Codable, Identifiable, Hashable {
    var id: String = crearId()
    var nombre: String
    var ejercicios: [EjercicioRutina] = []
}

struct EjercicioRutina: Codable, Identifiable, Hashable {
    var id: String = crearId()
    var nombre: String
    var grupoMuscular: GrupoMuscular? = nil
}

// MARK: - Entrenamientos
struct Entrenamiento: Codable, Identifiable {
    var id: String = crearId()
    var fecha: Date = Date()
    var rutinaId: String
    var rutinaNombre: String
    var gimnasioId: String?
    var gimnasioNombre: String?
    var ejercicios: [EjercicioEntrenamiento]
}

struct EjercicioEntrenamiento: Codable, Identifiable, Equatable {
    var id: String = crearId()
    var nombre: String
    var grupoMuscular: GrupoMuscular? = nil
    var series: [Serie]
    var vinculadoConSiguiente: Bool = false
    /// Links to EjercicioRutina.id for history lookup by ID (not name)
    var ejercicioRutinaId: String? = nil

    /// Volumen = sum of peso*reps for completed series only.
    /// Old data decoded without 'completada' defaults completada=true, so they count.
    var volumen: Double {
        series
            .filter { $0.completada }
            .reduce(0.0) { acc, s in
                let p = Double(s.peso.replacingOccurrences(of: ",", with: ".")) ?? 0
                let r = Double(s.reps.replacingOccurrences(of: ",", with: ".")) ?? 0
                return acc + p * r
            }
    }
}

struct Drop: Codable, Identifiable, Equatable {
    var id: String = crearId()
    var peso: String
    var reps: String
}

struct Serie: Codable, Identifiable, Equatable {
    var id: String = crearId()
    var peso: String
    var reps: String
    var drops: [Drop] = []
    /// Marked true when user taps the checkmark button.
    /// Old JSON without this key decodes as true (backward compat via custom init).
    var completada: Bool

    // Memberwise init for new series (completada defaults to false)
    init(peso: String, reps: String, drops: [Drop] = [], completada: Bool = false) {
        self.id = crearId()
        self.peso = peso
        self.reps = reps
        self.drops = drops
        self.completada = completada
    }

    // Custom decode: old data without 'completada' key → default true
    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id        = try c.decodeIfPresent(String.self, forKey: .id)   ?? crearId()
        peso      = try c.decode(String.self, forKey: .peso)
        reps      = try c.decode(String.self, forKey: .reps)
        drops     = try c.decodeIfPresent([Drop].self, forKey: .drops) ?? []
        completada = try c.decodeIfPresent(Bool.self, forKey: .completada) ?? true
    }

    enum CodingKeys: String, CodingKey {
        case id, peso, reps, drops, completada
    }
}

// MARK: - Gimnasios
struct Gimnasio: Codable, Identifiable, Hashable {
    var id: String = crearId()
    var nombre: String
}

// MARK: - Borrador (auto-guardado entrenamiento)
struct Borrador: Codable {
    var rutinaId: String
    var rutinaNombre: String
    var gimnasioId: String?
    var gimnasioNombre: String?
    var ejercicios: [EjercicioEntrenamiento]
    var fecha: Date = Date()
}

// MARK: - Registro de peso corporal
struct PesoRegistro: Codable, Identifiable {
    var id: String = crearId()
    var fecha: Date = Date()
    var peso: Double   // kg
}
