//
//  SyncService.swift
//  QuantumQuest
//
//  Offline game state storage service
//

import Foundation
import Combine

class SyncService: ObservableObject {
    static let shared = SyncService()
    
    private let gameStateKey = "quantumquest.gamestate"
    private let settingsKey = "quantumquest.settings"
    
    private init() {}
    
    // MARK: - Game State Management
    
    func saveGameState(_ state: GameState) {
        do {
            let encoder = JSONEncoder()
            encoder.dateEncodingStrategy = .iso8601
            let data = try encoder.encode(state)
            UserDefaults.standard.set(data, forKey: gameStateKey)
            UserDefaults.standard.synchronize()
        } catch {
            print("Failed to save game state: \(error.localizedDescription)")
        }
    }
    
    func loadGameState() -> GameState {
        guard let data = UserDefaults.standard.data(forKey: gameStateKey) else {
            return GameState()
        }
        
        do {
            let decoder = JSONDecoder()
            decoder.dateDecodingStrategy = .iso8601
            let state = try decoder.decode(GameState.self, from: data)
            return state
        } catch {
            print("Failed to load game state: \(error.localizedDescription)")
            return GameState()
        }
    }
    
    func resetGameState() {
        UserDefaults.standard.removeObject(forKey: gameStateKey)
        UserDefaults.standard.synchronize()
    }
    
    // MARK: - Settings Management
    
    func saveSettings(_ settings: AppSettings) {
        do {
            let encoder = JSONEncoder()
            let data = try encoder.encode(settings)
            UserDefaults.standard.set(data, forKey: settingsKey)
            UserDefaults.standard.synchronize()
        } catch {
            print("Failed to save settings: \(error.localizedDescription)")
        }
    }
    
    func loadSettings() -> AppSettings {
        guard let data = UserDefaults.standard.data(forKey: settingsKey) else {
            return AppSettings()
        }
        
        do {
            let decoder = JSONDecoder()
            let settings = try decoder.decode(AppSettings.self, from: data)
            return settings
        } catch {
            print("Failed to load settings: \(error.localizedDescription)")
            return AppSettings()
        }
    }
    
    func resetSettings() {
        UserDefaults.standard.removeObject(forKey: settingsKey)
        UserDefaults.standard.synchronize()
    }
    
    // MARK: - Complete Reset
    
    func resetAllData() {
        resetGameState()
        resetSettings()
    }
}

