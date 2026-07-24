import SwiftUI

struct WishlistView: View {
    @Environment(SupabaseRepository.self) private var repository
    @Environment(AuthManager.self) private var authManager
    @Environment(LanguageManager.self) private var lang

    @State private var items: [WishlistItem] = []
    @State private var selectedKnowledge: PlantKnowledge?
    @State private var errorMessage: String?

    var body: some View {
        Group {
            if items.isEmpty {
                ContentUnavailableView {
                    Label(lang.garden.wishlistEmptyTitle, systemImage: "heart")
                } description: {
                    Text(lang.garden.wishlistEmptyDesc)
                }
            } else {
                List {
                    ForEach(items) { item in
                        if let knowledge = item.plantKnowledge {
                            Button {
                                selectedKnowledge = knowledge
                            } label: {
                                WishlistRow(knowledge: knowledge)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .onDelete(perform: deleteItems)
                }
                .listStyle(.plain)
            }
        }
        .background(AppTheme.backgroundCream)
        .navigationTitle(lang.garden.wishlistNavTitle)
        .task { await loadWishlist() }
        .refreshable { await loadWishlist() }
        .sheet(item: $selectedKnowledge) { knowledge in
            PlantDetailSheet(knowledge: knowledge, onAdd: nil)
                .environment(repository)
                .environment(lang)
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

    private func loadWishlist() async {
        guard let userId = authManager.user?.id else { return }
        do {
            items = try await repository.fetchWishlist(userId: userId)
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    private func deleteItems(at offsets: IndexSet) {
        guard let userId = authManager.user?.id else { return }
        let toRemove = offsets.map { items[$0] }
        items.remove(atOffsets: offsets)
        Task {
            for item in toRemove {
                try? await repository.removeFromWishlist(userId: userId, plantKnowledgeId: item.plantKnowledgeId)
            }
        }
    }
}

// MARK: - Wishlist Row

private struct WishlistRow: View {
    let knowledge: PlantKnowledge

    var body: some View {
        HStack(spacing: 14) {
            ZStack {
                if let urlStr = knowledge.imageUrl, let url = URL(string: urlStr) {
                    AsyncImage(url: url) { image in
                        image
                            .resizable()
                            .scaledToFill()
                    } placeholder: {
                        Circle().fill(AppTheme.primaryGreen.opacity(0.12))
                    }
                    .frame(width: 44, height: 44)
                    .clipShape(Circle())
                } else {
                    Circle()
                        .fill(AppTheme.primaryGreen.opacity(0.12))
                        .frame(width: 44, height: 44)
                    Text(knowledge.tipo?.emoji ?? "🌱")
                        .font(.system(size: 20))
                }
            }

            VStack(alignment: .leading, spacing: 3) {
                Text(knowledge.specieNome)
                    .font(.dmSans(15, weight: .semibold))
                    .foregroundStyle(AppTheme.textPrimary)

                if let sci = knowledge.specieNomeScentifico {
                    Text(sci)
                        .font(.dmSans(12))
                        .italic()
                        .foregroundStyle(AppTheme.textSecondary)
                }
            }

            Spacer()

            Image(systemName: "chevron.right")
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(AppTheme.textSecondary.opacity(0.5))
        }
        .padding(.vertical, 4)
    }
}

#Preview {
    NavigationStack {
        WishlistView()
            .environment(SupabaseRepository.shared)
            .environment(AuthManager.shared)
            .environment(LanguageManager.shared)
    }
}
