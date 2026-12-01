import SwiftUI

@main
struct GardenCalendarApp: App {
    @State private var authManager = AuthManager.shared
    @State private var repository = SupabaseRepository.shared
    @State private var langManager = LanguageManager.shared
    @State private var catalogService = PlantCatalogService.shared
    @State private var themeManager = ThemeManager.shared

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(authManager)
                .environment(repository)
                .environment(langManager)
                .environment(catalogService)
                .environment(themeManager)
                .preferredColorScheme(themeManager.theme.colorScheme)
                .onAppear {
                    authManager.startObserving()
                }
                .onOpenURL { url in
                    // Ritorno dal pannello Google: se l'SDK lo riconosce, non è un deep link di Supabase.
                    if GoogleSignInCoordinator.handle(url: url) { return }
                    Task {
                        await authManager.handleDeepLink(url: url)
                    }
                }
        }
    }
}
