import SwiftUI

@main
struct GymTrackerApp: App {
    @StateObject private var store = DataStore()
    @AppStorage("isDark") var isDark = false
    @AppStorage("hasSeenOnboarding") var hasSeenOnboarding = false

    var body: some Scene {
        WindowGroup {
            if hasSeenOnboarding {
                ContentView()
                    .environmentObject(store)
                    .tint(Color.brand)
                    .preferredColorScheme(isDark ? .dark : .light)
            } else {
                OnboardingView {
                    hasSeenOnboarding = true
                }
                .tint(Color.brand)
                .preferredColorScheme(isDark ? .dark : .light)
            }
        }
    }

    init() {
        // Request notification permission on first launch
        NotificationService.shared.requestAuthorization()
    }
}

struct ContentView: View {
    var body: some View {
        TabView {
            NavigationStack { RutinasView() }
                .tabItem { Label("Rutinas", systemImage: "list.bullet.clipboard") }

            NavigationStack { HistorialView() }
                .tabItem { Label("Historial", systemImage: "calendar") }

            NavigationStack { ProgresoView() }
                .tabItem { Label("Progreso", systemImage: "chart.line.uptrend.xyaxis") }

            NavigationStack { AjustesView() }
                .tabItem { Label("Ajustes", systemImage: "gearshape") }
        }
    }
}

// MARK: - Ajustes
struct AjustesView: View {
    @AppStorage("isDark") var isDark = false
    @AppStorage("esMujer") var esMujer = false
    @AppStorage("cicloUltimaRegla") var cicloUltimaReglaStr = ""   // "yyyy-MM-dd"
    @AppStorage("cicloDuracion") var cicloDuracion = 28
    @AppStorage("cicloDuracionRegla") var cicloDuracionRegla = 5
    @AppStorage("restDuration") var restDuration = 90

    @State private var showCicloConfig = false
    @State private var showExport = false
    @State private var healthKitStatus = ""

    var body: some View {
        VStack(spacing: 0) {
            PageHeader(titulo: "Ajustes", subtitulo: "Personaliza tu experiencia")

            List {
                // MARK: Apariencia
                Section {
                    settingRow(
                        icon: isDark ? "moon.fill" : "sun.max.fill",
                        iconColor: isDark ? Color(hex: "#A78BFA") : Color(hex: "#F59E0B"),
                        iconBg: isDark ? Color(hex: "#6D28D9") : Color(hex: "#F59E0B").opacity(0.15),
                        label: isDark ? "Modo oscuro" : "Modo claro"
                    ) {
                        Toggle("", isOn: $isDark).tint(Color.brand).labelsHidden()
                    }
                } header: { sectionHeader("Apariencia") }

                // MARK: Timer de descanso
                Section {
                    settingRowContent(
                        icon: "timer",
                        iconColor: Color.brand,
                        iconBg: Color.brandLight,
                        label: "Descanso"
                    ) {
                        Picker("", selection: $restDuration) {
                            Text("1 min").tag(60)
                            Text("1:30").tag(90)
                            Text("2 min").tag(120)
                            Text("3 min").tag(180)
                            Text("4 min").tag(240)
                            Text("5 min").tag(300)
                        }
                        .pickerStyle(.menu)
                        .tint(Color.brand)
                    }
                    .listRowBackground(Color.appCard)
                    .listRowSeparator(.hidden)
                    .listRowInsets(EdgeInsets(top: 6, leading: 16, bottom: 6, trailing: 16))
                } header: { sectionHeader("Entrenamiento") }

                // MARK: Perfil
                Section {
                    settingRow(
                        icon: esMujer ? "figure.stand.dress" : "figure.stand",
                        iconColor: esMujer ? Color(hex: "#EC4899") : Color.brand,
                        iconBg: esMujer ? Color(hex: "#EC4899").opacity(0.15) : Color.brandLight,
                        label: esMujer ? "Perfil femenino" : "Perfil masculino"
                    ) {
                        Toggle("", isOn: $esMujer).tint(Color(hex: "#EC4899")).labelsHidden()
                    }

                    if esMujer {
                        Button { showCicloConfig = true } label: {
                            settingRowContent(
                                icon: "calendar.badge.clock",
                                iconColor: Color(hex: "#EC4899"),
                                iconBg: Color(hex: "#EC4899").opacity(0.15),
                                label: "Configurar ciclo menstrual"
                            ) {
                                Image(systemName: "chevron.right")
                                    .font(.system(size: 13, weight: .semibold))
                                    .foregroundColor(.appMuted)
                            }
                        }
                        .buttonStyle(.plain)
                        .listRowBackground(Color.appCard)
                        .listRowSeparator(.hidden)
                        .listRowInsets(EdgeInsets(top: 6, leading: 16, bottom: 6, trailing: 16))
                    }
                } header: { sectionHeader("Perfil") }

                // MARK: Datos
                Section {
                    Button { showExport = true } label: {
                        settingRowContent(
                            icon: "square.and.arrow.up",
                            iconColor: Color.brand,
                            iconBg: Color.brandLight,
                            label: "Exportar datos"
                        ) {
                            Image(systemName: "chevron.right")
                                .font(.system(size: 13, weight: .semibold))
                                .foregroundColor(.appMuted)
                        }
                    }
                    .buttonStyle(.plain)
                    .listRowBackground(Color.appCard)
                    .listRowSeparator(.hidden)
                    .listRowInsets(EdgeInsets(top: 6, leading: 16, bottom: 6, trailing: 16))

                    Button {
                        HealthKitService.shared.requestAuthorization { ok in
                            healthKitStatus = ok ? "Conectado ✓" : "No disponible"
                        }
                    } label: {
                        settingRowContent(
                            icon: "heart.fill",
                            iconColor: Color(hex: "#EF4444"),
                            iconBg: Color(hex: "#EF4444").opacity(0.12),
                            label: "Apple Health"
                        ) {
                            if healthKitStatus.isEmpty {
                                Text("Conectar")
                                    .font(.system(size: 13, weight: .semibold))
                                    .foregroundColor(Color.brand)
                            } else {
                                Text(healthKitStatus)
                                    .font(.system(size: 13))
                                    .foregroundColor(.appMuted)
                            }
                        }
                    }
                    .buttonStyle(.plain)
                    .listRowBackground(Color.appCard)
                    .listRowSeparator(.hidden)
                    .listRowInsets(EdgeInsets(top: 6, leading: 16, bottom: 6, trailing: 16))
                } header: { sectionHeader("Datos") }
            }
            .listStyle(.insetGrouped)
            .scrollContentBackground(.hidden)
        }
        .background(Color.appBg.ignoresSafeArea())
        .navigationTitle("")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showCicloConfig) {
            CicloConfigSheet(
                duracion: $cicloDuracion,
                duracionRegla: $cicloDuracionRegla,
                ultimaReglaStr: $cicloUltimaReglaStr
            )
            .presentationDetents([.medium])
            .presentationDragIndicator(.visible)
        }
        .sheet(isPresented: $showExport) {
            ExportView()
                .presentationDetents([.medium, .large])
                .presentationDragIndicator(.visible)
        }
    }

    private func sectionHeader(_ texto: String) -> some View {
        Text(texto)
            .font(.system(size: 11, weight: .bold))
            .foregroundColor(.appMuted)
            .textCase(.uppercase)
            .tracking(0.5)
    }

    private func settingRow<T: View>(
        icon: String, iconColor: Color, iconBg: Color,
        label: String, @ViewBuilder trailing: () -> T
    ) -> some View {
        settingRowContent(icon: icon, iconColor: iconColor, iconBg: iconBg, label: label, trailing: trailing)
            .listRowBackground(Color.appCard)
            .listRowSeparator(.hidden)
            .listRowInsets(EdgeInsets(top: 6, leading: 16, bottom: 6, trailing: 16))
    }

    private func settingRowContent<T: View>(
        icon: String, iconColor: Color, iconBg: Color,
        label: String, @ViewBuilder trailing: () -> T
    ) -> some View {
        HStack(spacing: 14) {
            ZStack {
                RoundedRectangle(cornerRadius: 10).fill(iconBg).frame(width: 44, height: 44)
                Image(systemName: icon).font(.system(size: 20)).foregroundColor(iconColor)
            }
            Text(label).font(.system(size: 16, weight: .semibold)).foregroundColor(.appText)
            Spacer()
            trailing()
        }
        .padding(.vertical, 4)
        .listRowBackground(Color.appCard)
        .listRowSeparator(.hidden)
        .listRowInsets(EdgeInsets(top: 6, leading: 16, bottom: 6, trailing: 16))
    }
}

// MARK: - Ciclo config sheet
struct CicloConfigSheet: View {
    @Binding var duracion: Int
    @Binding var duracionRegla: Int
    @Binding var ultimaReglaStr: String
    @Environment(\.dismiss) var dismiss

    @State private var fecha = Date()

    private let df: DateFormatter = {
        let f = DateFormatter(); f.dateFormat = "yyyy-MM-dd"; return f
    }()

    var body: some View {
        VStack(spacing: 0) {
            // Handle
            Capsule().fill(Color.appMuted.opacity(0.4)).frame(width: 40, height: 4).padding(.top, 12)

            Text("Ciclo menstrual")
                .font(.system(size: 18, weight: .bold)).foregroundColor(.appText)
                .padding(.top, 16)

            Form {
                Section("Último inicio de regla") {
                    DatePicker("Fecha", selection: $fecha, displayedComponents: .date)
                        .datePickerStyle(.compact)
                        .environment(\.locale, Locale(identifier: "es_ES"))
                }

                Section("Duración del ciclo") {
                    Stepper("\(duracion) días", value: $duracion, in: 21...40)
                }

                Section("Duración de la regla") {
                    Stepper("\(duracionRegla) días", value: $duracionRegla, in: 2...10)
                }
            }
            .scrollContentBackground(.hidden)
            .background(Color.appBg)

            Button {
                ultimaReglaStr = df.string(from: fecha)
                dismiss()
            } label: {
                Text("Guardar")
                    .font(.system(size: 16, weight: .bold)).foregroundColor(.white)
                    .frame(maxWidth: .infinity).padding(.vertical, 14)
                    .background(Color(hex: "#EC4899")).cornerRadius(12)
            }
            .padding(.horizontal, 20).padding(.bottom, 20)
        }
        .background(Color.appBg.ignoresSafeArea())
        .onAppear {
            if let d = df.date(from: ultimaReglaStr) { fecha = d }
        }
    }
}
