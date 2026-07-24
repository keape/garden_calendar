import SwiftUI

/// Catalogo dei concimi (organici/minerali) usati dall'utente, per orto.
/// I dati registrati qui vengono usati anche da diagnose-plant per arricchire l'analisi.
struct ConcimiView: View {
    @Environment(SupabaseRepository.self) private var repository
    @Environment(AuthManager.self) private var authManager
    @Environment(LanguageManager.self) private var lang

    @State private var orti: [Orto] = []
    @State private var selectedOrto: Orto?
    @State private var concimi: [Concime] = []
    @State private var showAddSheet = false
    @State private var errorMessage: String?

    var body: some View {
        Form {
            Section {
                if orti.isEmpty {
                    Text(lang.concimi.noGardens)
                        .font(.dmSans(15))
                        .foregroundStyle(AppTheme.textSecondary)
                } else {
                    Picker(lang.concimi.selectGarden, selection: $selectedOrto) {
                        ForEach(orti) { orto in
                            Text(orto.nome).tag(Orto?.some(orto))
                        }
                    }
                    .pickerStyle(.menu)
                    .font(.dmSans(15))
                }
            }
            .listRowBackground(AppTheme.cardBackground)

            Section {
                if concimi.isEmpty {
                    Text(lang.concimi.noConcimi)
                        .font(.dmSans(15))
                        .foregroundStyle(AppTheme.textSecondary)
                } else {
                    ForEach(concimi) { concime in
                        concimeRow(concime)
                    }
                    .onDelete(perform: delete)
                }
            }
            .listRowBackground(AppTheme.cardBackground)

            Section {
                Button {
                    showAddSheet = true
                } label: {
                    Label(lang.concimi.addButton, systemImage: "plus.circle")
                        .font(.dmSans(15))
                }
                .disabled(selectedOrto == nil)
            }
            .listRowBackground(AppTheme.cardBackground)
        }
        .scrollContentBackground(.hidden)
        .background(AppTheme.backgroundCream)
        .navigationTitle(lang.concimi.navTitle)
        .task { await loadOrti() }
        .onChange(of: selectedOrto) { _, _ in
            Task { await loadConcimi() }
        }
        .sheet(isPresented: $showAddSheet) {
            if let selectedOrto {
                AddConcimeSheet(orto: selectedOrto) {
                    await loadConcimi()
                }
            }
        }
        .alert(lang.common.error, isPresented: Binding(
            get: { errorMessage != nil },
            set: { if !$0 { errorMessage = nil } }
        )) {
            Button(lang.common.ok, role: .cancel) {}
        } message: {
            Text(errorMessage ?? "")
        }
    }

    private func concimeRow(_ concime: Concime) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(concime.nome)
                    .font(.dmSans(15, weight: .medium))
                    .foregroundStyle(AppTheme.textPrimary)
                Spacer()
                Text(concime.tipo == .organico ? lang.concimi.typeOrganico : lang.concimi.typeMinerale)
                    .font(.dmSans(12))
                    .foregroundStyle(AppTheme.textSecondary)
            }
            if let npk = concime.npk, !npk.isEmpty {
                Text("NPK \(npk)")
                    .font(.dmSans(12))
                    .foregroundStyle(AppTheme.textSecondary)
            }
            if let marca = concime.marca, !marca.isEmpty {
                Text(marca)
                    .font(.dmSans(12))
                    .foregroundStyle(AppTheme.textSecondary)
            }
        }
    }

    private func loadOrti() async {
        guard let userId = authManager.user?.id else { return }
        do {
            orti = try await repository.fetchOrti(userId: userId)
            if selectedOrto == nil {
                selectedOrto = orti.first
            }
            await loadConcimi()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    private func loadConcimi() async {
        guard let ortoId = selectedOrto?.id else {
            concimi = []
            return
        }
        do {
            concimi = try await repository.fetchConcimi(ortoId: ortoId)
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    private func delete(at offsets: IndexSet) {
        let toDelete = offsets.map { concimi[$0] }
        concimi.remove(atOffsets: offsets)
        Task {
            for concime in toDelete {
                do {
                    try await repository.removeConcime(id: concime.id)
                } catch {
                    errorMessage = error.localizedDescription
                }
            }
        }
    }
}

// MARK: - Add Sheet

private struct AddConcimeSheet: View {
    @Environment(SupabaseRepository.self) private var repository
    @Environment(AuthManager.self) private var authManager
    @Environment(LanguageManager.self) private var lang
    @Environment(\.dismiss) private var dismiss

    let orto: Orto
    let onSaved: () async -> Void

    @State private var nome = ""
    @State private var tipo: TipoConcime = .organico
    @State private var npk = ""
    @State private var marca = ""
    @State private var note = ""
    @State private var isSaving = false
    @State private var errorMessage: String?

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField(lang.concimi.nameField, text: $nome)
                        .font(.dmSans(15))

                    Picker(lang.concimi.typeField, selection: $tipo) {
                        Text(lang.concimi.typeOrganico).tag(TipoConcime.organico)
                        Text(lang.concimi.typeMinerale).tag(TipoConcime.minerale)
                    }
                    .pickerStyle(.segmented)
                }

                Section {
                    TextField(lang.concimi.npkField, text: $npk)
                        .font(.dmSans(15))
                    TextField(lang.concimi.brandField, text: $marca)
                        .font(.dmSans(15))
                    TextField(lang.concimi.noteField, text: $note)
                        .font(.dmSans(15))
                }
            }
            .navigationTitle(lang.concimi.addButton)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(lang.common.cancel) { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(lang.common.save) {
                        Task { await save() }
                    }
                    .disabled(nome.trimmingCharacters(in: .whitespaces).isEmpty || isSaving)
                }
            }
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

    private func save() async {
        guard let userId = authManager.user?.id else { return }
        isSaving = true
        defer { isSaving = false }
        do {
            let create = Concime.Create(
                userId: userId,
                ortoId: orto.id,
                nome: nome.trimmingCharacters(in: .whitespaces),
                tipo: tipo,
                npk: npk.isEmpty ? nil : npk,
                marca: marca.isEmpty ? nil : marca,
                note: note.isEmpty ? nil : note
            )
            try await repository.addConcime(create)
            await onSaved()
            dismiss()
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}

#Preview {
    NavigationStack {
        ConcimiView()
            .environment(SupabaseRepository.shared)
            .environment(AuthManager.shared)
            .environment(LanguageManager.shared)
    }
}
