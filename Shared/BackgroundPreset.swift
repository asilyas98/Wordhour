import SwiftUI

struct BackgroundPreset: Identifiable {
    let id: String
    let name: String
    let colors: [Color]

    static let photoID = "photo"
    static let defaultID = "aurora"

    static let all: [BackgroundPreset] = [
        BackgroundPreset(id: "aurora", name: "Aurora", colors: [Color(hex: 0x0F2027), Color(hex: 0x2C5364), Color(hex: 0x00B4DB)]),
        BackgroundPreset(id: "midnight", name: "Midnight", colors: [Color(hex: 0x0F0C29), Color(hex: 0x302B63), Color(hex: 0x24243E)]),
        BackgroundPreset(id: "dusk", name: "Dusk", colors: [Color(hex: 0x355C7D), Color(hex: 0x6C5B7B), Color(hex: 0xC06C84)]),
        BackgroundPreset(id: "ocean", name: "Ocean", colors: [Color(hex: 0x1A2980), Color(hex: 0x26D0CE)]),
        BackgroundPreset(id: "forest", name: "Forest", colors: [Color(hex: 0x0B3D2E), Color(hex: 0x134E5E), Color(hex: 0x71B280)]),
        BackgroundPreset(id: "violet", name: "Violet", colors: [Color(hex: 0x4A00E0), Color(hex: 0x8E2DE2)]),
        BackgroundPreset(id: "ember", name: "Ember", colors: [Color(hex: 0x190A05), Color(hex: 0x870000), Color(hex: 0xD14B2A)]),
        BackgroundPreset(id: "slate", name: "Slate", colors: [Color(hex: 0x232526), Color(hex: 0x414345)]),
    ]

    static func preset(id: String) -> BackgroundPreset? {
        all.first { $0.id == id }
    }

    var gradient: LinearGradient {
        LinearGradient(colors: colors, startPoint: .topLeading, endPoint: .bottomTrailing)
    }
}

extension Color {
    init(hex: UInt32) {
        self.init(
            red: Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8) & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255
        )
    }
}
