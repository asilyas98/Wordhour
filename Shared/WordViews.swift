import SwiftUI
import UIKit

/// Gradient preset or the user's photo, with a dim layer so white text stays readable.
struct WordBackgroundView: View {
    let backgroundID: String
    let photo: UIImage?
    let dim: Double

    var body: some View {
        GeometryReader { geo in
            ZStack {
                if backgroundID == BackgroundPreset.photoID, let photo {
                    Image(uiImage: photo)
                        .resizable()
                        .scaledToFill()
                        .frame(width: geo.size.width, height: geo.size.height)
                        .clipped()
                    Color.black.opacity(dim)
                } else {
                    (BackgroundPreset.preset(id: backgroundID) ?? BackgroundPreset.all[0]).gradient
                    RadialGradient(
                        colors: [.white.opacity(0.18), .clear],
                        center: .topTrailing,
                        startRadius: 0,
                        endRadius: max(geo.size.width, geo.size.height)
                    )
                }
            }
        }
    }
}

enum WordCardStyle {
    case small, medium, large
}

struct WordTextView: View {
    let word: WordEntry
    let language: WordLanguage
    let style: WordCardStyle
    var nextChange: Date? = nil

    var body: some View {
        VStack(alignment: .leading, spacing: style == .small ? 4 : 8) {
            HStack(spacing: 6) {
                Text(language.badge)
                    .font(.system(size: 10, weight: .heavy, design: .rounded))
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2)
                    .background(.white.opacity(0.22), in: Capsule())
                Text(word.pos)
                    .font(.caption2.italic())
                    .opacity(0.85)
                Spacer(minLength: 0)
            }

            if style == .large { Spacer(minLength: 0) }

            Text(word.word)
                .font(.system(size: wordSize, weight: .bold, design: .serif))
                .lineLimit(style == .large ? 2 : 1)
                .minimumScaleFactor(0.45)

            if let pron = word.pron, style != .small {
                Text(pron)
                    .font(.callout.italic())
                    .opacity(0.8)
                    .lineLimit(1)
            }

            Text(word.meaning)
                .font(meaningFont)
                .lineLimit(style == .small ? 3 : (style == .large ? 4 : 2))
                .minimumScaleFactor(0.8)
                .opacity(0.95)

            if style == .large {
                Spacer(minLength: 0)
                if let nextChange {
                    Text("Next word at \(nextChange, style: .time)")
                        .font(.caption2.weight(.semibold))
                        .opacity(0.7)
                }
            }
        }
        .foregroundStyle(.white)
        .shadow(color: .black.opacity(0.35), radius: 3, y: 1)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
    }

    private var wordSize: CGFloat {
        switch style {
        case .small: return 24
        case .medium: return 32
        case .large: return 42
        }
    }

    private var meaningFont: Font {
        switch style {
        case .small: return .caption
        case .medium: return .subheadline
        case .large: return .title3
        }
    }
}
