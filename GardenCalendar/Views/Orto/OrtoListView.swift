import SwiftUI
import CoreLocation

struct OrtoListView: View {
    @Environment(SupabaseRepository.self) private var repository
    @Environment(AuthManager.self) private var authManager
    @Environment(LanguageManager.self) private var lang

    @State private var orti: [Orto] = []
    @State private var fotoPerOrto: [UUID: [String]] = [:]
    @State private var showNewOrto = false
    @State private var showWishlist = false
    @State private var showSettings = false
    @State private var newNome = ""
    @State private var newLuogo = ""
    @State private var newInterno = false
    @State private var ortoToDelete: Orto?
    @State private var showDeleteConfirm = false
    @State private var errorMessage: String?
    @State private var locationHelper = LocationHelper()
    @State private var resolvedLatitude: Double?
    @State private var resolvedLongitude: Double?
    @State private var isGeocoding = false
    @State private var geocodedLuogo = ""
    @State private var hasLoaded = false
    @State private var weatherWarning: String?

    var body: some View {
        NavigationStack {
            Group {
                if !hasLoaded {
                    ProgressView()
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else if orti.isEmpty {
                    emptyState
                } else {
                    ScrollView {
                        LazyVStack(spacing: 14) {
                            ForEach(orti) { orto in
                                NavigationLink(value: orto) {
                                    OrtoCardRow(orto: orto, foto: fotoPerOrto[orto.id] ?? [])
                                }
                                .buttonStyle(.plain)
                                .contextMenu {
                                    Button(role: .destructive) {
                                        ortoToDelete = orto
                                        showDeleteConfirm = true
                                    } label: {
                                        Label(lang.common.delete, systemImage: "trash")
                                    }
                                }
                            }
                        }
                        .padding(.horizontal, 16)
                        .padding(.top, 8)
                    }
                }
            }
            .background(AppTheme.backgroundCream)
            .navigationTitle(lang.garden.navTitle)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button(action: { showWishlist = true }) {
                        Image(systemName: "heart")
                    }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button(action: { showNewOrto = true }) {
                        Image(systemName: "plus")
                    }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showSettings = true
                    } label: {
                        Image(systemName: "gearshape")
                    }
                    .accessibilityLabel(lang.tabs.settings)
                }
            }
            .navigationDestination(for: Orto.self) { orto in
                OrtoDetailView(orto: orto)
            }
            .navigationDestination(isPresented: $showWishlist) {
                WishlistView()
            }
            .sheet(isPresented: $showNewOrto) {
                newOrtoSheet
            }
            .sheet(isPresented: $showSettings) {
                SettingsView()
            }
            .alert(lang.garden.deleteTitle, isPresented: $showDeleteConfirm, presenting: ortoToDelete) { orto in
                Button(lang.garden.deleteButton, role: .destructive) {
                    deleteOrto(orto)
                }
                Button(lang.common.cancel, role: .cancel) {}
            } message: { orto in
                Text(String(format: lang.garden.deleteConfirmMsgFormat, orto.nome))
            }
            .alert(lang.weatherWarnTitleOL, isPresented: Binding(
                get: { weatherWarning != nil },
                set: { if !$0 { weatherWarning = nil } }
            )) {
                Button(lang.common.ok, role: .cancel) {}
            } message: {
                Text(weatherWarning ?? "")
            }
            .onAppear { showWishlist = false }
            .task { await loadOrti() }
            .refreshable { await loadOrti() }
            .alert(lang.common.error, isPresented: Binding(
                get: { errorMessage != nil },
                set: { if !$0 { errorMessage = nil } }
            )) {
                Button(lang.common.ok, role: .cancel) {}
            } message: {
                Text(errorMessage ?? "")
            }
        }
    }

    // MARK: - Empty State

    private var emptyState: some View {
        ContentUnavailableView {
            Label(lang.garden.emptyTitle, systemImage: "figure.gardening")
        } description: {
            Text(lang.garden.emptyDesc)
        } actions: {
            Button(action: { showNewOrto = true }) {
                Label(lang.garden.newGardenButton, systemImage: "plus")
                    .fontWeight(.semibold)
            }
            .buttonStyle(.borderedProminent)
            .tint(AppTheme.primaryGreen)
        }
    }

    // MARK: - New Orto Sheet

    private var newOrtoSheet: some View {
        NavigationStack {
            Form {
                Section {
                    TextField(lang.garden.gardenNamePlaceholder, text: $newNome)
                        .autocorrectionDisabled()
                    Toggle(lang.garden.indoorToggle, isOn: $newInterno)
                        .tint(AppTheme.primaryGreen)
                } header: {
                    Text(lang.garden.gardenDetailsSection)
                } footer: {
                    if newInterno {
                        Text(lang.garden.indoorFooter)
                    }
                }

                if !newInterno {
                Section(lang.garden.locationSection) {
                    HStack {
                        TextField(lang.garden.citySearchPlaceholder, text: $newLuogo)
                            .autocorrectionDisabled()
                            .onSubmit { Task { await geocodeCityName() } }
                        if isGeocoding {
                            ProgressView().scaleEffect(0.75)
                        }
                    }

                    Button {
                        locationHelper.requestLocation()
                    } label: {
                        Label(
                            locationHelper.isLocating ? lang.garden.detectingGPS : lang.garden.useCurrentLocation,
                            systemImage: "location.fill"
                        )
                    }
                    .disabled(locationHelper.isLocating)

                    if let lat = resolvedLatitude, let lon = resolvedLongitude {
                        Label(String(format: "%.4f°, %.4f°", lat, lon), systemImage: "checkmark.circle.fill")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
                }

                Section {
                    Button(action: saveNewOrto) {
                        Text(lang.common.save)
                            .frame(maxWidth: .infinity)
                            .fontWeight(.semibold)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(AppTheme.primaryGreen)
                    .disabled(newNome.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
            .navigationTitle(lang.garden.newOrtoNavTitle)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button(lang.common.cancel) { showNewOrto = false }
                }
            }
            .onChange(of: locationHelper.location) { _, location in
                guard let location else { return }
                Task { await reverseGeocode(location) }
            }
            .onChange(of: newLuogo) { _, text in
                // Testo modificato a mano: le coordinate risolte non valgono più
                if text.trimmingCharacters(in: .whitespaces) != geocodedLuogo {
                    resolvedLatitude = nil
                    resolvedLongitude = nil
                }
            }
            .alert(lang.locDeniedTitleOL, isPresented: Binding(
                get: { locationHelper.permissionDenied },
                set: { if !$0 { locationHelper.permissionDenied = false } }
            )) {
                Button(lang.openSettingsOL) {
                    if let url = URL(string: UIApplication.openSettingsURLString) {
                        UIApplication.shared.open(url)
                    }
                }
                Button(lang.common.cancel, role: .cancel) {}
            } message: {
                Text(lang.locDeniedMsgOL)
            }
            .alert(lang.common.error, isPresented: Binding(
                get: { locationHelper.errorMessage != nil },
                set: { if !$0 { locationHelper.errorMessage = nil } }
            )) {
                Button(lang.common.ok, role: .cancel) {}
            } message: {
                Text(locationHelper.errorMessage ?? "")
            }
        }
        .presentationDetents([.medium])
    }

    // MARK: - Helpers

    private func loadOrti() async {
        defer { hasLoaded = true }
        guard let userId = authManager.user?.id else { return }
        do {
            orti = try await repository.fetchOrti(userId: userId)
            let piante = try await repository.fetchAllPiante(userId: userId)
            fotoPerOrto = Dictionary(grouping: piante.filter { $0.fotoUrl != nil }, by: \.ortoId)
                .mapValues { $0.compactMap(\.fotoUrl) }
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    private func saveNewOrto() {
        let nome = newNome.trimmingCharacters(in: .whitespaces)
        let luogo = newLuogo.trimmingCharacters(in: .whitespaces)
        guard let userId = authManager.user?.id else { return }
        let interno = newInterno
        var lat = interno ? nil : resolvedLatitude
        var lon = interno ? nil : resolvedLongitude
        let luogoFinal = interno ? "" : luogo
        showNewOrto = false
        newNome = ""
        newLuogo = ""
        newInterno = false
        resolvedLatitude = nil
        resolvedLongitude = nil
        geocodedLuogo = ""
        Task {
            // Geocodifica se l'utente ha scritto la città senza premere Return
            if !interno && lat == nil && !luogoFinal.isEmpty {
                let placemarks = try? await CLGeocoder().geocodeAddressString(luogoFinal)
                if let loc = placemarks?.first?.location {
                    lat = loc.coordinate.latitude
                    lon = loc.coordinate.longitude
                }
            }
            do {
                let nuovo = try await repository.createOrto(
                    userId: userId,
                    orto: Orto.Create(nome: nome, luogo: luogoFinal.isEmpty ? nil : luogoFinal, latitudine: lat, longitudine: lon, interno: interno)
                )
                orti.append(nuovo)
                if !interno && !luogoFinal.isEmpty && lat == nil {
                    weatherWarning = String(format: lang.weatherWarnMsgOL, luogoFinal)
                }
            } catch {
                errorMessage = error.localizedDescription
            }
        }
    }

    private func geocodeCityName() async {
        let text = newLuogo.trimmingCharacters(in: .whitespaces)
        guard !text.isEmpty else { return }
        isGeocoding = true
        defer { isGeocoding = false }
        let placemarks = try? await CLGeocoder().geocodeAddressString(text)
        if let loc = placemarks?.first?.location {
            geocodedLuogo = text
            resolvedLatitude = loc.coordinate.latitude
            resolvedLongitude = loc.coordinate.longitude
        } else {
            resolvedLatitude = nil
            resolvedLongitude = nil
        }
    }

    private func reverseGeocode(_ location: CLLocation) async {
        isGeocoding = true
        defer { isGeocoding = false }
        resolvedLatitude = location.coordinate.latitude
        resolvedLongitude = location.coordinate.longitude
        let placemarks = try? await CLGeocoder().reverseGeocodeLocation(location)
        if let placemark = placemarks?.first {
            let name = placemark.locality ?? placemark.administrativeArea ?? placemark.country ?? ""
            geocodedLuogo = name.trimmingCharacters(in: .whitespaces)
            newLuogo = name
        } else {
            geocodedLuogo = newLuogo.trimmingCharacters(in: .whitespaces)
        }
    }

    private func deleteOrto(_ orto: Orto) {
        Task {
            do {
                try await repository.deleteOrto(id: orto.id)
                orti.removeAll { $0.id == orto.id }
            } catch {
                errorMessage = error.localizedDescription
            }
        }
    }
}

// MARK: - Orto Card Row

struct OrtoCardRow: View {
    let orto: Orto
    let foto: [String]

    var body: some View {
        ZStack(alignment: .bottomLeading) {
            if foto.isEmpty {
                Rectangle()
                    .fill(AppTheme.primaryGreen.opacity(0.12))
                    .overlay {
                        Image(systemName: "tree.fill")
                            .font(.system(size: 40))
                            .foregroundStyle(AppTheme.primaryGreen)
                    }
            } else {
                MosaicView(urls: foto)
            }

            LinearGradient(
                colors: [.clear, .black.opacity(0.55)],
                startPoint: .top,
                endPoint: .bottom
            )
            .frame(height: 70)
            .frame(maxWidth: .infinity, alignment: .bottom)
            .frame(maxHeight: .infinity, alignment: .bottom)

            VStack(alignment: .leading, spacing: 3) {
                Text(orto.nome)
                    .font(.dmSans(17, weight: .semibold))
                    .foregroundStyle(.white)

                if let luogo = orto.luogo, !luogo.isEmpty {
                    Label(luogo, systemImage: "mappin")
                        .font(.dmSans(12))
                        .foregroundStyle(.white.opacity(0.85))
                }
            }
            .padding(14)
        }
        .frame(height: 180)
        .frame(maxWidth: .infinity)
        .clipShape(RoundedRectangle(cornerRadius: 18))
        .shadow(color: .black.opacity(0.08), radius: 6, y: 2)
    }
}

private extension Array {
    func chunked(into size: Int) -> [[Element]] {
        guard size > 0 else { return [self] }
        return stride(from: 0, to: count, by: size).map {
            Array(self[$0..<Swift.min($0 + size, count)])
        }
    }
}

// MARK: - Mosaico foto piante

private struct MosaicView: View {
    let urls: [String]

    private static let maxTiles = 9

    private var capped: [String] { Array(urls.prefix(Self.maxTiles)) }
    private var overflow: Int { max(0, urls.count - Self.maxTiles) }

    /// Numero di colonne che tiene il mosaico il più possibile quadrato per il numero di tasselli presenti.
    private var columns: Int {
        let n = capped.count
        if n <= 1 { return 1 }
        return Int(ceil(sqrt(Double(n))))
    }

    private var rows: [[String]] {
        capped.chunked(into: columns)
    }

    var body: some View {
        GeometryReader { geo in
            VStack(spacing: 2) {
                ForEach(Array(rows.enumerated()), id: \.offset) { rowIndex, rowUrls in
                    HStack(spacing: 2) {
                        ForEach(Array(rowUrls.enumerated()), id: \.offset) { colIndex, url in
                            let isLastTile = rowIndex == rows.count - 1 && colIndex == rowUrls.count - 1
                            tile(url, width: geo.size.width / CGFloat(rowUrls.count), height: geo.size.height / CGFloat(rows.count))
                                .overlay {
                                    if isLastTile && overflow > 0 {
                                        Color.black.opacity(0.4)
                                        Text("+\(overflow)")
                                            .font(.dmSans(16, weight: .bold))
                                            .foregroundStyle(.white)
                                    }
                                }
                        }
                    }
                }
            }
        }
        .clipped()
    }

    private func tile(_ urlString: String, width: CGFloat, height: CGFloat) -> some View {
        AsyncImage(url: URL(string: urlString)) { image in
            image
                .resizable()
                .scaledToFill()
        } placeholder: {
            AppTheme.primaryGreen.opacity(0.12)
        }
        .frame(width: width, height: height)
        .clipped()
    }
}

private extension LanguageManager {
    var locDeniedTitleOL: String { language == .it ? "Posizione non autorizzata" : "Location not authorized" }
    var locDeniedMsgOL: String {
        language == .it
            ? "Per usare la posizione attuale abilita l'accesso alla posizione per Garden Calendar nelle Impostazioni."
            : "To use your current location, enable location access for Garden Calendar in Settings."
    }
    var openSettingsOL: String { language == .it ? "Apri Impostazioni" : "Open Settings" }
    var weatherWarnTitleOL: String { language == .it ? "Città non trovata" : "City not found" }
    var weatherWarnMsgOL: String {
        language == .it
            ? "Non è stato possibile trovare \"%@\". L'orto è stato salvato, ma l'irrigazione basata sulla pioggia resta disattivata finché non correggi la posizione (modifica l'orto)."
            : "Could not find \"%@\". The garden was saved, but rain-based irrigation stays disabled until you fix the location (edit the garden)."
    }
}

#Preview {
    OrtoListView()
        .environment(SupabaseRepository.shared)
        .environment(AuthManager.shared)
        .environment(LanguageManager.shared)
}
