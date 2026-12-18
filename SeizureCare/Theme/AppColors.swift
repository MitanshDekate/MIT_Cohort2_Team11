import SwiftUI
import Combine

extension Color {
    init(hex: UInt) {
        self.init(red: Double((hex >> 16) & 0xFF) / 255,
                  green: Double((hex >> 8) & 0xFF) / 255,
                  blue: Double(hex & 0xFF) / 255)
    }

    // Purples
    static let primaryPurple  = Color(hex: 0x5B2BD9)
    static let gradientPurple = Color(hex: 0x7959DF)
    static let lightPurple    = Color(hex: 0x9276EA)
    static let lavenderTint   = Color(hex: 0xF0ECFF)
    static let softLavender   = Color(hex: 0xE7E0FC)

    // Backgrounds and text
    static let appBackground  = Color(hex: 0xF7F6FF)
    static let cardBackground = Color.white
    static let primaryText    = Color(hex: 0x171725)
    static let secondaryText  = Color(hex: 0x626780)

    // Warning
    static let warningRed        = Color(hex: 0xFF4654)
    static let warningBackground = Color(hex: 0xFFF0F3)

    // Sleep stages (approximated from the Figma file)
    static let stageAwake = Color(hex: 0xFF9F43)
    static let stageREM   = Color(hex: 0x4FB8E8)
    static let stageCore  = Color(hex: 0x3B82F6)
    static let stageDeep  = Color(hex: 0x5B4FE0)
}
