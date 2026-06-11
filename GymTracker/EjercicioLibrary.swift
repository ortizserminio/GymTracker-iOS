import SwiftUI

// MARK: - Biblioteca de ejercicios
struct BibliotecaEjercicios {
    static let grupos: [(grupo: GrupoMuscular, ejercicios: [String])] = [
        (.pecho, [
            "Press banca plano", "Press banca inclinado", "Press banca declinado",
            "Aperturas con mancuernas", "Aperturas en cable", "Fondos en paralelas",
            "Press con mancuernas plano", "Crossover en cable", "Press en máquina"
        ]),
        (.espalda, [
            "Dominadas", "Jalón al pecho", "Jalón en polea tras nuca",
            "Remo con barra", "Remo con mancuerna", "Remo en máquina",
            "Remo en polea baja", "Pullover", "Facepull", "Peso muerto convencional",
            "Peso muerto sumo", "Hiperextensiones"
        ]),
        (.hombros, [
            "Press militar con barra", "Press Arnold", "Elevaciones laterales",
            "Elevaciones frontales", "Pájaro con mancuernas", "Press con mancuernas sentado",
            "Encogimientos de hombros", "Elevaciones laterales en cable"
        ]),
        (.biceps, [
            "Curl con barra", "Curl con mancuernas alterno", "Curl martillo",
            "Curl en polea baja", "Curl concentrado", "Curl predicador",
            "Curl araña", "Curl con barra Z"
        ]),
        (.triceps, [
            "Press francés", "Extensión en polea alta", "Fondos cerrado",
            "Patada de tríceps", "Press cerrado en banca", "Extensión sobre cabeza",
            "Skull crusher", "Pushdown en polea"
        ]),
        (.piernas, [
            "Sentadilla con barra", "Sentadilla goblet", "Prensa de piernas",
            "Zancadas con mancuernas", "Extensión de cuádriceps", "Curl femoral tumbado",
            "Curl femoral sentado", "Peso muerto rumano", "Hack squat", "Leg press",
            "Sentadilla búlgara", "Step up"
        ]),
        (.gluteos, [
            "Hip thrust con barra", "Hip thrust en máquina", "Patada de glúteo en cable",
            "Abducción en máquina", "Puente de glúteo", "Step up con mancuernas"
        ]),
        (.gemelo, [
            "Elevación de talones de pie", "Elevación de talones sentado",
            "Press de gemelos en prensa", "Elevación de talones en máquina",
            "Elevación de talones con mancuerna", "Standing calf raise", "Seated calf raise"
        ]),
        (.core, [
            "Plancha", "Plancha lateral", "Crunch", "Crunch en polea",
            "Rueda abdominal", "Elevación de piernas colgado", "Russian twist",
            "Vacuum abdominal", "Decline crunch"
        ])
    ]

    static func buscar(_ texto: String) -> [(grupo: GrupoMuscular, ejercicios: [String])] {
        guard !texto.trimmingCharacters(in: .whitespaces).isEmpty else { return grupos }
        let q = texto.lowercased()
        return grupos.compactMap { item in
            let filtrados = item.ejercicios.filter { $0.lowercased().contains(q) }
            return filtrados.isEmpty ? nil : (grupo: item.grupo, ejercicios: filtrados)
        }
    }

    /// Detecta el grupo muscular de un ejercicio por su nombre.
    /// Primero busca coincidencia exacta en la biblioteca, luego por palabras clave.
    static func detectarGrupo(_ nombre: String) -> GrupoMuscular? {
        let n = nombre.lowercased()

        // 1. Coincidencia exacta o por contenido en la biblioteca
        for item in grupos {
            for ej in item.ejercicios {
                if ej.lowercased() == n { return item.grupo }
            }
        }
        // 2. Coincidencia parcial en la biblioteca
        for item in grupos {
            for ej in item.ejercicios {
                if n.contains(ej.lowercased()) || ej.lowercased().contains(n) {
                    return item.grupo
                }
            }
        }
        // 3. Palabras clave genéricas
        // IMPORTANTE: el orden determina prioridad en casos ambiguos.
        // Piernas va antes que Tríceps para que "Extensión de cuádriceps" no se clasifique como tríceps.
        let keywords: [(GrupoMuscular, [String])] = [
            (.pecho,    ["pecho", "press banca", "banca", "press plano", "press inclinado",
                         "press decline", "apertura", "cruce", "crossover", "fondos", "dips"]),
            (.espalda,  ["espalda", "jalón", "jalon", "remo", "dominada", "pull-up", "pullup",
                         "pullover", "facepull", "face pull", "peso muerto", "deadlift",
                         "hiperextension", "lumbar", "trapecio"]),
            (.hombros,  ["hombro", "militar", "overhead press", "arnold", "elevacion lateral",
                         "elevación lateral", "lateral raise", "elevacion frontal",
                         "elevación frontal", "pajaro", "pájaro", "rear delt",
                         "encogimiento", "deltoid", "delta"]),
            (.biceps,   ["bicep", "bícep", "curl", "martillo", "hammer",
                         "predicador", "concentrado", "araña", "spider",
                         "scott", "incline curl", "barra z", "ez curl"]),
            // Piernas ANTES que tríceps para capturar "extensión de cuádriceps"
            (.piernas,  ["cuadricep", "cuádricep", "quad", "sentadilla", "squat", "pierna",
                         "prensa", "leg press", "zancada", "lunge", "femoral", "leg curl",
                         "leg extension", "isquio", "hack", "bulgar", "búlgar"]),
            (.gluteos,  ["gluteo", "glúteo", "hip thrust", "abducc", "puente", "patada gluteo",
                         "patada glúteo", "kickback glut"]),
            (.gemelo,   ["gemelo", "pantorrilla", "talon", "talón", "calf",
                         "standing calf", "seated calf", "press gemelo"]),
            (.triceps,  ["tricep", "trícep", "frances", "francés", "skull", "skullcrusher",
                         "fondos cerra", "press cerra", "extension trícep", "extensión tricep",
                         "overhead extension", "patada trícep", "patada tricep",
                         "pushdown", "press recto", "polea alta"]),
            (.core,     ["core", "abdomin", "plancha", "plank", "crunch", "rueda", "oblicuo",
                         "vacuum", "russian", "hypopresivo", "elevacion pierna", "elevación pierna",
                         "leg raise", "sit-up", "situp"])
        ]
        for (grupo, kws) in keywords {
            for kw in kws {
                if n.contains(kw) { return grupo }
            }
        }
        return nil
    }
}

// MARK: - Hoja de búsqueda de ejercicios
struct EjercicioLibrarySheet: View {
    @Binding var texto: String
    var grupoInicial: GrupoMuscular? = nil
    let onSelect: (String, GrupoMuscular?) -> Void
    let onCancel: () -> Void

    @State private var busqueda = ""
    @State private var grupoFiltro: GrupoMuscular? = nil

    private var terminoBusqueda: String { busqueda.trimmingCharacters(in: .whitespaces) }

    private var resultados: [(grupo: GrupoMuscular, ejercicios: [String])] {
        var base = BibliotecaEjercicios.buscar(busqueda)
        if let g = grupoFiltro { base = base.filter { $0.grupo == g } }
        return base
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Búsqueda
                HStack(spacing: 10) {
                    Image(systemName: "magnifyingglass").foregroundColor(.appMuted)
                    TextField("Buscar o escribe el nombre...", text: $busqueda)
                        .foregroundColor(.appText)
                    if !busqueda.isEmpty {
                        Button { busqueda = "" } label: {
                            Image(systemName: "xmark.circle.fill")
                                .foregroundColor(.appMuted)
                        }
                    }
                }
                .padding(12)
                .background(Color.appCard)
                .cornerRadius(12)
                .padding(.horizontal, 16).padding(.vertical, 8)

                // Filtro grupo
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        Chip(label: "Todos", activo: grupoFiltro == nil) { grupoFiltro = nil }
                        ForEach(GrupoMuscular.allCases, id: \.self) { g in
                            Chip(label: g.displayNombre, activo: grupoFiltro == g) { grupoFiltro = g }
                        }
                    }
                    .padding(.horizontal, 16)
                }
                .padding(.bottom, 8)

                // Sin resultados: botón prominente para añadir personalizado
                if !terminoBusqueda.isEmpty && resultados.isEmpty {
                    VStack(spacing: 16) {
                        Image(systemName: "magnifyingglass").font(.system(size: 36)).foregroundColor(.appMuted)
                        Text("No está en la biblioteca")
                            .font(.system(size: 16, weight: .semibold)).foregroundColor(.appText)
                        Text("Pero puedes añadirlo igualmente")
                            .font(.system(size: 13)).foregroundColor(.appMuted)
                        Button {
                            onSelect(terminoBusqueda, BibliotecaEjercicios.detectarGrupo(terminoBusqueda))
                        } label: {
                            HStack(spacing: 8) {
                                Image(systemName: "plus.circle.fill")
                                Text("Añadir \"\(terminoBusqueda)\"")
                                    .font(.system(size: 15, weight: .bold))
                            }
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity).padding(.vertical, 14)
                            .background(Color.brand).cornerRadius(14)
                        }
                        .padding(.horizontal, 32)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.top, 48)
                    Spacer()
                } else {
                    // Lista ejercicios
                    List {
                        // Opción personalizada siempre visible cuando hay texto escrito
                        if !terminoBusqueda.isEmpty {
                            Section {
                                Button {
                                    onSelect(terminoBusqueda, BibliotecaEjercicios.detectarGrupo(terminoBusqueda))
                                } label: {
                                    HStack(spacing: 10) {
                                        Image(systemName: "plus.circle.fill")
                                            .font(.system(size: 18))
                                            .foregroundColor(Color.brand)
                                        VStack(alignment: .leading, spacing: 2) {
                                            Text("Añadir \"\(terminoBusqueda)\"")
                                                .font(.system(size: 15, weight: .semibold))
                                                .foregroundColor(Color.brand)
                                            Text("Ejercicio personalizado")
                                                .font(.system(size: 12))
                                                .foregroundColor(.appMuted)
                                        }
                                    }
                                    .padding(.vertical, 4)
                                }
                            } header: {
                                Text("Personalizado")
                            }
                        }

                        ForEach(resultados, id: \.grupo) { item in
                            Section(item.grupo.displayNombre) {
                                ForEach(item.ejercicios, id: \.self) { ej in
                                    Button {
                                        onSelect(ej, item.grupo)
                                    } label: {
                                        Text(ej).foregroundColor(.appText)
                                    }
                                }
                            }
                        }
                    }
                    .listStyle(.insetGrouped)
                    .scrollContentBackground(.hidden)
                }
            }
            .background(Color.appBg.ignoresSafeArea())
            .navigationTitle("Biblioteca de ejercicios")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancelar", action: onCancel).foregroundColor(.appMuted)
                }
            }
        }
        .onAppear { grupoFiltro = grupoInicial }
        // Sincronizar lo que escribe el usuario → binding externo
        .onChange(of: busqueda) { texto = busqueda }
    }
}
