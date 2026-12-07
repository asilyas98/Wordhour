import Foundation

enum WordLanguage: String, CaseIterable, Identifiable, Codable {
    case english = "en"
    case spanish = "es"
    case french = "fr"
    case arabic = "ar"
    case turkish = "tr"
    case russian = "ru"

    var id: String { rawValue }

    var name: String {
        switch self {
        case .english: return "English"
        case .spanish: return "Spanish"
        case .french: return "French"
        case .arabic: return "Arabic"
        case .turkish: return "Turkish"
        case .russian: return "Russian"
        }
    }

    var nativeName: String {
        switch self {
        case .english: return "English"
        case .spanish: return "Español"
        case .french: return "Français"
        case .arabic: return "العربية"
        case .turkish: return "Türkçe"
        case .russian: return "Русский"
        }
    }

    /// Small line shown under the language name in the picker.
    var subtitle: String { self == .english ? "Academic" : name }

    var badge: String { rawValue.uppercased() }
}

struct WordEntry: Codable, Hashable {
    let word: String
    let pos: String
    let meaning: String
    /// Romanization for non-Latin scripts (Arabic, Russian).
    let pron: String?

    static let fallback = WordEntry(
        word: "serendipity",
        pos: "noun",
        meaning: "finding something good by happy chance",
        pron: nil
    )
}

enum WordBank {
    /// Loads the bundled word list for a language (Shared/Words/<code>.json).
    static func words(for language: WordLanguage) -> [WordEntry] {
        guard let url = Bundle.main.url(forResource: language.rawValue, withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let list = try? JSONDecoder().decode([WordEntry].self, from: data),
              !list.isEmpty
        else { return [.fallback] }
        return list
    }

    static func startOfHour(for date: Date) -> Date {
        Calendar.current.dateInterval(of: .hour, for: date)?.start ?? date
    }

    static func nextHour(after date: Date) -> Date {
        Calendar.current.date(byAdding: .hour, value: 1, to: startOfHour(for: date)) ?? date
    }

    /// Same word for everyone during a given hour. A coprime stride walks the
    /// whole list in a shuffled-looking order before any word repeats.
    static func word(for date: Date, in list: [WordEntry]) -> WordEntry {
        guard !list.isEmpty else { return .fallback }
        let n = list.count
        let hour = Int((startOfHour(for: date).timeIntervalSince1970 / 3600).rounded(.down))
        let index = ((hour % n) * stride(for: n)) % n
        return list[index]
    }

    private static func stride(for n: Int) -> Int {
        for p in [37, 41, 43, 47, 53, 59, 61, 67, 71, 73, 79, 83, 89, 97] where gcd(p, n) == 1 {
            return p
        }
        return 1
    }

    private static func gcd(_ a: Int, _ b: Int) -> Int {
        b == 0 ? a : gcd(b, a % b)
    }
}
