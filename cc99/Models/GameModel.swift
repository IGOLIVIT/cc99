//
//  GameModel.swift
//  QuantumQuest
//
//  Data models for the game
//

import Foundation
import SwiftUI

// MARK: - Game Element
struct GameElement: Identifiable, Codable, Equatable {
    let id: UUID
    var type: ElementType
    var position: GridPosition
    var isLocked: Bool
    var energy: Int
    
    init(id: UUID = UUID(), type: ElementType, position: GridPosition, isLocked: Bool = false, energy: Int = 0) {
        self.id = id
        self.type = type
        self.position = position
        self.isLocked = isLocked
        self.energy = energy
    }
    
    enum ElementType: String, Codable, CaseIterable {
        case quantum
        case photon
        case electron
        case neutron
        case proton
        
        var color: Color {
            switch self {
            case .quantum: return Color(hex: "#E9C24C")
            case .photon: return Color(hex: "#4CE9C2")
            case .electron: return Color(hex: "#C24CE9")
            case .neutron: return Color(hex: "#E94C4C")
            case .proton: return Color(hex: "#4CE94C")
            }
        }
        
        var symbol: String {
            switch self {
            case .quantum: return "◆"
            case .photon: return "◉"
            case .electron: return "◈"
            case .neutron: return "◇"
            case .proton: return "◊"
            }
        }
    }
}

// MARK: - Grid Position
struct GridPosition: Codable, Equatable, Hashable {
    var row: Int
    var col: Int
}

// MARK: - Game Level
struct GameLevel: Identifiable, Codable {
    let id: UUID
    var number: Int
    var gridSize: Int
    var requiredMatches: Int
    var timeLimit: TimeInterval?
    var elements: [GameElement]
    var isCompleted: Bool
    var stars: Int
    var theme: GameTheme
    
    init(id: UUID = UUID(), number: Int, gridSize: Int, requiredMatches: Int, timeLimit: TimeInterval? = nil, theme: GameTheme = .cosmic) {
        self.id = id
        self.number = number
        self.gridSize = gridSize
        self.requiredMatches = requiredMatches
        self.timeLimit = timeLimit
        self.isCompleted = false
        self.stars = 0
        self.theme = theme
        self.elements = []
    }
}

// MARK: - Game Theme
enum GameTheme: String, Codable, CaseIterable {
    case cosmic
    case neon
    case classic
    case deep
    
    var backgroundColor: Color {
        switch self {
        case .cosmic: return Color(hex: "#161439")
        case .neon: return Color(hex: "#0A0A1A")
        case .classic: return Color(hex: "#1A1A2E")
        case .deep: return Color(hex: "#0F0F2E")
        }
    }
    
    var accentColor: Color {
        switch self {
        case .cosmic: return Color(hex: "#E9C24C")
        case .neon: return Color(hex: "#FF6B9D")
        case .classic: return Color(hex: "#FFD700")
        case .deep: return Color(hex: "#4ECDC4")
        }
    }
    
    var name: String {
        switch self {
        case .cosmic: return "Cosmic"
        case .neon: return "Neon"
        case .classic: return "Classic"
        case .deep: return "Deep Space"
        }
    }
}

// MARK: - Game State
struct GameState: Codable {
    var currentLevel: Int
    var totalScore: Int
    var completedLevels: [Int]
    var achievements: [Achievement]
    var selectedTheme: GameTheme
    var lastPlayedDate: Date
    
    init() {
        self.currentLevel = 1
        self.totalScore = 0
        self.completedLevels = []
        self.achievements = []
        self.selectedTheme = .cosmic
        self.lastPlayedDate = Date()
    }
}

// MARK: - Achievement
struct Achievement: Identifiable, Codable, Equatable {
    let id: UUID
    var title: String
    var description: String
    var isUnlocked: Bool
    var icon: String
    var requiredValue: Int
    var currentValue: Int
    
    init(id: UUID = UUID(), title: String, description: String, icon: String, requiredValue: Int, currentValue: Int = 0) {
        self.id = id
        self.title = title
        self.description = description
        self.isUnlocked = false
        self.icon = icon
        self.requiredValue = requiredValue
        self.currentValue = currentValue
    }
    
    var progress: Double {
        return min(Double(currentValue) / Double(requiredValue), 1.0)
    }
}

// MARK: - Color Extension
extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 0, 0, 0)
        }

        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue:  Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}

