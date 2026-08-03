import SwiftUI

/// Catalogo/knowledge base delle piante censite (`PlantKnowledge`): sfoglia, filtra per
/// categoria, mostra solo le "seminabili ora", apre la scheda dettaglio e permette di
/// aggiungere la pianta scelta a un orto dell'utente.
struct CatalogoView: View {
    @Environment(SupabaseRepository.self) private var repository
    @Environment(AuthManager.self) private var authManager
    @Environment(LanguageManager.self) private var lang

    @State private var catalogo: [PlantKnowledge] = []
    @State private var orti: [Orto] = []
    @State private var searchText = ""
    @State private var categoriaFiltro: PlantType? = nil
    @State private var soloSeminabiliOra = false
    @State private var difficoltaFiltro: String? = nil
    @State private var esposizioneFiltro: EsposizioneBucket? = nil
    @State private var meseRaccoltaFiltro: Int? = nil
    @State private var meseFiorituraFiltro: Int? = nil
    @State private var phFiltro: PhBucket? = nil
    @State private var portamentoFiltro: PortamentoBucket? = nil
    @State private var showFiltriSheet = false
    @State private var normals: MonthlyClimateNormals?

    @State private var detailKnowledge: PlantKnowledge? = nil
    @State private var pendingKnowledge: PlantKnowledge? = nil
    @State private var showChooseOrto = false
    @State private var addPiantaContext: AddPiantaContext? = nil
    @State private var showSettings = false

    private struct AddPiantaContext: Identifiable {
        let id = UUID()
        let knowledge: PlantKnowledge
        let orto: Orto?
    }

    private var columns: [GridItem] = [
        GridItem(.flexible(), spacing: 16),
        GridItem(.flexible(), spacing: 16),
    ]

    /// Mese corrente (1-12), corretto per l'emisfero del primo orto disponibile (fallback senza normali climatiche).
    private var meseEffettivo: Int {
        let mese = Calendar.current.component(.month, from: Date())
        let lat = orti.first?.latitudine ?? 45
        guard lat < 0 else { return mese }
        return ((mese - 1 + 6) % 12) + 1
    }

    private var filteredCatalogo: [PlantKnowledge] {
        var risultato = catalogo
        if let categoriaFiltro {
            risultato = risultato.filter { $0.tipo == categoriaFiltro }
        }
        if soloSeminabiliOra {
            let interno = orti.first?.interno ?? false
            let mese = normals != nil ? Calendar.current.component(.month, from: Date()) : meseEffettivo
            risultato = risultato.filter { pk in
                let window = SowingCalculator.compute(for: pk, normals: normals)
                let mesi = interno ? window.seminaInterno : window.seminaEsterno
                return mesi.contains(mese)
            }
        }
        if let difficoltaFiltro {
            risultato = risultato.filter { $0.difficolta?.lowercased() == difficoltaFiltro }
        }
        if let esposizioneFiltro {
            risultato = risultato.filter { esposizioneBucket(for: $0.esposizione) == esposizioneFiltro }
        }
        if let meseRaccoltaFiltro {
            risultato = risultato.filter { pk in
                let window = SowingCalculator.compute(for: pk, normals: normals)
                return window.raccolta.contains(meseRaccoltaFiltro)
            }
        }
        if let meseFiorituraFiltro {
            risultato = risultato.filter { pk in
                let window = SowingCalculator.compute(for: pk, normals: normals)
                return window.fioritura.contains(meseFiorituraFiltro)
            }
        }
        if let phFiltro {
            risultato = risultato.filter { phBucket(min: $0.phMin, max: $0.phMax) == phFiltro }
        }
        if let portamentoFiltro {
            risultato = risultato.filter { portamentoBucket(for: $0.portamento) == portamentoFiltro }
        }
        guard !searchText.isEmpty else { return risultato }
        return risultato.filter {
            $0.specieNome.localizedCaseInsensitiveContains(searchText)
                || ($0.specieNomeScentifico?.localizedCaseInsensitiveContains(searchText) ?? false)
        }
    }

    private var activeFilterCount: Int {
        [difficoltaFiltro != nil, esposizioneFiltro != nil, meseRaccoltaFiltro != nil,
         meseFiorituraFiltro != nil, phFiltro != nil, portamentoFiltro != nil]
            .filter { $0 }.count
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                HStack(spacing: 8) {
                    searchBar
                    filtersButton
                }
                .padding(.horizontal)
                .padding(.top, 8)

                categoryFilterBar
                    .padding(.top, 8)

                Toggle(lang.plants.seedableNowFilter, isOn: $soloSeminabiliOra)
                    .font(.dmSans(13, weight: .medium))
                    .toggleStyle(.switch)
                    .tint(AppTheme.primaryGreen)
                    .padding(.horizontal)
                    .padding(.top, 8)

                if filteredCatalogo.isEmpty {
                    Spacer()
                    ContentUnavailableView {
                        Label(lang.plants.emptyTitle, systemImage: "leaf")
                    } description: {
                        Text(lang.plants.emptyDesc)
                    }
                    Spacer()
                } else {
                    ScrollView {
                        LazyVGrid(columns: columns, spacing: 16) {
                            ForEach(filteredCatalogo) { pk in
                                Button(action: { detailKnowledge = pk }) {
                                    CatalogoCardView(knowledge: pk)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding()
                    }
                }
            }
            .background(AppTheme.backgroundCream)
            .navigationTitle(lang.plants.catalogNavTitle)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showSettings = true
                    } label: {
                        Image(systemName: "gearshape")
                    }
                    .accessibilityLabel(lang.tabs.settings)
                }
            }
            .sheet(isPresented: $showSettings) {
                SettingsView()
            }
            .sheet(item: $detailKnowledge) { knowledge in
                PlantDetailSheet(knowledge: knowledge, onAdd: { k in
                    handleAdd(k)
                }, orto: orti.first)
                .environment(lang)
            }
            .confirmationDialog(lang.plants.chooseGardenTitle, isPresented: $showChooseOrto, presenting: pendingKnowledge) { knowledge in
                ForEach(orti) { orto in
                    Button(orto.nome) {
                        addPiantaContext = AddPiantaContext(knowledge: knowledge, orto: orto)
                    }
                }
            }
            .sheet(isPresented: $showFiltriSheet) {
                filtriSheet
                    .environment(lang)
            }
            .sheet(item: $addPiantaContext) { context in
                AggiungiPiantaView(ortoId: context.orto?.id, orto: context.orto, initialKnowledge: context.knowledge)
                    .environment(lang)
            }
            .task { await loadData() }
            .refreshable { await loadData() }
        }
    }

    // MARK: - Search & Filters

    private var searchBar: some View {
        HStack {
            Image(systemName: "magnifyingglass")
                .foregroundStyle(.secondary)
            TextField(lang.plants.catalogSearchPlaceholder, text: $searchText)
                .autocorrectionDisabled()
            if !searchText.isEmpty {
                Button(action: { searchText = "" }) {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(.secondary)
                }
            }
        }
        .padding(12)
        .background(AppTheme.cardSecondary)
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    private var categoryFilterBar: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                categoryChip(label: lang.plants.categoryAllFilter, isSelected: categoriaFiltro == nil) {
                    categoriaFiltro = nil
                }
                ForEach(PlantType.allCases, id: \.self) { tipo in
                    categoryChip(label: tipo.emoji + " " + tipo.displayName, isSelected: categoriaFiltro == tipo) {
                        categoriaFiltro = tipo
                    }
                }
            }
            .padding(.horizontal)
        }
    }

    private var filtersButton: some View {
        Button {
            showFiltriSheet = true
        } label: {
            ZStack(alignment: .topTrailing) {
                Image(systemName: "slider.horizontal.3")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundStyle(AppTheme.textPrimary)
                    .padding(12)
                    .background(AppTheme.cardSecondary)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                if activeFilterCount > 0 {
                    Text("\(activeFilterCount)")
                        .font(.dmSans(10, weight: .bold))
                        .foregroundStyle(.white)
                        .padding(4)
                        .background(AppTheme.primaryGreen)
                        .clipShape(Circle())
                        .offset(x: 6, y: -6)
                }
            }
        }
        .accessibilityLabel(lang.plants.filtersButtonLabel)
    }

    private var monthAbbrs: [String] {
        let fmt = DateFormatter()
        fmt.locale = Locale(identifier: lang.dayDetail.dateLocale)
        return fmt.shortStandaloneMonthSymbols
    }

    private var filtriSheet: some View {
        NavigationStack {
            List {
                Section(lang.plants.difficultyFilterSection) {
                    ForEach(["facile", "media", "difficile"], id: \.self) { livello in
                        filtroRow(
                            label: livelloLabel(livello),
                            isSelected: difficoltaFiltro == livello
                        ) {
                            difficoltaFiltro = difficoltaFiltro == livello ? nil : livello
                        }
                    }
                }
                Section(lang.plants.exposureFilterSection) {
                    ForEach(EsposizioneBucket.allCases, id: \.self) { bucket in
                        filtroRow(
                            label: esposizioneLabel(bucket),
                            isSelected: esposizioneFiltro == bucket
                        ) {
                            esposizioneFiltro = esposizioneFiltro == bucket ? nil : bucket
                        }
                    }
                }
                Section(lang.plants.harvestMonthFilterSection) {
                    ForEach(1...12, id: \.self) { mese in
                        filtroRow(
                            label: monthAbbrs[mese - 1],
                            isSelected: meseRaccoltaFiltro == mese
                        ) {
                            meseRaccoltaFiltro = meseRaccoltaFiltro == mese ? nil : mese
                        }
                    }
                }
                Section(lang.plants.bloomMonthFilterSection) {
                    ForEach(1...12, id: \.self) { mese in
                        filtroRow(
                            label: monthAbbrs[mese - 1],
                            isSelected: meseFiorituraFiltro == mese
                        ) {
                            meseFiorituraFiltro = meseFiorituraFiltro == mese ? nil : mese
                        }
                    }
                }
                Section(lang.plants.phFilterSection) {
                    ForEach(PhBucket.allCases, id: \.self) { bucket in
                        filtroRow(
                            label: phLabel(bucket),
                            isSelected: phFiltro == bucket
                        ) {
                            phFiltro = phFiltro == bucket ? nil : bucket
                        }
                    }
                }
                Section(lang.plants.growthHabitFilterSection) {
                    ForEach(PortamentoBucket.allCases, id: \.self) { bucket in
                        filtroRow(
                            label: portamentoLabel(bucket),
                            isSelected: portamentoFiltro == bucket
                        ) {
                            portamentoFiltro = portamentoFiltro == bucket ? nil : bucket
                        }
                    }
                }
                Section {
                    Button(role: .destructive) {
                        difficoltaFiltro = nil
                        esposizioneFiltro = nil
                        meseRaccoltaFiltro = nil
                        meseFiorituraFiltro = nil
                        phFiltro = nil
                        portamentoFiltro = nil
                    } label: {
                        Text(lang.plants.resetFiltersButtonLabel)
                    }
                    .disabled(activeFilterCount == 0)
                }
            }
            .navigationTitle(lang.plants.filtersSheetTitle)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button(lang.plants.doneButtonLabel) {
                        showFiltriSheet = false
                    }
                }
            }
        }
    }

    private func filtroRow(label: String, isSelected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack {
                Text(label)
                    .foregroundStyle(AppTheme.textPrimary)
                Spacer()
                if isSelected {
                    Image(systemName: "checkmark")
                        .foregroundStyle(AppTheme.primaryGreen)
                }
            }
        }
    }

    private func livelloLabel(_ livello: String) -> String {
        switch livello {
        case "facile": return lang.plants.difficultyEasy
        case "media": return lang.plants.difficultyMedium
        default: return lang.plants.difficultyHard
        }
    }

    private func esposizioneLabel(_ bucket: EsposizioneBucket) -> String {
        switch bucket {
        case .sole: return lang.plants.exposureSun
        case .mezzaOmbra: return lang.plants.exposurePartialShade
        case .ombra: return lang.plants.exposureShade
        }
    }

    private func phLabel(_ bucket: PhBucket) -> String {
        switch bucket {
        case .acido: return lang.plants.phAcid
        case .neutro: return lang.plants.phNeutral
        case .alcalino: return lang.plants.phAlkaline
        }
    }

    private func portamentoLabel(_ bucket: PortamentoBucket) -> String {
        switch bucket {
        case .tappezzante: return lang.plants.habitGroundcover
        case .ricadente: return lang.plants.habitTrailing
        case .rampicante: return lang.plants.habitClimbing
        case .eretto: return lang.plants.habitUpright
        case .cespuglioso: return lang.plants.habitBushy
        }
    }

    private func categoryChip(label: String, isSelected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(label)
                .font(.dmSans(12, weight: .medium))
                .foregroundStyle(isSelected ? Color.white : AppTheme.textPrimary)
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
                .background(isSelected ? AppTheme.primaryGreen : AppTheme.cardBackground)
                .clipShape(Capsule())
                .overlay(Capsule().stroke(Color.secondary.opacity(0.2), lineWidth: isSelected ? 0 : 1))
        }
        .buttonStyle(.plain)
    }

    // MARK: - Add to garden

    private func handleAdd(_ knowledge: PlantKnowledge) {
        if orti.count <= 1 {
            addPiantaContext = AddPiantaContext(knowledge: knowledge, orto: orti.first)
        } else {
            pendingKnowledge = knowledge
            showChooseOrto = true
        }
    }

    // MARK: - Data

    private func loadData() async {
        do { catalogo = try await repository.fetchCatalogo() } catch {}
        if let userId = authManager.user?.id {
            do { orti = try await repository.fetchOrti(userId: userId) } catch {}
        }
        if let lat = orti.first?.latitudine, let lon = orti.first?.longitudine {
            normals = try? await ClimateNormalsClient.shared.fetchNormals(latitude: lat, longitude: lon)
        }
    }
}

// MARK: - Card

private struct CatalogoCardView: View {
    let knowledge: PlantKnowledge

    var body: some View {
        VStack(spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 12)
                    .fill(
                        LinearGradient(
                            colors: [AppTheme.primaryGreen.opacity(0.2), AppTheme.primaryGreen.opacity(0.05)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(height: 100)

                if let urlStr = knowledge.imageUrl, let url = URL(string: urlStr) {
                    AsyncImage(url: url) { phase in
                        switch phase {
                        case .success(let img):
                            img.resizable()
                                .scaledToFill()
                        case .failure:
                            Text(emojiForPlant(knowledge.specieNome))
                                .font(.system(size: 40))
                        default:
                            ProgressView()
                        }
                    }
                    .frame(height: 100)
                    .frame(maxWidth: .infinity)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                } else {
                    Text(emojiForPlant(knowledge.specieNome))
                        .font(.system(size: 40))
                }
            }

            VStack(alignment: .leading, spacing: 4) {
                Text(knowledge.specieNome)
                    .font(.dmSans(15, weight: .medium))
                    .foregroundStyle(AppTheme.textPrimary)
                    .lineLimit(1)

                if let tipo = knowledge.tipo {
                    Text(tipo.emoji + " " + tipo.displayName)
                        .font(.dmSans(12))
                        .foregroundStyle(AppTheme.textSecondary)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(12)
        .background(AppTheme.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: .black.opacity(0.04), radius: 6, y: 2)
    }
}

#Preview {
    CatalogoView()
        .environment(SupabaseRepository.shared)
        .environment(AuthManager.shared)
        .environment(LanguageManager.shared)
}
