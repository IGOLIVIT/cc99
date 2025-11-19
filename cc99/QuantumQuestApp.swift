//
//  QuantumQuestApp.swift
//  QuantumQuest
//
//  Main entry point for Quantum Quest game
//

import SwiftUI

@main
struct QuantumQuestApp: App {
    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding = false
    
    var body: some Scene {
        WindowGroup {
            if hasCompletedOnboarding {
                ContentView()
            } else {
                OnboardingView()
            }
        }
    }
}

