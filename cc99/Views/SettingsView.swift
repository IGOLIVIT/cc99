//
//  SettingsView.swift
//  QuantumQuest
//
//  Fully functional settings screen
//

import SwiftUI
import Combine

struct SettingsView: View {
    @ObservedObject var gameViewModel: GameViewModel
    @StateObject private var settingsManager = SettingsManager.shared
    @Environment(\.dismiss) var dismiss
    @State private var showResetAlert = false
    @State private var showAchievements = false
    @State private var showHowToPlay = false
    
    var body: some View {
        NavigationView {
            ZStack {
                gameViewModel.gameState.selectedTheme.backgroundColor
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 24) {
                        // Statistics Section
                        statsSection
                        
                        // Theme Selection
                        themeSection
                        
                        // Difficulty Settings
                        difficultySection
                        
                        // How to Play Button
                        howToPlayButton
                        
                        // Achievements Button
                        achievementsButton
                        
                        // Reset Button
                        resetButton
                    }
                    .padding()
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Close") {
                        dismiss()
                    }
                    .foregroundColor(Color(hex: "#E9C24C"))
                }
            }
        }
        .sheet(isPresented: $showAchievements) {
            AchievementsView(gameState: gameViewModel.gameState)
        }
        .sheet(isPresented: $showHowToPlay) {
            HowToPlayView()
        }
        .alert("Reset Game", isPresented: $showResetAlert) {
            Button("Cancel", role: .cancel) { }
            Button("Reset", role: .destructive) {
                gameViewModel.resetProgress()
                dismiss()
            }
        } message: {
            Text("Are you sure? All progress will be lost.")
        }
    }
    
    private var statsSection: some View {
        VStack(spacing: 16) {
            HStack {
                Text("Statistics")
                    .font(.system(size: 22, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                Spacer()
            }
            
            HStack(spacing: 12) {
                statBox(title: "Total Score", value: "\(gameViewModel.gameState.totalScore)", icon: "star.fill")
                statBox(title: "Levels", value: "\(gameViewModel.gameState.completedLevels.count)", icon: "flag.fill")
                statBox(title: "Current", value: "\(gameViewModel.gameState.currentLevel)", icon: "play.circle.fill")
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.white.opacity(0.1))
        )
    }
    
    private func statBox(title: String, value: String, icon: String) -> some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.system(size: 24))
                .foregroundColor(Color(hex: "#E9C24C"))
            
            Text(value)
                .font(.system(size: 20, weight: .bold, design: .rounded))
                .foregroundColor(.white)
            
            Text(title)
                .font(.system(size: 12, weight: .medium, design: .rounded))
                .foregroundColor(.white.opacity(0.7))
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.white.opacity(0.05))
        )
    }
    
    private var themeSection: some View {
        VStack(spacing: 16) {
            HStack {
                Text("Visual Theme")
                    .font(.system(size: 22, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                Spacer()
            }
            
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                ForEach(GameTheme.allCases, id: \.self) { theme in
                    themeCard(theme: theme)
                }
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.white.opacity(0.1))
        )
    }
    
    private func themeCard(theme: GameTheme) -> some View {
        let isSelected = gameViewModel.gameState.selectedTheme == theme
        
        return Button(action: {
            gameViewModel.gameState.selectedTheme = theme
            settingsManager.settings.selectedTheme = theme
            settingsManager.saveSettings()
            SyncService.shared.saveGameState(gameViewModel.gameState)
        }) {
            VStack(spacing: 12) {
                ZStack {
                    Circle()
                        .fill(theme.backgroundColor)
                        .frame(width: 50, height: 50)
                        .overlay(
                            Circle()
                                .stroke(theme.accentColor, lineWidth: 3)
                        )
                    
                    Image(systemName: isSelected ? "checkmark" : "paintpalette.fill")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(theme.accentColor)
                }
                
                Text(theme.name)
                    .font(.system(size: 14, weight: .semibold, design: .rounded))
                    .foregroundColor(.white)
            }
            .frame(maxWidth: .infinity)
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(isSelected ? Color.white.opacity(0.2) : Color.white.opacity(0.05))
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(isSelected ? Color(hex: "#E9C24C") : Color.clear, lineWidth: 2)
                    )
            )
        }
    }
    
    private var howToPlayButton: some View {
        Button(action: {
            showHowToPlay = true
        }) {
            HStack {
                Image(systemName: "questionmark.circle.fill")
                    .font(.system(size: 20))
                
                Text("How to Play")
                    .font(.system(size: 18, weight: .semibold, design: .rounded))
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.system(size: 14, weight: .semibold))
            }
            .foregroundColor(.white)
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color(hex: "#4CE9C2").opacity(0.3))
            )
        }
    }
    
    private var difficultySection: some View {
        VStack(spacing: 16) {
            HStack {
                Text("Difficulty Level")
                    .font(.system(size: 22, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                Spacer()
            }
            
            VStack(spacing: 12) {
                ForEach(AppSettings.Difficulty.allCases, id: \.self) { difficulty in
                    difficultyRow(difficulty: difficulty)
                }
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.white.opacity(0.1))
        )
    }
    
    private func difficultyRow(difficulty: AppSettings.Difficulty) -> some View {
        let isSelected = settingsManager.settings.difficulty == difficulty
        
        return Button(action: {
            settingsManager.settings.difficulty = difficulty
            settingsManager.saveSettings()
        }) {
            HStack {
                Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 24))
                    .foregroundColor(isSelected ? Color(hex: "#E9C24C") : .white.opacity(0.3))
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(difficulty.rawValue)
                        .font(.system(size: 18, weight: .semibold, design: .rounded))
                        .foregroundColor(.white)
                    
                    Text(difficulty.description)
                        .font(.system(size: 14, weight: .regular, design: .rounded))
                        .foregroundColor(.white.opacity(0.7))
                }
                
                Spacer()
                
                Text("×\(String(format: "%.1f", difficulty.multiplier))")
                    .font(.system(size: 16, weight: .bold, design: .rounded))
                    .foregroundColor(Color(hex: "#E9C24C"))
            }
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(isSelected ? Color.white.opacity(0.15) : Color.white.opacity(0.05))
            )
        }
    }
    
    private var achievementsButton: some View {
        Button(action: {
            showAchievements = true
        }) {
            HStack {
                Image(systemName: "trophy.fill")
                    .font(.system(size: 20))
                
                Text("View Achievements")
                    .font(.system(size: 18, weight: .semibold, design: .rounded))
                
                Spacer()
                
                Text("\(gameViewModel.gameState.achievements.filter { $0.isUnlocked }.count)/\(gameViewModel.gameState.achievements.count)")
                    .font(.system(size: 16, weight: .bold, design: .rounded))
                
                Image(systemName: "chevron.right")
                    .font(.system(size: 14, weight: .semibold))
            }
            .foregroundColor(.white)
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color(hex: "#E9C24C").opacity(0.3))
            )
        }
    }
    
    private var resetButton: some View {
        Button(action: {
            showResetAlert = true
        }) {
            HStack {
                Image(systemName: "arrow.counterclockwise.circle.fill")
                    .font(.system(size: 20))
                
                Text("Reset All Progress")
                    .font(.system(size: 18, weight: .semibold, design: .rounded))
            }
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color.red.opacity(0.3))
            )
        }
        .padding(.top, 20)
    }
}

// MARK: - Settings Manager
class SettingsManager: ObservableObject {
    static let shared = SettingsManager()
    
    @Published var settings: AppSettings
    private let syncService = SyncService.shared
    
    private init() {
        self.settings = syncService.loadSettings()
    }
    
    func saveSettings() {
        syncService.saveSettings(settings        )
    }
}

// MARK: - How to Play View
struct HowToPlayView: View {
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationView {
            ZStack {
                Color(hex: "#161439")
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 32) {
                        // Introduction
                        instructionSection(
                            icon: "atom",
                            title: "Game Objective",
                            description: "Match 3 or more identical quantum elements by swapping adjacent pieces. Complete the target number of matches before time runs out!",
                            color: Color(hex: "#E9C24C")
                        )
                        
                        // How to Play
                        instructionSection(
                            icon: "hand.tap.fill",
                            title: "Controls",
                            description: "Tap an element to select it, then tap an adjacent element to swap them. If they create a match of 3 or more, you earn points!",
                            color: Color(hex: "#4CE9C2")
                        )
                        
                        // Elements
                        VStack(spacing: 16) {
                            HStack {
                                Image(systemName: "sparkles")
                                    .font(.system(size: 28))
                                    .foregroundColor(Color(hex: "#C24CE9"))
                                
                                Text("Quantum Elements")
                                    .font(.system(size: 24, weight: .bold, design: .rounded))
                                    .foregroundColor(.white)
                                
                                Spacer()
                            }
                            
                            VStack(spacing: 12) {
                                elementRow(symbol: "◆", name: "Quantum", color: Color(hex: "#E9C24C"))
                                elementRow(symbol: "◉", name: "Photon", color: Color(hex: "#4CE9C2"))
                                elementRow(symbol: "◈", name: "Electron", color: Color(hex: "#C24CE9"))
                                elementRow(symbol: "◇", name: "Neutron", color: Color(hex: "#E94C4C"))
                                elementRow(symbol: "◊", name: "Proton", color: Color(hex: "#4CE94C"))
                            }
                        }
                        .padding()
                        .background(
                            RoundedRectangle(cornerRadius: 16)
                                .fill(Color.white.opacity(0.1))
                        )
                        
                        // Scoring
                        instructionSection(
                            icon: "star.fill",
                            title: "Scoring System",
                            description: "Each matched element gives you 10 points. Match more elements in fewer moves to earn up to 3 stars per level!",
                            color: Color(hex: "#E9C24C")
                        )
                        
                        // Levels
                        instructionSection(
                            icon: "chart.line.uptrend.xyaxis",
                            title: "Level Progression",
                            description: "As you advance, grid size increases (up to 8×8), required matches increase, and time limits get tighter. Select difficulty in settings to adjust the challenge!",
                            color: Color(hex: "#E94C4C")
                        )
                        
                        // Tips
                        instructionSection(
                            icon: "lightbulb.fill",
                            title: "Pro Tips",
                            description: "• Plan your moves carefully\n• Look for chain reactions\n• Watch the timer on higher levels\n• Complete objectives efficiently for more stars",
                            color: Color(hex: "#4ECDC4")
                        )
                    }
                    .padding()
                }
            }
            .navigationTitle("How to Play")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                    .foregroundColor(Color(hex: "#E9C24C"))
                }
            }
        }
    }
    
    private func instructionSection(icon: String, title: String, description: String, color: Color) -> some View {
        HStack(alignment: .top, spacing: 16) {
            ZStack {
                Circle()
                    .fill(color.opacity(0.2))
                    .frame(width: 60, height: 60)
                
                Image(systemName: icon)
                    .font(.system(size: 28))
                    .foregroundColor(color)
            }
            
            VStack(alignment: .leading, spacing: 8) {
                Text(title)
                    .font(.system(size: 20, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                
                Text(description)
                    .font(.system(size: 16, weight: .regular, design: .rounded))
                    .foregroundColor(.white.opacity(0.85))
                    .lineSpacing(6)
            }
            
            Spacer()
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.white.opacity(0.1))
        )
    }
    
    private func elementRow(symbol: String, name: String, color: Color) -> some View {
        HStack {
            Text(symbol)
                .font(.system(size: 32, weight: .bold))
                .foregroundColor(color)
                .frame(width: 50)
            
            Text(name)
                .font(.system(size: 18, weight: .semibold, design: .rounded))
                .foregroundColor(.white)
            
            Spacer()
            
            Circle()
                .fill(color.opacity(0.3))
                .frame(width: 40, height: 40)
                .overlay(
                    Circle()
                        .stroke(color, lineWidth: 2)
                )
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.white.opacity(0.05))
        )
    }
}

// MARK: - Achievements View
struct AchievementsView: View {
    let gameState: GameState
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationView {
            ZStack {
                Color(hex: "#161439")
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 16) {
                        ForEach(gameState.achievements) { achievement in
                            achievementCard(achievement: achievement)
                        }
                    }
                    .padding()
                }
            }
            .navigationTitle("Achievements")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                    .foregroundColor(Color(hex: "#E9C24C"))
                }
            }
        }
    }
    
    private func achievementCard(achievement: Achievement) -> some View {
        HStack(spacing: 16) {
            ZStack {
                Circle()
                    .fill(achievement.isUnlocked ? Color(hex: "#E9C24C").opacity(0.3) : Color.white.opacity(0.1))
                    .frame(width: 60, height: 60)
                
                Image(systemName: achievement.icon)
                    .font(.system(size: 28))
                    .foregroundColor(achievement.isUnlocked ? Color(hex: "#E9C24C") : .white.opacity(0.3))
            }
            
            VStack(alignment: .leading, spacing: 6) {
                Text(achievement.title)
                    .font(.system(size: 18, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                
                Text(achievement.description)
                    .font(.system(size: 14, weight: .regular, design: .rounded))
                    .foregroundColor(.white.opacity(0.7))
                
                if !achievement.isUnlocked {
                    ProgressView(value: achievement.progress)
                        .tint(Color(hex: "#E9C24C"))
                        .background(Color.white.opacity(0.2))
                    
                    Text("\(achievement.currentValue) / \(achievement.requiredValue)")
                        .font(.system(size: 12, weight: .medium, design: .rounded))
                        .foregroundColor(.white.opacity(0.6))
                }
            }
            
            Spacer()
            
            if achievement.isUnlocked {
                Image(systemName: "checkmark.seal.fill")
                    .font(.system(size: 24))
                    .foregroundColor(Color(hex: "#E9C24C"))
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.white.opacity(0.1))
        )
    }
}

