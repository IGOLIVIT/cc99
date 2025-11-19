//
//  GameViewModel.swift
//  QuantumQuest
//
//  Game logic and state management
//

import Foundation
import SwiftUI
import Combine

class GameViewModel: ObservableObject {
    @Published var currentLevel: GameLevel
    @Published var gameState: GameState
    @Published var score: Int = 0
    @Published var moves: Int = 0
    @Published var timeRemaining: TimeInterval = 0
    @Published var isGameActive: Bool = false
    @Published var selectedElement: GameElement?
    @Published var matchedElements: Set<UUID> = []
    @Published var showLevelComplete: Bool = false
    @Published var levelStars: Int = 0
    
    private var timer: Timer?
    private let syncService = SyncService.shared
    
    init() {
        let loadedState = SyncService.shared.loadGameState()
        self.gameState = loadedState
        self.currentLevel = Self.generateLevel(number: loadedState.currentLevel, theme: loadedState.selectedTheme)
        self.timeRemaining = currentLevel.timeLimit ?? 0
    }
    
    // MARK: - Level Generation
    
    static func generateLevel(number: Int, theme: GameTheme) -> GameLevel {
        let gridSize = min(4 + (number / 5), 8)
        let requiredMatches = 5 + (number * 2)
        let timeLimit: TimeInterval? = number > 3 ? Double(120 - (number * 2)) : nil
        
        var level = GameLevel(
            number: number,
            gridSize: gridSize,
            requiredMatches: requiredMatches,
            timeLimit: timeLimit,
            theme: theme
        )
        
        level.elements = generateElements(for: level)
        return level
    }
    
    static func generateElements(for level: GameLevel) -> [GameElement] {
        var elements: [GameElement] = []
        let types = GameElement.ElementType.allCases
        
        for row in 0..<level.gridSize {
            for col in 0..<level.gridSize {
                let randomType = types.randomElement()!
                let position = GridPosition(row: row, col: col)
                let energy = Int.random(in: 1...5)
                
                let element = GameElement(
                    type: randomType,
                    position: position,
                    isLocked: false,
                    energy: energy
                )
                elements.append(element)
            }
        }
        
        return elements
    }
    
    // MARK: - Game Control
    
    func startGame() {
        isGameActive = true
        score = 0
        moves = 0
        matchedElements.removeAll()
        selectedElement = nil
        showLevelComplete = false
        
        if let timeLimit = currentLevel.timeLimit {
            timeRemaining = timeLimit
            startTimer()
        }
    }
    
    func pauseGame() {
        isGameActive = false
        timer?.invalidate()
        timer = nil
    }
    
    func resumeGame() {
        isGameActive = true
        if currentLevel.timeLimit != nil && timeRemaining > 0 {
            startTimer()
        }
    }
    
    private func startTimer() {
        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            guard let self = self else { return }
            
            if self.timeRemaining > 0 {
                self.timeRemaining -= 1
            } else {
                self.endGame(success: false)
            }
        }
    }
    
    // MARK: - Game Logic
    
    func selectElement(_ element: GameElement) {
        guard isGameActive else { return }
        
        if let selected = selectedElement {
            if selected.id == element.id {
                selectedElement = nil
            } else if areAdjacent(selected, element) {
                swapElements(selected, element)
                moves += 1
                selectedElement = nil
            } else {
                selectedElement = element
            }
        } else {
            selectedElement = element
        }
    }
    
    private func areAdjacent(_ element1: GameElement, _ element2: GameElement) -> Bool {
        let rowDiff = abs(element1.position.row - element2.position.row)
        let colDiff = abs(element1.position.col - element2.position.col)
        return (rowDiff == 1 && colDiff == 0) || (rowDiff == 0 && colDiff == 1)
    }
    
    private func swapElements(_ element1: GameElement, _ element2: GameElement) {
        guard let index1 = currentLevel.elements.firstIndex(where: { $0.id == element1.id }),
              let index2 = currentLevel.elements.firstIndex(where: { $0.id == element2.id }) else {
            return
        }
        
        let tempPosition = currentLevel.elements[index1].position
        currentLevel.elements[index1].position = currentLevel.elements[index2].position
        currentLevel.elements[index2].position = tempPosition
        
        checkForMatches()
    }
    
    private func checkForMatches() {
        var newMatches: Set<UUID> = []
        
        for row in 0..<currentLevel.gridSize {
            for col in 0..<currentLevel.gridSize {
                if let element = getElement(at: GridPosition(row: row, col: col)) {
                    let horizontalMatches = checkHorizontalMatch(from: element)
                    let verticalMatches = checkVerticalMatch(from: element)
                    
                    if horizontalMatches.count >= 3 {
                        newMatches.formUnion(horizontalMatches.map { $0.id })
                    }
                    if verticalMatches.count >= 3 {
                        newMatches.formUnion(verticalMatches.map { $0.id })
                    }
                }
            }
        }
        
        if !newMatches.isEmpty {
            matchedElements.formUnion(newMatches)
            score += newMatches.count * 10
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                self.removeMatches(newMatches)
                self.checkLevelComplete()
            }
        }
    }
    
    private func checkHorizontalMatch(from element: GameElement) -> [GameElement] {
        var matches: [GameElement] = [element]
        
        // Check to the RIGHT
        var col = element.position.col + 1
        while col < currentLevel.gridSize {
            if let next = getElement(at: GridPosition(row: element.position.row, col: col)),
               next.type == element.type {
                matches.append(next)
                col += 1
            } else {
                break
            }
        }
        
        // Check to the LEFT
        col = element.position.col - 1
        while col >= 0 {
            if let next = getElement(at: GridPosition(row: element.position.row, col: col)),
               next.type == element.type {
                matches.append(next)
                col -= 1
            } else {
                break
            }
        }
        
        return matches.count >= 3 ? matches : []
    }
    
    private func checkVerticalMatch(from element: GameElement) -> [GameElement] {
        var matches: [GameElement] = [element]
        
        // Check DOWNWARD
        var row = element.position.row + 1
        while row < currentLevel.gridSize {
            if let next = getElement(at: GridPosition(row: row, col: element.position.col)),
               next.type == element.type {
                matches.append(next)
                row += 1
            } else {
                break
            }
        }
        
        // Check UPWARD
        row = element.position.row - 1
        while row >= 0 {
            if let next = getElement(at: GridPosition(row: row, col: element.position.col)),
               next.type == element.type {
                matches.append(next)
                row -= 1
            } else {
                break
            }
        }
        
        return matches.count >= 3 ? matches : []
    }
    
    private func getElement(at position: GridPosition) -> GameElement? {
        return currentLevel.elements.first { $0.position == position }
    }
    
    private func removeMatches(_ matches: Set<UUID>) {
        for matchId in matches {
            if let index = currentLevel.elements.firstIndex(where: { $0.id == matchId }) {
                let position = currentLevel.elements[index].position
                let newElement = GameElement(
                    type: GameElement.ElementType.allCases.randomElement()!,
                    position: position,
                    energy: Int.random(in: 1...5)
                )
                currentLevel.elements[index] = newElement
            }
        }
        
        matchedElements.removeAll()
    }
    
    private func checkLevelComplete() {
        let matchCount = score / 10
        
        if matchCount >= currentLevel.requiredMatches {
            endGame(success: true)
        }
    }
    
    private func endGame(success: Bool) {
        timer?.invalidate()
        timer = nil
        isGameActive = false
        
        if success {
            calculateStars()
            currentLevel.isCompleted = true
            currentLevel.stars = levelStars
            
            if !gameState.completedLevels.contains(currentLevel.number) {
                gameState.completedLevels.append(currentLevel.number)
            }
            
            gameState.totalScore += score
            gameState.currentLevel = currentLevel.number + 1
            gameState.lastPlayedDate = Date()
            
            updateAchievements()
            syncService.saveGameState(gameState)
            
            showLevelComplete = true
        } else {
            showLevelComplete = false
        }
    }
    
    private func calculateStars() -> Void {
        let matchCount = score / 10
        let efficiency = Double(matchCount) / Double(moves)
        
        if efficiency > 1.5 {
            levelStars = 3
        } else if efficiency > 1.0 {
            levelStars = 2
        } else if matchCount >= currentLevel.requiredMatches {
            levelStars = 1
        } else {
            levelStars = 0
        }
    }
    
    private func updateAchievements() {
        // Update achievements based on progress
        if gameState.achievements.isEmpty {
            gameState.achievements = createDefaultAchievements()
        }
        
        for i in 0..<gameState.achievements.count {
            switch gameState.achievements[i].title {
            case "First Victory":
                gameState.achievements[i].currentValue = gameState.completedLevels.count > 0 ? 1 : 0
            case "Level Master":
                gameState.achievements[i].currentValue = gameState.completedLevels.count
            case "Score Hunter":
                gameState.achievements[i].currentValue = gameState.totalScore
            default:
                break
            }
            
            if gameState.achievements[i].currentValue >= gameState.achievements[i].requiredValue {
                gameState.achievements[i].isUnlocked = true
            }
        }
    }
    
    private func createDefaultAchievements() -> [Achievement] {
        return [
            Achievement(title: "First Victory", description: "Complete your first level", icon: "star.fill", requiredValue: 1),
            Achievement(title: "Level Master", description: "Complete 10 levels", icon: "crown.fill", requiredValue: 10),
            Achievement(title: "Score Hunter", description: "Reach 1000 total score", icon: "target", requiredValue: 1000),
            Achievement(title: "Perfectionist", description: "Get 3 stars on 5 levels", icon: "sparkles", requiredValue: 5)
        ]
    }
    
    // MARK: - Level Navigation
    
    func loadNextLevel() {
        currentLevel = Self.generateLevel(number: gameState.currentLevel, theme: gameState.selectedTheme)
        showLevelComplete = false
    }
    
    func restartLevel() {
        currentLevel = Self.generateLevel(number: currentLevel.number, theme: gameState.selectedTheme)
        startGame()
    }
    
    func resetProgress() {
        syncService.resetGameState()
        gameState = GameState()
        currentLevel = Self.generateLevel(number: 1, theme: gameState.selectedTheme)
    }
}

