//
//  WeatherTaskSuggestions.swift
//  ToDoWeather
//
//  Created by Shaista Naran Kara on 2025/08/25.
//

import SwiftUI
import Foundation

struct WeatherTaskSuggestions {
    static func getSuggestions(for weather: WeatherResponse) -> [TaskSuggestion] {
        var suggestions: [TaskSuggestion] = []
        
        let conditionCode = weather.current.condition.code
        let temperature = weather.current.temp_c
        let isRaining = weather.current.condition.text.lowercased().contains("rain")
        let isSnowing = weather.current.condition.text.lowercased().contains("snow")
        let isSunny = weather.current.condition.text.lowercased().contains("sun") || conditionCode == 1000
        
        // Temperature-based suggestions
        if temperature > 25 {
            suggestions.append(TaskSuggestion(
                title: String(localized: "stay_hydrated"),
                description: String(localized: "stay_hydrated_description"),
                category: .health,
                priority: .high,
                weatherReason: String(localized: "hot_weather_detected")
            ))
            
            if isSunny {
                suggestions.append(TaskSuggestion(
                    title: String(localized: "apply_sunscreen"),
                    description: String(localized: "apply_sunscreen_description"),
                    category: .health,
                    priority: .high,
                    weatherReason: String(localized: "sunny_weather_detected")
                ))
            }
        } else if temperature < 5 {
            suggestions.append(TaskSuggestion(
                title: String(localized: "dress_warmly"),
                description: String(localized: "dress_warmly_description"),
                category: .personal,
                priority: .medium,
                weatherReason: String(localized: "cold_weather_detected")
            ))
        }
        
        // Rain-based suggestions
        if isRaining {
            suggestions.append(TaskSuggestion(
                title: String(localized: "grab_umbrella"),
                description: String(localized: "grab_umbrella_description"),
                category: .personal,
                priority: .high,
                weatherReason: String(localized: "rainy_weather_detected")
            ))
            
            suggestions.append(TaskSuggestion(
                title: String(localized: "indoor_activities"),
                description: String(localized: "indoor_activities_description"),
                category: .work,
                priority: .medium,
                weatherReason: String(localized: "rainy_weather_indoor_focus")
            ))
        }
        
        // Snow-based suggestions
        if isSnowing {
            suggestions.append(TaskSuggestion(
                title: String(localized: "check_road_conditions"),
                description: String(localized: "check_road_conditions_description"),
                category: .personal,
                priority: .high,
                weatherReason: String(localized: "snowy_weather_detected")
            ))
            
            suggestions.append(TaskSuggestion(
                title: String(localized: "winter_safety"),
                description: String(localized: "winter_safety_description"),
                category: .health,
                priority: .high,
                weatherReason: String(localized: "snowy_weather_safety")
            ))
        }
        
        // Wind-based suggestions
        if weather.current.wind_kph > 30 {
            suggestions.append(TaskSuggestion(
                title: String(localized: "secure_outdoor_items"),
                description: String(localized: "secure_outdoor_items_description"),
                category: .personal,
                priority: .medium,
                weatherReason: String(localized: "high_winds_detected")
            ))
        }
        
        // UV Index suggestions
        if weather.current.uv > 6 {
            suggestions.append(TaskSuggestion(
                title: "UV Protection",
                description: "High UV index today! Limit sun exposure and wear protective clothing.",
                category: .health,
                priority: .high,
                weatherReason: "High UV index detected"
            ))
        }
        
        // Perfect weather suggestions
        if temperature >= 18 && temperature <= 25 && !isRaining && !isSnowing {
            suggestions.append(TaskSuggestion(
                title: "Outdoor Exercise",
                description: "Perfect weather for outdoor activities! Great day for a walk, run, or bike ride.",
                category: .health,
                priority: .medium,
                weatherReason: "Ideal outdoor weather"
            ))
            
            suggestions.append(TaskSuggestion(
                title: "Garden Work",
                description: "Great weather for gardening or outdoor maintenance tasks.",
                category: .personal,
                priority: .low,
                weatherReason: "Perfect gardening weather"
            ))
        }
        
        // Time-based suggestions
        let hour = Calendar.current.component(.hour, from: Date())
        if hour >= 6 && hour <= 10 && isSunny {
            suggestions.append(TaskSuggestion(
                title: "Morning Fresh Air",
                description: "Beautiful morning! Perfect time for a refreshing walk or outdoor coffee.",
                category: .personal,
                priority: .low,
                weatherReason: "Sunny morning weather"
            ))
        }
        
        return suggestions
    }
}

struct TaskSuggestion: Identifiable {
    let id = UUID()
    let title: String
    let description: String
    let category: TaskCategory
    let priority: TaskPriority
    let weatherReason: String
    
    enum TaskPriority: String, CaseIterable {
        case low = "Low"
        case medium = "Medium"
        case high = "High"
        
        var color: Color {
            switch self {
            case .low: return .green
            case .medium: return .orange
            case .high: return .red
            }
        }
    }
}

struct WeatherSuggestionsView: View {
    let suggestions: [TaskSuggestion]
    let onSuggestionTap: (TaskSuggestion) -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Image(systemName: "lightbulb.fill")
                    .foregroundColor(.yellow)
                    .font(.title2)
                
                Text(String(localized: "weather_suggestions"))
                    .font(.headline)
                    .fontWeight(.semibold)
                    .foregroundColor(.primary)
                
                Spacer()
                
                Text("\(suggestions.count)")
                    .font(.caption)
                    .fontWeight(.medium)
                    .foregroundColor(.white)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(
                        Capsule()
                            .fill(.blue)
                    )
            }
            
            if suggestions.isEmpty {
                Text(String(localized: "no_weather_suggestions"))
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .italic()
            } else {
                LazyVStack(spacing: 12) {
                    ForEach(suggestions) { suggestion in
                        WeatherSuggestionCard(
                            suggestion: suggestion,
                            onTap: { onSuggestionTap(suggestion) }
                        )
                    }
                }
            }
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(.ultraThinMaterial.opacity(0.7))
                .shadow(color: .black.opacity(0.1), radius: 10, x: 0, y: 5)
        )
    }
}

struct WeatherSuggestionCard: View {
    let suggestion: TaskSuggestion
    let onTap: () -> Void
    
    @State private var isPressed = false
    @State private var scale: CGFloat = 1.0
    
    var body: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text(suggestion.title)
                        .font(.subheadline)
                        .fontWeight(.medium)
                        .foregroundColor(.primary)
                    
                    Spacer()
                    
                    Text(suggestion.priority.rawValue)
                        .font(.caption2)
                        .fontWeight(.medium)
                        .foregroundColor(.white)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(
                            Capsule()
                                .fill(suggestion.priority.color)
                        )
                }
                
                Text(suggestion.description)
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.leading)
                
                HStack {
                    Image(systemName: suggestion.category.icon)
                        .font(.caption2)
                        .foregroundColor(colorFromString(suggestion.category.color))
                    
                    Text(suggestion.weatherReason)
                        .font(.caption2)
                        .foregroundColor(.secondary)
                        .italic()
                    
                    Spacer()
                }
            }
            
            Button(action: {
                // Animate the plus icon
                withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                    scale = 1.2
                }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                        scale = 1.0
                    }
                }
                onTap()
            }) {
                Image(systemName: "plus.circle.fill")
                    .font(.title3)
                    .foregroundColor(.blue)
                    .scaleEffect(scale)
                    .animation(.spring(response: 0.3, dampingFraction: 0.6), value: scale)
            }
            .buttonStyle(PlainButtonStyle())
            .onLongPressGesture(minimumDuration: 0, maximumDistance: .infinity, pressing: { pressing in
                withAnimation(.easeInOut(duration: 0.1)) {
                    isPressed = pressing
                }
            }, perform: {})
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(.ultraThinMaterial)
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(.blue.opacity(0.3), lineWidth: 1)
                )
        )
    }
}

// MARK: - Helper Functions

private func colorFromString(_ colorString: String) -> Color {
    switch colorString {
    case "blue": return .blue
    case "orange": return .orange
    case "green": return .green
    case "red": return .red
    case "yellow": return .yellow
    case "brown": return .brown
    case "purple": return .purple
    case "indigo": return .indigo
    case "gray": return .gray
    default: return .blue
    }
}

#Preview {
    WeatherSuggestionsView(
        suggestions: [
            TaskSuggestion(
                title: "Stay Hydrated",
                description: "Perfect weather for outdoor activities! Don't forget to drink plenty of water.",
                category: .health,
                priority: .high,
                weatherReason: "Hot weather detected"
            ),
            TaskSuggestion(
                title: "Grab an Umbrella",
                description: "Rain is expected! Don't forget your umbrella or raincoat.",
                category: .personal,
                priority: .high,
                weatherReason: "Rainy weather detected"
            )
        ],
        onSuggestionTap: { _ in }
    )
    .padding()
}
