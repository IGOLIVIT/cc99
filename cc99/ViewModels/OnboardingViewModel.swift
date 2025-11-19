//
//  OnboardingViewModel.swift
//  QuantumQuest
//
//  Onboarding flow management
//

import Foundation
import SwiftUI
import Combine

class OnboardingViewModel: ObservableObject {
    @Published var currentPage: Int = 0
    
    let pages: [OnboardingPage] = [
        OnboardingPage(
            title: "Welcome to the Game",
            description: "Embark on a journey through quantum mechanics where you'll manipulate particles to solve challenging puzzles. Master unique gameplay mechanics and strategic thinking.",
            imageName: "sparkles",
            color: Color(hex: "#E9C24C")
        ),
        OnboardingPage(
            title: "Match Quantum Elements",
            description: "Swap adjacent quantum particles to create matches of three or more. Each element type has unique properties and energy levels. Plan your moves carefully to maximize your score.",
            imageName: "arrow.triangle.swap",
            color: Color(hex: "#4CE9C2")
        ),
        OnboardingPage(
            title: "Master Adaptive Challenges",
            description: "Progress through increasingly complex levels that adapt to your skill. Complete objectives within time limits to earn stars. The difficulty increases as you advance through levels.",
            imageName: "chart.line.uptrend.xyaxis",
            color: Color(hex: "#C24CE9")
        ),
        OnboardingPage(
            title: "Unlock Achievements",
            description: "Earn achievements and rewards as you advance. Customize your experience with multiple visual themes and unlock new styles. Track your progress and compete with your best scores.",
            imageName: "trophy.fill",
            color: Color(hex: "#E94C4C")
        )
    ]
    
    var isLastPage: Bool {
        currentPage == pages.count - 1
    }
    
    func nextPage() {
        if currentPage < pages.count - 1 {
            currentPage += 1
        }
    }
    
    func previousPage() {
        if currentPage > 0 {
            currentPage -= 1
        }
    }
}

struct OnboardingPage: Identifiable {
    let id = UUID()
    let title: String
    let description: String
    let imageName: String
    let color: Color
}

