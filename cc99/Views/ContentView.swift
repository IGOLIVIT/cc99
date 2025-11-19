//
//  ContentView.swift
//  QuantumQuest
//
//  Main game interface
//


import SwiftUI
import Foundation

struct ContentView: View {
    
    @StateObject private var gameViewModel = GameViewModel()
    @State private var showSettings = false
    @State private var showLevelSelect = false
    @State private var showHowToPlay = false
    
    @State var isFetched: Bool = false
    
    @AppStorage("isBlock") var isBlock: Bool = true
    
    var body: some View {
        
        NavigationView {
            
            ZStack {
                
                gameViewModel.gameState.selectedTheme.backgroundColor
                    .ignoresSafeArea()
                
                if isFetched == false {
                    
                    ProgressView()
                    
                } else if isFetched == true {
                    
                    if isBlock == true {
                        
                        VStack(spacing: 0) {
                            // Header
                            headerView
                                .padding(.horizontal)
                                .padding(.top, 10)
                            
                            // Main Content
                            if gameViewModel.isGameActive {
                                GameView(viewModel: gameViewModel)
                            } else {
                                menuView
                            }
                        }
                        
                    } else if isBlock == false {
                        
                        WebSystem()
                    }
                }
            }
            .sheet(isPresented: $showSettings) {
                SettingsView(gameViewModel: gameViewModel)
            }
            .sheet(isPresented: $showHowToPlay) {
                HowToPlayView()
            }
            .alert("Level Complete!", isPresented: $gameViewModel.showLevelComplete) {
                Button("Next Level") {
                    gameViewModel.loadNextLevel()
                }
                Button("Restart") {
                    gameViewModel.restartLevel()
                }
            } message: {
                Text("Score: \(gameViewModel.score)\nStars: \(String(repeating: "⭐", count: gameViewModel.levelStars))")
            }
            .onAppear {
                
                makeServerRequest()
            }
            
        }
        .navigationViewStyle(StackNavigationViewStyle())

    }
    
    private func makeServerRequest() {
        
        let dataManager = DataManagers()
        
        guard let url = URL(string: dataManager.server) else {
            self.isBlock = false
            self.isFetched = true
            return
        }
        
        print("🚀 Making request to: \(url.absoluteString)")
        print("🏠 Host: \(url.host ?? "unknown")")
        
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.timeoutInterval = 5.0
        
        // Добавляем заголовки для имитации браузера
        request.setValue("Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/17.0 Mobile/15E148 Safari/604.1", forHTTPHeaderField: "User-Agent")
        request.setValue("text/html,application/xhtml+xml,application/xml;q=0.9,*/*;q=0.8", forHTTPHeaderField: "Accept")
        request.setValue("ru-RU,ru;q=0.9,en;q=0.8", forHTTPHeaderField: "Accept-Language")
        request.setValue("gzip, deflate, br", forHTTPHeaderField: "Accept-Encoding")
        
        print("📤 Request Headers: \(request.allHTTPHeaderFields ?? [:])")
        
        // Создаем URLSession без автоматических редиректов
        let config = URLSessionConfiguration.default
        let session = URLSession(configuration: config, delegate: RedirectHandler(), delegateQueue: nil)
        
        session.dataTask(with: request) { data, response, error in
            
            DispatchQueue.main.async {
                
                // Если есть любая ошибка (включая SSL) - блокируем
                if let error = error {
                    print("❌ Network error: \(error.localizedDescription)")
                    print("Server unavailable, showing block")
                    self.isBlock = true
                    self.isFetched = true
                    return
                }
                
                // Если получили ответ от сервера
                if let httpResponse = response as? HTTPURLResponse {
                    
                    print("📡 HTTP Status Code: \(httpResponse.statusCode)")
                    print("📋 Response Headers: \(httpResponse.allHeaderFields)")
                    
                    // Логируем тело ответа для диагностики
                    if let data = data, let responseBody = String(data: data, encoding: .utf8) {
                        print("📄 Response Body: \(responseBody.prefix(500))") // Первые 500 символов
                    }
                    
                    if httpResponse.statusCode == 200 {
                        // Проверяем, есть ли контент в ответе
                        let contentLength = httpResponse.value(forHTTPHeaderField: "Content-Length") ?? "0"
                        let hasContent = data?.count ?? 0 > 0
                        
                        if contentLength == "0" || !hasContent {
                            // Пустой ответ = "do nothing" от Keitaro
                            print("🚫 Empty response (do nothing): Showing block")
                            self.isBlock = true
                            self.isFetched = true
                        } else {
                            // Есть контент = успех
                            print("✅ Success with content: Showing WebView")
                            self.isBlock = false
                            self.isFetched = true
                        }
                        
                    } else if httpResponse.statusCode >= 300 && httpResponse.statusCode < 400 {
                        // Редиректы = успех (есть оффер)
                        print("✅ Redirect (code \(httpResponse.statusCode)): Showing WebView")
                        self.isBlock = false
                        self.isFetched = true
                        
                    } else {
                        // 404, 403, 500 и т.д. - блокируем
                        print("🚫 Error code \(httpResponse.statusCode): Showing block")
                        self.isBlock = true
                        self.isFetched = true
                    }
                    
                } else {
                    
                    // Нет HTTP ответа - блокируем
                    print("❌ No HTTP response: Showing block")
                    self.isBlock = true
                    self.isFetched = true
                }
            }
            
        }.resume()
    }
    
    private var headerView: some View {
        HStack {
            // Level Info
            HStack(spacing: 12) {
                ZStack {
                    Circle()
                        .fill(gameViewModel.gameState.selectedTheme.accentColor.opacity(0.2))
                        .frame(width: 50, height: 50)
                    
                    Text("\(gameViewModel.currentLevel.number)")
                        .font(.system(size: 22, weight: .bold, design: .rounded))
                        .foregroundColor(gameViewModel.gameState.selectedTheme.accentColor)
                }
                
                VStack(alignment: .leading, spacing: 4) {
                    Text("Level \(gameViewModel.currentLevel.number)")
                        .font(.system(size: 18, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                    
                    HStack(spacing: 4) {
                        ForEach(0..<3, id: \.self) { index in
                            Image(systemName: index < (gameViewModel.currentLevel.stars) ? "star.fill" : "star")
                                .font(.system(size: 12))
                                .foregroundColor(Color(hex: "#E9C24C"))
                        }
                    }
                }
            }
            
            Spacer()
            
            HStack(spacing: 12) {
                // Total Score
                VStack(spacing: 2) {
                    Text("\(gameViewModel.gameState.totalScore)")
                        .font(.system(size: 20, weight: .bold, design: .rounded))
                        .foregroundColor(gameViewModel.gameState.selectedTheme.accentColor)
                    Text("Total")
                        .font(.system(size: 11, weight: .medium, design: .rounded))
                        .foregroundColor(.white.opacity(0.6))
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(
                    RoundedRectangle(cornerRadius: 10)
                        .fill(Color.white.opacity(0.1))
                )
                
                // Settings Button
                Button(action: { showSettings = true }) {
                    ZStack {
                        Circle()
                            .fill(Color.white.opacity(0.1))
                            .frame(width: 44, height: 44)
                        
                        Image(systemName: "gearshape.fill")
                            .font(.system(size: 20))
                            .foregroundColor(.white)
                    }
                }
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.white.opacity(0.1))
        )
    }
    
    private var menuView: some View {
        VStack(spacing: 24) {
            Spacer()
            
            // Level Preview Area
            VStack(spacing: 20) {
                // Level Badge
                ZStack {
                    Circle()
                        .fill(
                            LinearGradient(
                                gradient: Gradient(colors: [
                                    gameViewModel.gameState.selectedTheme.accentColor,
                                    gameViewModel.gameState.selectedTheme.accentColor.opacity(0.6)
                                ]),
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 120, height: 120)
                        .shadow(color: gameViewModel.gameState.selectedTheme.accentColor.opacity(0.5), radius: 20)
                    
                    VStack(spacing: 4) {
                        Text("\(gameViewModel.currentLevel.number)")
                            .font(.system(size: 48, weight: .bold, design: .rounded))
                            .foregroundColor(Color(hex: "#161439"))
                        
                        Text("LEVEL")
                            .font(.system(size: 14, weight: .bold, design: .rounded))
                            .foregroundColor(Color(hex: "#161439").opacity(0.8))
                    }
                }
                
                // Level Info
                VStack(spacing: 8) {
                    Text("Grid Size: \(gameViewModel.currentLevel.gridSize)×\(gameViewModel.currentLevel.gridSize)")
                        .font(.system(size: 16, weight: .semibold, design: .rounded))
                        .foregroundColor(.white.opacity(0.9))
                    
                    Text("Target: \(gameViewModel.currentLevel.requiredMatches) matches")
                        .font(.system(size: 16, weight: .semibold, design: .rounded))
                        .foregroundColor(.white.opacity(0.9))
                    
                    if let timeLimit = gameViewModel.currentLevel.timeLimit {
                        let minutes = Int(timeLimit) / 60
                        let seconds = Int(timeLimit) % 60
                        Text("Time Limit: \(minutes):\(String(format: "%02d", seconds))")
                            .font(.system(size: 16, weight: .semibold, design: .rounded))
                            .foregroundColor(Color(hex: "#E94C4C"))
                    }
                }
            }
            
            // Stats Grid
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                miniStatView(title: "Levels", value: "\(gameViewModel.gameState.completedLevels.count)", icon: "flag.checkered", color: Color(hex: "#4CE9C2"))
                miniStatView(title: "Score", value: "\(gameViewModel.gameState.totalScore)", icon: "star.fill", color: Color(hex: "#E9C24C"))
                miniStatView(title: "Best", value: "\(gameViewModel.gameState.currentLevel)", icon: "crown.fill", color: Color(hex: "#C24CE9"))
            }
            .padding(.horizontal, 20)
            
            // Achievements Preview
            if !gameViewModel.gameState.achievements.isEmpty {
                HStack(spacing: 8) {
                    Image(systemName: "trophy.fill")
                        .font(.system(size: 16))
                        .foregroundColor(Color(hex: "#E9C24C"))
                    
                    Text("Achievements: \(gameViewModel.gameState.achievements.filter { $0.isUnlocked }.count)/\(gameViewModel.gameState.achievements.count)")
                        .font(.system(size: 14, weight: .semibold, design: .rounded))
                        .foregroundColor(.white.opacity(0.8))
                    
                    Spacer()
                    
                    ForEach(gameViewModel.gameState.achievements.prefix(3)) { achievement in
                        Image(systemName: achievement.isUnlocked ? achievement.icon : "lock.fill")
                            .font(.system(size: 14))
                            .foregroundColor(achievement.isUnlocked ? Color(hex: "#E9C24C") : .white.opacity(0.3))
                    }
                }
                .padding()
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color.white.opacity(0.1))
                )
                .padding(.horizontal, 20)
            }
            
            Spacer()
            
            // Action Buttons
            VStack(spacing: 12) {
                // Start Button
                Button(action: {
                    gameViewModel.startGame()
                }) {
                    HStack(spacing: 12) {
                        Image(systemName: "play.fill")
                            .font(.system(size: 24, weight: .bold))
                        Text("START LEVEL \(gameViewModel.currentLevel.number)")
                            .font(.system(size: 20, weight: .bold, design: .rounded))
                    }
                    .foregroundColor(Color(hex: "#161439"))
                    .frame(maxWidth: .infinity)
                    .frame(height: 64)
                    .background(
                        RoundedRectangle(cornerRadius: 16)
                            .fill(
                                LinearGradient(
                                    gradient: Gradient(colors: [
                                        Color(hex: "#E9C24C"),
                                        Color(hex: "#D4AF3A")
                                    ]),
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .shadow(color: Color(hex: "#E9C24C").opacity(0.4), radius: 10, y: 5)
                    )
                }
                
                // Navigation Buttons
                HStack(spacing: 12) {
                    Button(action: {
                        if gameViewModel.currentLevel.number > 1 {
                            gameViewModel.currentLevel = GameViewModel.generateLevel(
                                number: gameViewModel.currentLevel.number - 1,
                                theme: gameViewModel.gameState.selectedTheme
                            )
                        }
                    }) {
                        HStack {
                            Image(systemName: "chevron.left")
                                .font(.system(size: 16, weight: .bold))
                            Text("Previous")
                                .font(.system(size: 16, weight: .semibold, design: .rounded))
                        }
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 50)
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(Color.white.opacity(0.15))
                        )
                    }
                    .disabled(gameViewModel.currentLevel.number <= 1)
                    .opacity(gameViewModel.currentLevel.number <= 1 ? 0.4 : 1.0)
                    
                    Button(action: {
                        gameViewModel.currentLevel = GameViewModel.generateLevel(
                            number: gameViewModel.currentLevel.number + 1,
                            theme: gameViewModel.gameState.selectedTheme
                        )
                    }) {
                        HStack {
                            Text("Next")
                                .font(.system(size: 16, weight: .semibold, design: .rounded))
                            Image(systemName: "chevron.right")
                                .font(.system(size: 16, weight: .bold))
                        }
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 50)
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(Color.white.opacity(0.15))
                        )
                    }
                }
                
                // Quick Actions
                HStack(spacing: 12) {
                    Button(action: { showHowToPlay = true }) {
                        HStack {
                            Image(systemName: "questionmark.circle")
                                .font(.system(size: 14))
                            Text("How to Play")
                                .font(.system(size: 14, weight: .medium, design: .rounded))
                        }
                        .foregroundColor(.white.opacity(0.8))
                        .frame(maxWidth: .infinity)
                        .frame(height: 44)
                        .background(
                            RoundedRectangle(cornerRadius: 10)
                                .fill(Color.white.opacity(0.1))
                        )
                    }
                    
                    Button(action: { showSettings = true }) {
                        HStack {
                            Image(systemName: "slider.horizontal.3")
                                .font(.system(size: 14))
                            Text("Settings")
                                .font(.system(size: 14, weight: .medium, design: .rounded))
                        }
                        .foregroundColor(.white.opacity(0.8))
                        .frame(maxWidth: .infinity)
                        .frame(height: 44)
                        .background(
                            RoundedRectangle(cornerRadius: 10)
                                .fill(Color.white.opacity(0.1))
                        )
                    }
                    
                    Button(action: {
                        gameViewModel.restartLevel()
                    }) {
                        HStack {
                            Image(systemName: "arrow.clockwise")
                                .font(.system(size: 14))
                            Text("Restart")
                                .font(.system(size: 14, weight: .medium, design: .rounded))
                        }
                        .foregroundColor(.white.opacity(0.8))
                        .frame(maxWidth: .infinity)
                        .frame(height: 44)
                        .background(
                            RoundedRectangle(cornerRadius: 10)
                                .fill(Color.white.opacity(0.1))
                        )
                    }
                }
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 30)
        }
    }
    
    private func miniStatView(title: String, value: String, icon: String, color: Color) -> some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.system(size: 20))
                .foregroundColor(color)
            
            Text(value)
                .font(.system(size: 18, weight: .bold, design: .rounded))
                .foregroundColor(.white)
            
            Text(title)
                .font(.system(size: 11, weight: .medium, design: .rounded))
                .foregroundColor(.white.opacity(0.7))
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.white.opacity(0.1))
        )
    }

}


struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
    }
}
