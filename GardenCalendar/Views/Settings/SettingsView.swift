import SwiftUI


/// Impostazioni complete: profilo, meteo, aspetto, info app, eliminazione account.
struct SettingsView: View {
    @Environment(SupabaseRepository.self) private var repository
    @Environment(AuthManager.self) private var authManager
    @Environment(LanguageManager.self) private var lang
    @Environment(ThemeManager.self) private var themeManager
    @Environment(\.dismiss) private var dismiss

    // Profilo
    @State private var email = ""
    @State private var showLogoutConfirm = false

    // Meteo: soglia minima (mm) per considerare l'irrigazione fatta dalla pioggia
    @AppStorage("rainThreshold") private var rainThreshold: Double = 2.0

    // Notifiche
    @State private var notificationsEnabled = NotificationManager.shared.isEnabled
    @State private var notificationHour = NotificationManager.shared.notificationHour
    @State private var showNotificationsDenied = false

    // App Info
    @State private var appVersion = "1.0.0"
    @State private var buildNumber = "1"

    // Delete account
    @State private var showDeleteConfirm = false
    @State private var deleteConfirmText = ""
    @State private var isDeleting = false
    @State private var deleteError: String?
    @State private var showDeleteError = false

    var body: some View {
        NavigationStack {
            Form {
                // MARK: - Profilo
                Section(header: sectionHeader(lang.settings.profileSection)) {
                    HStack {
                        Image(systemName: "person.circle.fill")
                            .font(.title)
                            .foregroundStyle(AppTheme.primaryGreen)

                        VStack(alignment: .leading, spacing: 2) {
                            Text("Account")
                                .font(.dmSans(13))
                                .foregroundStyle(AppTheme.textSecondary)
                            Text(email)
                                .font(.dmSans(15))
                                .foregroundStyle(AppTheme.textPrimary)
                        }
                    }
                    .listRowBackground(AppTheme.cardBackground)

                    Button(role: .destructive, action: { showLogoutConfirm = true }) {
                        Label(lang.settings.logoutButton, systemImage: "rectangle.portrait.and.arrow.right")
                            .font(.dmSans(15))
                    }
                    .listRowBackground(AppTheme.cardBackground)

                    NavigationLink(destination: ConcimiView()) {
                        Label(lang.settings.concimiSection, systemImage: "leaf.circle")
                            .font(.dmSans(15))
                    }
                    .listRowBackground(AppTheme.cardBackground)
                }

                // MARK: - Meteo
                Section(
                    header: sectionHeader(lang.settings.weatherSection),
                    footer: Text(lang.rainThresholdMeaningFooter)
                        .font(.dmSans(12))
                        .foregroundStyle(AppTheme.textSecondary)
                ) {
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Image(systemName: "drop.fill")
                                .foregroundStyle(AppTheme.rainBlue)
                            Text(String(format: lang.settings.rainThresholdLabel, rainThreshold))
                                .font(.dmSans(15))
                        }

                        Stepper("", value: $rainThreshold, in: 1...50, step: 1)
                            .labelsHidden()

                        HStack {
                            Text("1 mm")
                                .font(.dmSans(11))
                                .foregroundStyle(AppTheme.textSecondary)
                            Spacer()
                            Text("50 mm")
                                .font(.dmSans(11))
                                .foregroundStyle(AppTheme.textSecondary)
                        }
                    }
                    .listRowBackground(AppTheme.cardBackground)
                }

                // MARK: - Notifiche
                Section(
                    header: sectionHeader(lang.settings.notificationsSection),
                    footer: Text(lang.settings.notifFooter)
                        .font(.dmSans(12))
                        .foregroundStyle(AppTheme.textSecondary)
                ) {
                    Toggle(isOn: $notificationsEnabled) {
                        Label(lang.settings.dailyReminderToggle, systemImage: "bell.badge")
                            .font(.dmSans(15))
                    }
                    .listRowBackground(AppTheme.cardBackground)
                    .onChange(of: notificationsEnabled) { _, newValue in
                        NotificationManager.shared.isEnabled = newValue
                        Task {
                            if newValue {
                                let granted = await NotificationManager.shared.requestAuthorization()
                                if !granted {
                                    notificationsEnabled = false
                                    NotificationManager.shared.isEnabled = false
                                    showNotificationsDenied = true
                                }
                            } else {
                                NotificationManager.shared.cancelAll()
                            }
                        }
                    }

                    if notificationsEnabled {
                        Picker(lang.settings.reminderHourPicker, selection: $notificationHour) {
                            ForEach(5..<13, id: \.self) { h in
                                Text(String(format: "%02d:00", h)).tag(h)
                            }
                        }
                        .pickerStyle(.menu)
                        .font(.dmSans(15))
                        .listRowBackground(AppTheme.cardBackground)
                        .onChange(of: notificationHour) { _, newValue in
                            NotificationManager.shared.notificationHour = newValue
                        }
                    }
                }

                // MARK: - Lingua
                Section(header: sectionHeader(lang.settings.languageSection)) {
                    Picker(lang.settings.languagePickerLabel, selection: Binding(
                        get: { LanguageManager.shared.language },
                        set: { LanguageManager.shared.language = $0 }
                    )) {
                        ForEach(AppLanguage.allCases, id: \.self) { l in
                            Text(l.displayName).tag(l)
                        }
                    }
                    .pickerStyle(.menu)
                    .font(.dmSans(15))
                    .listRowBackground(AppTheme.cardBackground)
                }

                // MARK: - Aspetto
                Section(header: sectionHeader(lang.settings.appearanceSection)) {
                    Picker(lang.settings.themePicker, selection: Binding(
                        get: { themeManager.theme },
                        set: { themeManager.theme = $0 }
                    )) {
                        Text(lang.settings.themeLight).tag(ThemeMode.light)
                        Text(lang.settings.themeDark).tag(ThemeMode.dark)
                        Text(lang.settings.themeAuto).tag(ThemeMode.automatic)
                    }
                    .pickerStyle(.menu)
                    .font(.dmSans(15))
                    .listRowBackground(AppTheme.cardBackground)
                }

                // MARK: - Info App
                Section(header: sectionHeader(lang.settings.infoSection)) {
                    HStack {
                        Text(lang.settings.versionLabel)
                            .font(.dmSans(15))
                            .foregroundStyle(AppTheme.textPrimary)
                        Spacer()
                        Text(appVersion)
                            .font(.dmSans(15))
                            .foregroundStyle(AppTheme.textSecondary)
                    }
                    .listRowBackground(AppTheme.cardBackground)

                    HStack {
                        Text("Build")
                            .font(.dmSans(15))
                            .foregroundStyle(AppTheme.textPrimary)
                        Spacer()
                        Text(buildNumber)
                            .font(.dmSans(15))
                            .foregroundStyle(AppTheme.textSecondary)
                    }
                    .listRowBackground(AppTheme.cardBackground)
                }

                // MARK: - Elimina account
                Section {
                    Button(role: .destructive, action: { showDeleteConfirm = true }) {
                        Label(lang.settings.deleteAccountButton, systemImage: "trash")
                            .font(.dmSans(15))
                            .frame(maxWidth: .infinity)
                    }
                    .listRowBackground(AppTheme.cardBackground)
                } footer: {
                    Text(lang.settings.deleteAccountFooter)
                        .font(.dmSans(12))
                        .foregroundStyle(AppTheme.textSecondary)
                }
            }
            .scrollContentBackground(.hidden)
            .background(AppTheme.backgroundCream)
            .navigationTitle(lang.settings.navTitle)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button(lang.common.done) { dismiss() }
                }
            }
            .alert(lang.settings.logoutConfirmTitle, isPresented: $showLogoutConfirm) {
                Button(lang.settings.logoutButton, role: .destructive) {
                    NotificationManager.shared.cancelAll()
                    Task { await authManager.signOut() }
                }
                Button(lang.common.cancel, role: .cancel) {}
            } message: {
                Text(lang.settings.logoutConfirmMsg)
            }
            .alert(lang.settings.deleteConfirmTitle, isPresented: $showDeleteConfirm) {
                TextField(lang.settings.deleteConfirmPlaceholder, text: $deleteConfirmText)
                Button(lang.settings.deleteConfirmButton, role: .destructive) {
                    performDelete()
                }
                .disabled(deleteConfirmText != lang.settings.deleteConfirmKeyword)
                Button(lang.common.cancel, role: .cancel) {}
            } message: {
                Text(lang.settings.deleteConfirmMsg)
            }
            .alert(lang.settings.notifDeniedTitle, isPresented: $showNotificationsDenied) {
                Button(lang.common.ok, role: .cancel) {}
            } message: {
                Text(lang.settings.notifDeniedMsg)
            }
            .alert(lang.auth.errorTitle, isPresented: $showDeleteError) {
                Button(lang.common.ok, role: .cancel) {}
            } message: {
                Text(deleteError ?? lang.auth.errorUnknown)
            }
            .overlay {
                if isDeleting {
                    ZStack {
                        Color.black.opacity(0.3).ignoresSafeArea()
                        ProgressView().controlSize(.large)
                            .padding(24)
                            .background(.regularMaterial)
                            .clipShape(RoundedRectangle(cornerRadius: 16))
                    }
                }
            }
            .onAppear {
                loadSettings()
            }
        }
    }

    private func sectionHeader(_ title: String) -> some View {
        Text(title)
            .font(.dmSans(12, weight: .semibold))
            .foregroundStyle(AppTheme.textSecondary)
            .textCase(nil)
    }

    private func loadSettings() {
        email = authManager.user?.email ?? ""
        if let version = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String {
            appVersion = version
        }
        if let build = Bundle.main.infoDictionary?["CFBundleVersion"] as? String {
            buildNumber = build
        }
    }

    private func performDelete() {
        guard !isDeleting else { return }
        isDeleting = true
        Task {
            defer { isDeleting = false }
            do {
                try await authManager.deleteAccount()
                // Sessione azzerata: ContentView torna al login.
            } catch {
                deleteError = error.localizedDescription
                showDeleteError = true
            }
        }
    }
}

// MARK: - Theme Mode

enum ThemeMode: String, CaseIterable {
    case light = "chiaro"
    case dark = "scuro"
    case automatic = "automatico"

    var colorScheme: ColorScheme? {
        switch self {
        case .light: return .light
        case .dark: return .dark
        case .automatic: return nil
        }
    }
}

@Observable
final class ThemeManager {
    static let shared = ThemeManager()

    var theme: ThemeMode {
        didSet {
            UserDefaults.standard.set(theme.rawValue, forKey: "appTheme")
        }
    }

    private init() {
        let saved = UserDefaults.standard.string(forKey: "appTheme") ?? ThemeMode.automatic.rawValue
        self.theme = ThemeMode(rawValue: saved) ?? .automatic
    }
}

#Preview {
    SettingsView()
        .environment(SupabaseRepository.shared)
        .environment(AuthManager.shared)
        .environment(LanguageManager.shared)
        .environment(ThemeManager.shared)
}

private extension LanguageManager {
    var rainThresholdMeaningFooter: String {
        language == .it
            ? "Soglia minima di pioggia: sotto questa quantità la pioggia non conta come irrigazione già fatta."
            : "Minimum rainfall: below this amount, rain does not count as irrigation already done."
    }
}
