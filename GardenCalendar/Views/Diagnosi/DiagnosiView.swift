import SwiftUI
import PhotosUI
import Functions

struct DiagnosiView: View {
    @Environment(SupabaseRepository.self) private var repository
    @Environment(AuthManager.self) private var authManager
    @Environment(LanguageManager.self) private var lang

    @State private var piante: [PiantaColtivata] = []
    @State private var selectedPianta: PiantaColtivata?
    @State private var concimi: [Concime] = []
    @State private var selectedConcime: Concime?
    @State private var selectedImage: UIImage?
    @State private var photoItem: PhotosPickerItem?
    @State private var showCamera = false
    @State private var showSettings = false
    @State private var isLoading = false
    @State private var diagnosis: String?
    @State private var errorMessage: String?

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    plantPicker

                    concimePicker

                    photoSection

                    analyzeButton

                    if isLoading {
                        ProgressView(lang.diagnosis.analyzing)
                            .padding()
                    }

                    if let diagnosis {
                        resultCard(diagnosis)
                    }
                }
                .padding()
            }
            .background(AppTheme.backgroundCream)
            .navigationTitle(lang.diagnosis.navTitle)
            .navigationBarTitleDisplayMode(.large)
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
            .task { await loadPiante() }
            .onChange(of: selectedPianta) { _, newPianta in
                selectedConcime = nil
                Task { await loadConcimi(for: newPianta) }
            }
            .sheet(isPresented: $showCamera) {
                CameraPicker { image in
                    selectedImage = image
                }
                .ignoresSafeArea()
            }
            .onChange(of: photoItem) { _, newItem in
                guard let newItem else { return }
                Task { await loadPickedPhoto(newItem) }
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

    // MARK: - Sections

    private var plantPicker: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(lang.diagnosis.step1Title)
                .font(.dmSans(15, weight: .semibold))
                .foregroundStyle(AppTheme.textPrimary)

            if piante.isEmpty {
                Text(lang.diagnosis.noPlants)
                    .font(.dmSans(15))
                    .foregroundStyle(AppTheme.textSecondary)
            } else {
                Picker(lang.diagnosis.selectPlant, selection: $selectedPianta) {
                    Text(lang.diagnosis.selectPlant).tag(PiantaColtivata?.none)
                    ForEach(piante) { pianta in
                        Text(pianta.nomePersonalizzato).tag(PiantaColtivata?.some(pianta))
                    }
                }
                .pickerStyle(.menu)
                .tint(AppTheme.primaryGreen)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(AppTheme.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }

    private var concimePicker: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(lang.diagnosis.step2Title)
                .font(.dmSans(15, weight: .semibold))
                .foregroundStyle(AppTheme.textPrimary)

            if selectedPianta == nil {
                Text(lang.diagnosis.selectPlantFirst)
                    .font(.dmSans(15))
                    .foregroundStyle(AppTheme.textSecondary)
            } else if concimi.isEmpty {
                Text(lang.diagnosis.noConcimiConfigured)
                    .font(.dmSans(15))
                    .foregroundStyle(AppTheme.textSecondary)
            } else {
                Picker(lang.diagnosis.selectConcime, selection: $selectedConcime) {
                    Text(lang.diagnosis.noConcimeOption).tag(Concime?.none)
                    ForEach(concimi) { concime in
                        Text(concime.nome).tag(Concime?.some(concime))
                    }
                }
                .pickerStyle(.menu)
                .tint(AppTheme.primaryGreen)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(AppTheme.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }

    private var photoSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(lang.diagnosis.step3Title)
                .font(.dmSans(15, weight: .semibold))
                .foregroundStyle(AppTheme.textPrimary)

            if let selectedImage {
                Image(uiImage: selectedImage)
                    .resizable()
                    .scaledToFit()
                    .frame(maxHeight: 260)
                    .clipShape(RoundedRectangle(cornerRadius: 16))
            }

            HStack(spacing: 12) {
                Button {
                    showCamera = true
                } label: {
                    Label(lang.diagnosis.takePhoto, systemImage: "camera.fill")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .tint(AppTheme.primaryGreen)

                PhotosPicker(selection: $photoItem, matching: .images, photoLibrary: .shared()) {
                    Label(lang.diagnosis.chooseFromLibrary, systemImage: "photo.on.rectangle")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered)
            }
        }
    }

    private var analyzeButton: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(lang.diagnosis.step4Title)
                .font(.dmSans(15, weight: .semibold))
                .foregroundStyle(AppTheme.textPrimary)

            Button {
                Task { await analyze() }
            } label: {
                Text(lang.diagnosis.analyzeButton)
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .tint(AppTheme.ctaDarkGreen)
            .disabled(selectedPianta == nil || selectedImage == nil || isLoading)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func resultCard(_ text: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(lang.diagnosis.resultTitle)
                .font(.lora(18))
                .foregroundStyle(AppTheme.textPrimary)
            Text(text)
                .font(.dmSans(15))
                .foregroundStyle(AppTheme.textPrimary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(AppTheme.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }

    // MARK: - Actions

    private func loadPiante() async {
        guard let userId = authManager.user?.id else { return }
        do {
            piante = try await repository.fetchAllPiante(userId: userId)
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    private func loadConcimi(for pianta: PiantaColtivata?) async {
        guard let pianta else {
            concimi = []
            return
        }
        do {
            concimi = try await repository.fetchConcimi(ortoId: pianta.ortoId)
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    private func loadPickedPhoto(_ item: PhotosPickerItem) async {
        do {
            guard let data = try await item.loadTransferable(type: Data.self),
                  let image = UIImage(data: data) else { return }
            selectedImage = image
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    private func analyze() async {
        guard let pianta = selectedPianta, let image = selectedImage else {
            errorMessage = lang.diagnosis.errorMissingPlantOrPhoto
            return
        }
        guard let jpeg = image.resized(maxDimension: 1024).jpegData(compressionQuality: 0.6) else { return }

        isLoading = true
        diagnosis = nil
        defer { isLoading = false }

        do {
            let base64 = "data:image/jpeg;base64,\(jpeg.base64EncodedString())"
            let response = try await repository.diagnosePlant(piantaId: pianta.id, imageBase64: base64, concimeId: selectedConcime?.id, language: lang.language.rawValue)
            diagnosis = response.diagnosis
        } catch {
            errorMessage = Self.describeError(error)
        }
    }

    private static func describeError(_ error: Error) -> String {
        if case FunctionsError.httpError(_, let data) = error,
           let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any] {
            let message = json["error"] as? String
            let details = json["details"] as? String
            return [message, details].compactMap { $0 }.joined(separator: " — ")
        }
        return error.localizedDescription
    }
}

private extension UIImage {
    func resized(maxDimension: CGFloat) -> UIImage {
        let largestSide = max(size.width, size.height)
        guard largestSide > maxDimension else { return self }
        let scale = maxDimension / largestSide
        let newSize = CGSize(width: size.width * scale, height: size.height * scale)
        let renderer = UIGraphicsImageRenderer(size: newSize)
        return renderer.image { _ in draw(in: CGRect(origin: .zero, size: newSize)) }
    }
}
