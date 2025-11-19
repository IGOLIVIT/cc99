//
//  OnboardingView.swift
//  QuantumQuest
//
//  Interactive onboarding screens
//

import SwiftUI

struct OnboardingView: View {
    @StateObject private var viewModel = OnboardingViewModel()
    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding = false
    
    var body: some View {
        ZStack {
            Color(hex: "#161439")
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Progress Indicator
                HStack(spacing: 8) {
                    ForEach(0..<viewModel.pages.count, id: \.self) { index in
                        Capsule()
                            .fill(index == viewModel.currentPage ? Color(hex: "#E9C24C") : Color.white.opacity(0.3))
                            .frame(width: index == viewModel.currentPage ? 40 : 20, height: 4)
                            .animation(.spring(), value: viewModel.currentPage)
                    }
                }
                .padding(.top, 50)
                .padding(.bottom, 30)
                
                // Content
                TabView(selection: $viewModel.currentPage) {
                    ForEach(Array(viewModel.pages.enumerated()), id: \.element.id) { index, page in
                        onboardingPageView(page: page)
                            .tag(index)
                    }
                }
                .tabViewStyle(PageTabViewStyle(indexDisplayMode: .never))
                
                // Navigation Buttons
                HStack(spacing: 20) {
                    if viewModel.currentPage > 0 {
                        Button(action: {
                            withAnimation {
                                viewModel.previousPage()
                            }
                        }) {
                            Image(systemName: "chevron.left")
                                .font(.system(size: 20, weight: .bold))
                                .foregroundColor(.white)
                                .frame(width: 50, height: 50)
                                .background(
                                    Circle()
                                        .fill(Color.white.opacity(0.2))
                                )
                        }
                    } else {
                        Spacer()
                            .frame(width: 50, height: 50)
                    }
                    
                    Spacer()
                    
                    Button(action: {
                        if viewModel.isLastPage {
                            hasCompletedOnboarding = true
                        } else {
                            withAnimation {
                                viewModel.nextPage()
                            }
                        }
                    }) {
                        HStack(spacing: 12) {
                            Text(viewModel.isLastPage ? "Get Started" : "Next")
                                .font(.system(size: 18, weight: .bold, design: .rounded))
                            
                            Image(systemName: viewModel.isLastPage ? "checkmark" : "chevron.right")
                                .font(.system(size: 18, weight: .bold))
                        }
                        .foregroundColor(Color(hex: "#161439"))
                        .padding(.horizontal, 30)
                        .padding(.vertical, 15)
                        .background(
                            RoundedRectangle(cornerRadius: 25)
                                .fill(Color(hex: "#E9C24C"))
                        )
                    }
                }
                .padding(.horizontal, 40)
                .padding(.bottom, 50)
            }
        }
    }
    
    private func onboardingPageView(page: OnboardingPage) -> some View {
        VStack(spacing: 30) {
            Spacer()
            
            // Icon
            ZStack {
                Circle()
                    .fill(page.color.opacity(0.2))
                    .frame(width: 140, height: 140)
                
                Image(systemName: page.imageName)
                    .font(.system(size: 60, weight: .bold))
                    .foregroundColor(page.color)
            }
            
            // Title
            Text(page.title)
                .font(.system(size: 32, weight: .bold, design: .rounded))
                .foregroundColor(.white)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
            
            // Description
            Text(page.description)
                .font(.system(size: 18, weight: .regular, design: .rounded))
                .foregroundColor(.white.opacity(0.8))
                .multilineTextAlignment(.center)
                .lineSpacing(8)
                .padding(.horizontal, 40)
            
            Spacer()
        }
    }
}

struct OnboardingView_Previews: PreviewProvider {
    static var previews: some View {
        OnboardingView()
    }
}

