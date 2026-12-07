import Foundation
import UIKit

/// Storage shared between the app and the widget extension.
enum AppGroup {
    static let id = "group.com.simpleai.wordhour"

    static let defaults: UserDefaults = UserDefaults(suiteName: id) ?? .standard

    static var containerURL: URL {
        FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: id)
            ?? FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
    }

    static var backgroundImageURL: URL {
        containerURL.appendingPathComponent("background.jpg")
    }

    static func saveBackgroundImage(_ image: UIImage) throws {
        guard let data = image.jpegData(compressionQuality: 0.88) else {
            throw CocoaError(.fileWriteUnknown)
        }
        try data.write(to: backgroundImageURL, options: .atomic)
    }

    static func loadBackgroundImage() -> UIImage? {
        UIImage(contentsOfFile: backgroundImageURL.path)
    }
}

enum SettingsKey {
    static let language = "language"
    static let background = "background"
    static let dim = "dim"
}

struct WordSettings {
    var language: WordLanguage
    var backgroundID: String
    var dim: Double

    static func load() -> WordSettings {
        let d = AppGroup.defaults
        let language = WordLanguage(rawValue: d.string(forKey: SettingsKey.language) ?? "") ?? .english
        let background = d.string(forKey: SettingsKey.background) ?? BackgroundPreset.defaultID
        let dim = d.object(forKey: SettingsKey.dim) as? Double ?? 0.25
        return WordSettings(language: language, backgroundID: background, dim: dim)
    }
}

extension UIImage {
    /// Shrinks so the longest side is at most `maxDimension` pixels.
    func downsized(maxDimension: CGFloat) -> UIImage {
        let longest = max(size.width, size.height)
        guard longest > maxDimension, longest > 0 else { return self }
        let ratio = maxDimension / longest
        let newSize = CGSize(width: (size.width * ratio).rounded(), height: (size.height * ratio).rounded())
        return render(canvas: newSize, drawRect: CGRect(origin: .zero, size: newSize))
    }

    /// Crops and scales to exactly fill `target` points at `scale`.
    /// Widgets reject images much larger than the widget itself, so the
    /// widget always calls this before showing a photo.
    func aspectFilled(to target: CGSize, scale: CGFloat) -> UIImage {
        let canvas = CGSize(width: (target.width * scale).rounded(), height: (target.height * scale).rounded())
        guard canvas.width > 0, canvas.height > 0, size.width > 0, size.height > 0 else { return self }
        let ratio = max(canvas.width / size.width, canvas.height / size.height)
        let drawSize = CGSize(width: size.width * ratio, height: size.height * ratio)
        let origin = CGPoint(x: (canvas.width - drawSize.width) / 2, y: (canvas.height - drawSize.height) / 2)
        return render(canvas: canvas, drawRect: CGRect(origin: origin, size: drawSize))
    }

    private func render(canvas: CGSize, drawRect: CGRect) -> UIImage {
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        format.opaque = true
        return UIGraphicsImageRenderer(size: canvas, format: format).image { _ in
            draw(in: drawRect)
        }
    }
}
