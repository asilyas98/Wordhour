import SwiftUI
import PhotosUI
import WidgetKit

struct ContentView: View {
    @AppStorage(SettingsKey.language, store: AppGroup.defaults) private var languageRaw = WordLanguage.english.rawValue
    @AppStorage(SettingsKey.background, store: AppGroup.defaults) private var backgroundID = BackgroundPreset.defaultID
    @AppStorage(SettingsKey.dim, store: AppGroup.defaults) private var dim = 0.25

    @State private var photo: UIImage? = AppGroup.loadBackgroundImage()
    @State private var pickerItem: PhotosPickerItem?
    @State private var isSavingPhoto = false
    @State private var photoError = false

    private var language: WordLanguage { WordLanguage(rawValue: languageRaw) ?? .english }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 28) {
                    TimelineView(.periodic(from: .now, by: 30)) { context in
                        VStack(alignment: .leading, spacing: 28) {
                            previewSection(now: context.date)
                            languageSection
                            backgroundSection
                            earlierSection(now: context.date)
                        }
                    }
                    howToSection
                }
                .padding()
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("WordHour")
        }
        .onChange(of: languageRaw) { reloadWidgets() }
        .onChange(of: backgroundID) { reloadWidgets() }
        .onChange(of: pickerItem) { _, item in
            if let item { savePhoto(from: item) }
        }
        .alert("Couldn't use that photo", isPresented: $photoError) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("Try a different image.")
        }
    }

    // MARK: Preview

    private func previewSection(now: Date) -> some View {
        let word = WordBank.word(for: now, in: WordBank.words(for: language))
        let next = WordBank.nextHour(after: now)

        return VStack(alignment: .leading, spacing: 10) {
            ZStack {
                WordBackgroundView(backgroundID: backgroundID, photo: photo, dim: dim)
                WordTextView(word: word, language: language, style: .large, nextChange: next)
                    .padding(22)
            }
            .frame(height: 320)
            .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
            .shadow(color: .black.opacity(0.15), radius: 12, y: 6)
            .overlay {
                if isSavingPhoto {
                    ProgressView().tint(.white)
                }
            }

            Label {
                Text("New word in \(next, style: .relative)")
            } icon: {
                Image(systemName: "clock")
            }
            .font(.footnote)
            .foregroundStyle(.secondary)
        }
    }

    // MARK: Language

    private var languageSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader(title: "Language", systemImage: "globe")
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 10), count: 3), spacing: 10) {
                ForEach(WordLanguage.allCases) { lang in
                    let selected = lang == language
                    Button {
                        languageRaw = lang.rawValue
                    } label: {
                        VStack(spacing: 4) {
                            Text(lang.nativeName)
                                .font(.headline)
                                .lineLimit(1)
                                .minimumScaleFactor(0.7)
                            Text(lang.subtitle)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(
                            RoundedRectangle(cornerRadius: 14, style: .continuous)
                                .fill(selected ? Color.accentColor.opacity(0.15) : Color(.secondarySystemGroupedBackground))
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 14, style: .continuous)
                                .stroke(selected ? Color.accentColor : .clear, lineWidth: 2)
                        )
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    // MARK: Background

    private var backgroundSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader(title: "Background", systemImage: "photo.on.rectangle")

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    PhotosPicker(selection: $pickerItem, matching: .images) {
                        BackgroundTile(title: "Upload", selected: false) {
                            ZStack {
                                Color(.secondarySystemGroupedBackground)
                                Image(systemName: "plus")
                                    .font(.title2.weight(.semibold))
                                    .foregroundStyle(Color.accentColor)
                            }
                        }
                    }
                    .buttonStyle(.plain)

                    if let photo {
                        Button {
                            backgroundID = BackgroundPreset.photoID
                        } label: {
                            BackgroundTile(title: "My photo", selected: backgroundID == BackgroundPreset.photoID) {
                                Image(uiImage: photo)
                                    .resizable()
                                    .scaledToFill()
                            }
                        }
                        .buttonStyle(.plain)
                    }

                    ForEach(BackgroundPreset.all) { preset in
                        Button {
                            backgroundID = preset.id
                        } label: {
                            BackgroundTile(title: preset.name, selected: backgroundID == preset.id) {
                                preset.gradient
                            }
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.vertical, 4)
            }

            if backgroundID == BackgroundPreset.photoID {
                VStack(alignment: .leading, spacing: 6) {
                    Text("Darken photo so the word stays readable")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                    Slider(value: $dim, in: 0...0.7, onEditingChanged: { editing in
                        if !editing { reloadWidgets() }
                    })
                }
            }
        }
    }

    // MARK: Earlier words

    private func earlierSection(now: Date) -> some View {
        let list = WordBank.words(for: language)
        let start = WordBank.startOfHour(for: now)
        let hours = (1...6).compactMap { Calendar.current.date(byAdding: .hour, value: -$0, to: start) }

        return VStack(alignment: .leading, spacing: 12) {
            SectionHeader(title: "Earlier words", systemImage: "clock.arrow.circlepath")
            VStack(spacing: 0) {
                ForEach(hours, id: \.self) { hour in
                    let word = WordBank.word(for: hour, in: list)
                    HStack(alignment: .firstTextBaseline, spacing: 12) {
                        Text(hour, style: .time)
                            .font(.caption.monospacedDigit())
                            .foregroundStyle(.secondary)
                            .frame(width: 64, alignment: .leading)
                        VStack(alignment: .leading, spacing: 2) {
                            HStack(spacing: 6) {
                                Text(word.word).font(.body.weight(.semibold))
                                if let pron = word.pron {
                                    Text(pron).font(.caption.italic()).foregroundStyle(.secondary)
                                }
                            }
                            Text(word.meaning)
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }
                        Spacer(minLength: 0)
                    }
                    .padding(.vertical, 10)
                    if hour != hours.last { Divider() }
                }
            }
            .padding(.horizontal, 14)
            .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        }
    }

    // MARK: How to

    private var howToSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader(title: "Put it on your Home Screen", systemImage: "apps.iphone")
            VStack(alignment: .leading, spacing: 10) {
                Step(number: 1, text: "Touch and hold an empty spot on your Home Screen until the apps jiggle.")
                Step(number: 2, text: "Tap Edit (or +) in the top corner, then Add Widget.")
                Step(number: 3, text: "Search for WordHour and pick a size. Large looks best with a photo.")
                Step(number: 4, text: "For the Lock Screen: touch and hold it, tap Customize, then add WordHour.")
            }
            .padding(14)
            .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        }
    }

    // MARK: Actions

    private func savePhoto(from item: PhotosPickerItem) {
        isSavingPhoto = true
        Task {
            defer {
                isSavingPhoto = false
                pickerItem = nil
            }
            guard let data = try? await item.loadTransferable(type: Data.self),
                  let image = UIImage(data: data)
            else {
                photoError = true
                return
            }
            let resized = image.downsized(maxDimension: 1400)
            do {
                try AppGroup.saveBackgroundImage(resized)
                photo = resized
                backgroundID = BackgroundPreset.photoID
                reloadWidgets()
            } catch {
                photoError = true
            }
        }
    }

    private func reloadWidgets() {
        WidgetCenter.shared.reloadAllTimelines()
    }
}

// MARK: - Small views

private struct SectionHeader: View {
    let title: String
    let systemImage: String

    var body: some View {
        Label(title, systemImage: systemImage)
            .font(.headline)
    }
}

private struct BackgroundTile<Content: View>: View {
    let title: String
    let selected: Bool
    @ViewBuilder let content: () -> Content

    var body: some View {
        VStack(spacing: 6) {
            content()
                .frame(width: 72, height: 112)
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .stroke(selected ? Color.accentColor : Color.primary.opacity(0.1), lineWidth: selected ? 3 : 1)
                )
            Text(title)
                .font(.caption)
                .foregroundStyle(selected ? .primary : .secondary)
        }
    }
}

private struct Step: View {
    let number: Int
    let text: String

    var body: some View {
        HStack(alignment: .top, spacing: 10) {
            Text("\(number)")
                .font(.caption.weight(.bold))
                .foregroundStyle(.white)
                .frame(width: 22, height: 22)
                .background(Color.accentColor, in: Circle())
            Text(text)
                .font(.subheadline)
            Spacer(minLength: 0)
        }
    }
}

#Preview {
    ContentView()
}
