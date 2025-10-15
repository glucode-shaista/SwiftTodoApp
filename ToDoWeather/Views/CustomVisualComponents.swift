//
//  CustomVisualComponents.swift
//  ToDoWeather
//
//  Created by Shaista Naran Kara on 2025/08/25.
//

import SwiftUI
import Charts

// MARK: - Modern Progress Indicator

struct ModernProgressIndicator: View {
    let progress: Double
    let color: Color
    let size: CGFloat
    
    @State private var animatedProgress: Double = 0
    
    var body: some View {
        ZStack {
            // Background circle
            Circle()
                .stroke(color.opacity(0.2), lineWidth: 4)
                .frame(width: size, height: size)
            
            // Progress circle
            Circle()
                .trim(from: 0, to: animatedProgress)
                .stroke(
                    LinearGradient(
                        colors: [color, color.opacity(0.7)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    style: StrokeStyle(lineWidth: 4, lineCap: .round)
                )
                .frame(width: size, height: size)
                .rotationEffect(.degrees(-90))
                .animation(.easeInOut(duration: 1.0), value: animatedProgress)
            
            // Center text
            Text("\(Int(progress * 100))%")
                .font(.title3)
                .fontWeight(.bold)
                .foregroundColor(color)
        }
        .onAppear {
            animatedProgress = progress
        }
        .onChange(of: progress) { _, newValue in
            withAnimation(.easeInOut(duration: 0.5)) {
                animatedProgress = newValue
            }
        }
    }
}

// MARK: - Weather Condition Badge

struct WeatherConditionBadge: View {
    let condition: String
    let color: Color
    
    var body: some View {
        HStack(spacing: 6) {
            Circle()
                .fill(color)
                .frame(width: 8, height: 8)
            
            Text(condition)
                .font(.caption)
                .fontWeight(.medium)
                .foregroundColor(.primary)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 6)
        .background(
            Capsule()
                .fill(.ultraThinMaterial)
                .overlay(
                    Capsule()
                        .stroke(color.opacity(0.3), lineWidth: 1)
                )
        )
    }
}

// MARK: - Animated Temperature Display

struct AnimatedTemperatureDisplay: View {
    let temperature: Double
    let size: CGFloat
    let color: Color
    
    @State private var animatedTemperature: Double = 0
    @State private var isAnimating = false
    
    var body: some View {
        VStack(spacing: 6) {
            Text("\(Int(animatedTemperature))°")
                .font(.system(size: size, weight: .bold, design: .default))
                .foregroundColor(color)
                .scaleEffect(isAnimating ? 1.05 : 1.0)
                .animation(.easeInOut(duration: 0.3), value: isAnimating)
            
            // Temperature trend indicator
            HStack(spacing: 3) {
                ForEach(0..<3, id: \.self) { index in
                    Circle()
                        .fill(color.opacity(0.4))
                        .frame(width: 5, height: 5)
                        .scaleEffect(isAnimating ? 1.3 : 1.0)
                        .animation(
                            .easeInOut(duration: 0.6)
                            .delay(Double(index) * 0.15)
                            .repeatForever(autoreverses: true),
                            value: isAnimating
                        )
                }
            }
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 1.2)) {
                animatedTemperature = temperature
            }
            
            withAnimation(.easeInOut(duration: 2.5).repeatForever(autoreverses: true)) {
                isAnimating = true
            }
        }
    }
}

// MARK: - Floating Action Button

struct FloatingActionButton: View {
    let icon: String
    let color: Color
    let action: () -> Void
    
    @State private var isPressed = false
    
    var body: some View {
        Button(action: action) {
            Image(systemName: icon)
                .font(.system(size: 20, weight: .semibold))
                .foregroundColor(.white)
                .frame(width: 56, height: 56)
                .background(
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [color, color.opacity(0.8)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .shadow(color: color.opacity(0.4), radius: 8, x: 0, y: 4)
                )
                .scaleEffect(isPressed ? 0.95 : 1.0)
        }
        .buttonStyle(PlainButtonStyle())
        .onLongPressGesture(minimumDuration: 0, maximumDistance: .infinity, pressing: { pressing in
            withAnimation(.easeInOut(duration: 0.1)) {
                isPressed = pressing
            }
        }, perform: {})
    }
}

// MARK: - Glass Card

struct GlassCard<Content: View>: View {
    let content: Content
    let cornerRadius: CGFloat
    let shadowRadius: CGFloat
    
    init(
        cornerRadius: CGFloat = 16,
        shadowRadius: CGFloat = 10,
        @ViewBuilder content: () -> Content
    ) {
        self.cornerRadius = cornerRadius
        self.shadowRadius = shadowRadius
        self.content = content()
    }
    
    var body: some View {
        content
            .padding(20)
            .background(
                RoundedRectangle(cornerRadius: cornerRadius)
                    .fill(.ultraThinMaterial.opacity(0.7))
                    .shadow(color: .black.opacity(0.1), radius: shadowRadius, x: 0, y: 5)
            )
    }
}

// MARK: - Animated Chart

struct AnimatedChart<Data: Identifiable>: View where Data: Hashable {
    let data: [Data]
    let xValue: KeyPath<Data, String>
    let yValue: KeyPath<Data, Double>
    let color: Color
    
    @State private var animatedData: [Data] = []
    
    var body: some View {
        Chart {
            ForEach(animatedData) { item in
                LineMark(
                    x: .value("X", item[keyPath: xValue]),
                    y: .value("Y", item[keyPath: yValue])
                )
                .foregroundStyle(color)
                .lineStyle(StrokeStyle(lineWidth: 3, lineCap: .round))
                
                PointMark(
                    x: .value("X", item[keyPath: xValue]),
                    y: .value("Y", item[keyPath: yValue])
                )
                .foregroundStyle(color)
                .symbolSize(8)
            }
        }
        .chartXAxis {
            AxisMarks { value in
                AxisValueLabel()
                    .font(.caption)
            }
        }
        .chartYAxis {
            AxisMarks { value in
                AxisValueLabel()
                    .font(.caption)
            }
        }
        .onAppear {
            animateData()
        }
    }
    
    private func animateData() {
        animatedData = []
        
        for (index, item) in data.enumerated() {
            DispatchQueue.main.asyncAfter(deadline: .now() + Double(index) * 0.1) {
                withAnimation(.easeInOut(duration: 0.5)) {
                    animatedData.append(item)
                }
            }
        }
    }
}

// MARK: - Weather Icon with Animation

struct AnimatedWeatherIconSmall: View {
    let condition: Int
    let size: CGFloat
    
    @State private var rotation: Double = 0
    @State private var scale: CGFloat = 1.0
    
    var body: some View {
        Image(systemName: iconName)
            .font(.system(size: size))
            .foregroundColor(iconColor)
            .rotationEffect(.degrees(rotation))
            .scaleEffect(scale)
            .onAppear {
                startAnimation()
            }
    }
    
    private var iconName: String {
        switch condition {
        case 1000: return "sun.max.fill"
        case 1003: return "cloud.sun.fill"
        case 1006, 1009: return "cloud.fill"
        case 1063, 1180, 1183, 1186, 1189, 1192, 1195: return "cloud.rain.fill"
        case 1066, 1114, 1117, 1210, 1213, 1216, 1219, 1222, 1225: return "cloud.snow.fill"
        case 1087, 1273, 1276: return "cloud.bolt.fill"
        case 1030, 1135, 1147: return "cloud.fog.fill"
        default: return "cloud.fill"
        }
    }
    
    private var iconColor: Color {
        switch condition {
        case 1000: return .yellow
        case 1003: return .orange
        case 1006, 1009: return .gray
        case 1063, 1180, 1183, 1186, 1189, 1192, 1195: return .blue
        case 1066, 1114, 1117, 1210, 1213, 1216, 1219, 1222, 1225: return .cyan
        case 1087, 1273, 1276: return .purple
        case 1030, 1135, 1147: return .gray
        default: return .blue
        }
    }
    
    private func startAnimation() {
        withAnimation(.easeInOut(duration: 2.0).repeatForever(autoreverses: true)) {
            scale = 1.1
        }
        
        if condition == 1000 { // Sun rotates
            withAnimation(.linear(duration: 8.0).repeatForever(autoreverses: false)) {
                rotation = 360
            }
        }
    }
}

// MARK: - Gradient Text

struct GradientText: View {
    let text: String
    let colors: [Color]
    let font: Font
    
    var body: some View {
        Text(text)
            .font(font)
            .foregroundStyle(
                LinearGradient(
                    colors: colors,
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
    }
}

// MARK: - Pulsing Circle

struct PulsingCircle: View {
    let color: Color
    let size: CGFloat
    
    @State private var pulseScale: CGFloat = 1.0
    @State private var opacity: Double = 1.0
    
    var body: some View {
        Circle()
            .fill(color)
            .frame(width: size, height: size)
            .scaleEffect(pulseScale)
            .opacity(opacity)
            .onAppear {
                withAnimation(.easeInOut(duration: 1.5).repeatForever(autoreverses: false)) {
                    pulseScale = 1.5
                    opacity = 0.0
                }
            }
    }
}

#Preview {
    VStack(spacing: 20) {
        ModernProgressIndicator(progress: 0.75, color: .blue, size: 60)
        
        WeatherConditionBadge(condition: "Sunny", color: .yellow)
        
        AnimatedTemperatureDisplay(temperature: 25, size: 48, color: .blue)
        
        FloatingActionButton(icon: "plus", color: .blue) {
            Logger.info("FAB tapped", category: .ui)
        }
        
        GlassCard {
            Text(String(localized: "glass_card_example"))
                .font(.headline)
        }
    }
    .padding()
}
