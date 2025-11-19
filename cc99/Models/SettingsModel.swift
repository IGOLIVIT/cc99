//
//  SettingsModel.swift
//  QuantumQuest
//
//  Settings data model
//

import Foundation

struct AppSettings: Codable {
    var selectedTheme: GameTheme
    var difficulty: Difficulty
    
    init() {
        self.selectedTheme = .cosmic
        self.difficulty = .normal
    }
    
    enum Difficulty: String, Codable, CaseIterable {
        case easy = "Easy"
        case normal = "Normal"
        case hard = "Hard"
        case expert = "Expert"
        
        var multiplier: Double {
            switch self {
            case .easy: return 0.8
            case .normal: return 1.0
            case .hard: return 1.3
            case .expert: return 1.6
            }
        }
        
        var description: String {
            switch self {
            case .easy: return "Relaxed pace, more time"
            case .normal: return "Balanced challenge"
            case .hard: return "Intense gameplay"
            case .expert: return "For masters only"
            }
        }
    }
}

