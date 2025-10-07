//
//  OnboardingView.swift
//  ToDoWeather
//
//  Created by Shaista Naran Kara on 2025/08/25.
//

import SwiftUI

struct OnboardingView: View {
    @EnvironmentObject private var onboardingManager: OnboardingManager
    @State private var dragOffset: CGFloat = 0
    @State private var isAnimating: Bool = false
    
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                // Background gradient
                LinearGradient(
                    gradient: Gradient(colors: [
                        Color.blue.opacity(0.1),
                        Color.purple.opacity(0.1),
                        Color.blue.opacity(0.05)
                    ]),
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()
                
                VStack(spacing: 0) {
                    // Page content
                    TabView(selection: $onboardingManager.currentPageIndex) {
                        ForEach(OnboardingPage.pages.indices, id: \.self) { index in
                            OnboardingPageView(
                                page: OnboardingPage.pages[index],
                                onboardingManager: onboardingManager
                            )
                            .tag(index)
                        }
                    }
                    .tabViewStyle(PageTabViewStyle(indexDisplayMode: .never))
                    .animation(.easeInOut(duration: 0.3), value: onboardingManager.currentPageIndex)
                    
                    // Custom page indicator
                    HStack(spacing: 8) {
                        ForEach(OnboardingPage.pages.indices, id: \.self) { index in
                            Circle()
                                .fill(index == onboardingManager.currentPageIndex ? Color.blue : Color.gray.opacity(0.3))
                                .frame(width: 8, height: 8)
                                .scaleEffect(index == onboardingManager.currentPageIndex ? 1.2 : 1.0)
                                .animation(.easeInOut(duration: 0.2), value: onboardingManager.currentPageIndex)
                        }
                    }
                    .padding(.bottom, 20)
                }
            }
        }
        .onAppear {
            isAnimating = true
        }
    }
}

struct OnboardingPageView: View {
    let page: OnboardingPage
    @ObservedObject var onboardingManager: OnboardingManager
    @State private var isImageAnimating: Bool = false
    
    var body: some View {
        VStack(spacing: 30) {
            Spacer()
            
            // Animated icon
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            gradient: Gradient(colors: [Color.blue.opacity(0.2), Color.purple.opacity(0.2)]),
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 120, height: 120)
                    .scaleEffect(isImageAnimating ? 1.0 : 0.8)
                    .opacity(isImageAnimating ? 1.0 : 0.7)
                
                Image(systemName: page.imageName)
                    .font(.system(size: 50, weight: .medium))
                    .foregroundColor(.blue)
                    .scaleEffect(isImageAnimating ? 1.0 : 0.8)
            }
            .animation(.easeInOut(duration: 0.6).delay(0.2), value: isImageAnimating)
            
            // Content
            VStack(spacing: 16) {
                Text(page.title)
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .multilineTextAlignment(.center)
                    .foregroundColor(.primary)
                    .padding(.horizontal, 32)
                
                Text(page.subtitle)
                    .font(.title2)
                    .fontWeight(.medium)
                    .foregroundColor(.secondary)
                    .padding(.horizontal, 32)
                
                Text(page.description)
                    .font(.body)
                    .multilineTextAlignment(.center)
                    .foregroundColor(.secondary)
                    .padding(.horizontal, 40)
                    .lineLimit(nil)
            }
            
            Spacer()
            
            // Action buttons
            VStack(spacing: 12) {
                Button(action: handlePrimaryAction) {
                    HStack {
                        Text(page.primaryButtonTitle)
                            .font(.headline)
                            .fontWeight(.semibold)
                        
                        if !page.isLastPage {
                            Image(systemName: "arrow.right")
                                .font(.headline)
                        }
                    }
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 56)
                    .background(
                        LinearGradient(
                            gradient: Gradient(colors: [Color.blue, Color.purple]),
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .cornerRadius(16)
                    .shadow(color: Color.blue.opacity(0.3), radius: 8, x: 0, y: 4)
                }
                .buttonStyle(ScaleButtonStyle())
                
                if let secondaryTitle = page.secondaryButtonTitle {
                    Button(action: handleSecondaryAction) {
                        Text(secondaryTitle)
                            .font(.subheadline)
                            .fontWeight(.medium)
                            .foregroundColor(.blue)
                            .frame(maxWidth: .infinity)
                            .frame(height: 44)
                    }
                    .buttonStyle(ScaleButtonStyle())
                }
            }
            .padding(.horizontal, 32)
            .padding(.bottom, 50)
        }
        .onAppear {
            isImageAnimating = true
        }
        .onChange(of: onboardingManager.currentPageIndex) { _ in
            isImageAnimating = false
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                isImageAnimating = true
            }
        }
    }
    
    private func handlePrimaryAction() {
        if page.id == 3 { // Location permission page
            onboardingManager.requestLocationPermission()
        } else if page.isLastPage {
            onboardingManager.completeOnboarding()
        } else {
            onboardingManager.nextPage()
        }
    }
    
    private func handleSecondaryAction() {
        if page.id == 3 { // Location permission page - skip
            onboardingManager.nextPage()
        }
    }
}

struct ScaleButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.95 : 1.0)
            .animation(.easeInOut(duration: 0.1), value: configuration.isPressed)
    }
}

#Preview {
    OnboardingView()
        .environmentObject(OnboardingManager())
}
