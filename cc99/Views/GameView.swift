//
//  GameView.swift
//  QuantumQuest
//
//  Core game mechanics and interface
//

import SwiftUI

struct GameView: View {
    @ObservedObject var viewModel: GameViewModel
    @State private var showPauseMenu = false
    @State private var showGameInstructions = false
    
    var body: some View {
        ZStack {
            VStack(spacing: 20) {
                // Game Stats
                gameStatsView
                    .padding(.horizontal)
                
                // Game Grid
                gameGridView
                    .padding()
                
                // Game Controls
                gameControlsView
                    .padding(.horizontal)
                    .padding(.bottom, 20)
            }
            
            // Pause Overlay
            if showPauseMenu {
                pauseOverlay
            }
        }
        .onAppear {
            // Show instructions on first game start
            if !UserDefaults.standard.bool(forKey: "hasSeenGameInstructions") {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                    showGameInstructions = true
                    UserDefaults.standard.set(true, forKey: "hasSeenGameInstructions")
                }
            }
        }
        .alert("How to Play", isPresented: $showGameInstructions) {
            Button("Got it!") { }
        } message: {
            Text("1️⃣ Tap an element to select it\n2️⃣ Tap an adjacent element to swap\n3️⃣ Match 3 or more identical elements\n4️⃣ Reach the target matches to win!\n\n💡 Each match = 10 points")
        }
    }
    
    private var pauseOverlay: some View {
        ZStack {
            Color.black.opacity(0.7)
                .ignoresSafeArea()
            
            VStack(spacing: 24) {
                Image(systemName: "pause.circle.fill")
                    .font(.system(size: 80))
                    .foregroundColor(Color(hex: "#E9C24C"))
                
                Text("Paused")
                    .font(.system(size: 36, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                
                VStack(spacing: 16) {
                    Button(action: {
                        showPauseMenu = false
                        viewModel.resumeGame()
                    }) {
                        HStack {
                            Image(systemName: "play.fill")
                                .font(.system(size: 20))
                            Text("Resume")
                                .font(.system(size: 20, weight: .bold, design: .rounded))
                        }
                        .foregroundColor(Color(hex: "#161439"))
                        .frame(maxWidth: .infinity)
                        .frame(height: 60)
                        .background(
                            RoundedRectangle(cornerRadius: 16)
                                .fill(Color(hex: "#E9C24C"))
                        )
                    }
                    
                    Button(action: {
                        showPauseMenu = false
                        showGameInstructions = true
                    }) {
                        HStack {
                            Image(systemName: "questionmark.circle")
                                .font(.system(size: 18))
                            Text("How to Play")
                                .font(.system(size: 18, weight: .semibold, design: .rounded))
                        }
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 54)
                        .background(
                            RoundedRectangle(cornerRadius: 14)
                                .fill(Color.white.opacity(0.2))
                        )
                    }
                    
                    Button(action: {
                        showPauseMenu = false
                        viewModel.restartLevel()
                    }) {
                        HStack {
                            Image(systemName: "arrow.clockwise")
                                .font(.system(size: 18))
                            Text("Restart Level")
                                .font(.system(size: 18, weight: .semibold, design: .rounded))
                        }
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 54)
                        .background(
                            RoundedRectangle(cornerRadius: 14)
                                .fill(Color.white.opacity(0.2))
                        )
                    }
                    
                    Button(action: {
                        showPauseMenu = false
                        viewModel.pauseGame() // This exits to menu
                    }) {
                        HStack {
                            Image(systemName: "xmark.circle")
                                .font(.system(size: 18))
                            Text("Exit to Menu")
                                .font(.system(size: 18, weight: .semibold, design: .rounded))
                        }
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 54)
                        .background(
                            RoundedRectangle(cornerRadius: 14)
                                .fill(Color.red.opacity(0.3))
                        )
                    }
                }
                .padding(.horizontal, 40)
            }
        }
    }
    
    private var gameStatsView: some View {
        HStack(spacing: 20) {
            statCard(title: "Score", value: "\(viewModel.score)", color: Color(hex: "#E9C24C"))
            statCard(title: "Moves", value: "\(viewModel.moves)", color: Color(hex: "#4CE9C2"))
            
            if let timeLimit = viewModel.currentLevel.timeLimit {
                let minutes = Int(viewModel.timeRemaining) / 60
                let seconds = Int(viewModel.timeRemaining) % 60
                statCard(
                    title: "Time",
                    value: String(format: "%d:%02d", minutes, seconds),
                    color: viewModel.timeRemaining < 30 ? Color(hex: "#E94C4C") : Color(hex: "#C24CE9")
                )
            } else {
                statCard(title: "Target", value: "\(viewModel.currentLevel.requiredMatches)", color: Color(hex: "#C24CE9"))
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.white.opacity(0.1))
        )
    }
    
    private func statCard(title: String, value: String, color: Color) -> some View {
        VStack(spacing: 6) {
            Text(title)
                .font(.system(size: 12, weight: .medium, design: .rounded))
                .foregroundColor(.white.opacity(0.7))
            
            Text(value)
                .font(.system(size: 20, weight: .bold, design: .rounded))
                .foregroundColor(color)
        }
        .frame(maxWidth: .infinity)
    }
    
    private var gameGridView: some View {
        let gridSize = viewModel.currentLevel.gridSize
        let spacing: CGFloat = 8
        
        return GeometryReader { geometry in
            let availableWidth = geometry.size.width
            let cellSize = (availableWidth - spacing * CGFloat(gridSize - 1)) / CGFloat(gridSize)
            
            VStack(spacing: spacing) {
                ForEach(0..<gridSize, id: \.self) { row in
                    HStack(spacing: spacing) {
                        ForEach(0..<gridSize, id: \.self) { col in
                            if let element = viewModel.currentLevel.elements.first(where: {
                                $0.position.row == row && $0.position.col == col
                            }) {
                                elementView(element: element, size: cellSize)
                            }
                        }
                    }
                }
            }
            .frame(width: availableWidth, height: availableWidth)
        }
        .aspectRatio(1, contentMode: .fit)
    }
    
    private func elementView(element: GameElement, size: CGFloat) -> some View {
        let isSelected = viewModel.selectedElement?.id == element.id
        let isMatched = viewModel.matchedElements.contains(element.id)
        
        return Button(action: {
            viewModel.selectElement(element)
        }) {
            ZStack {
                RoundedRectangle(cornerRadius: 12)
                    .fill(element.type.color.opacity(isMatched ? 0.3 : 0.9))
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(isSelected ? Color.white : Color.clear, lineWidth: 3)
                    )
                
                VStack(spacing: 4) {
                    Text(element.type.symbol)
                        .font(.system(size: size * 0.4, weight: .bold))
                        .foregroundColor(.white)
                    
                    Text("\(element.energy)")
                        .font(.system(size: size * 0.15, weight: .semibold, design: .rounded))
                        .foregroundColor(.white.opacity(0.8))
                }
            }
        }
        .frame(width: size, height: size)
        .scaleEffect(isSelected ? 1.1 : 1.0)
        .animation(.spring(response: 0.3, dampingFraction: 0.6), value: isSelected)
        .opacity(isMatched ? 0.5 : 1.0)
    }
    
    private var gameControlsView: some View {
        HStack(spacing: 16) {
            Button(action: {
                showPauseMenu = true
            }) {
                HStack {
                    Image(systemName: "pause.fill")
                        .font(.system(size: 16, weight: .bold))
                    Text("Pause")
                        .font(.system(size: 16, weight: .semibold, design: .rounded))
                }
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .frame(height: 50)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color.white.opacity(0.2))
                )
            }
            
            Button(action: {
                showGameInstructions = true
            }) {
                HStack {
                    Image(systemName: "questionmark.circle")
                        .font(.system(size: 16, weight: .bold))
                    Text("Help")
                        .font(.system(size: 16, weight: .semibold, design: .rounded))
                }
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .frame(height: 50)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color(hex: "#4CE9C2").opacity(0.3))
                )
            }
            
            Button(action: {
                viewModel.restartLevel()
            }) {
                HStack {
                    Image(systemName: "arrow.clockwise")
                        .font(.system(size: 16, weight: .bold))
                    Text("Restart")
                        .font(.system(size: 16, weight: .semibold, design: .rounded))
                }
                .foregroundColor(Color(hex: "#161439"))
                .frame(maxWidth: .infinity)
                .frame(height: 50)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color(hex: "#E9C24C"))
                )
            }
        }
    }
}

struct GameView_Previews: PreviewProvider {
    static var previews: some View {
        GameView(viewModel: GameViewModel())
            .background(Color(hex: "#161439"))
    }
}

