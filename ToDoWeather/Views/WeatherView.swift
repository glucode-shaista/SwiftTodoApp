//
//  WeatherView.swift
//  ToDoWeather
//
//  Created by Shaista Naran Kara on 2025/08/25.
//

import SwiftUI
import CoreLocation

struct WeatherView: View {
    @StateObject private var viewModel = WeatherViewModel()
    @EnvironmentObject private var locationManager: DebouncedLocationManager
    @Environment(\.modelContext) private var modelContext
    
    @State private var lastUpdated: Date?
    @State private var lastCoord: CLLocationCoordinate2D? = nil
    @State private var weatherTask: Task<Void, Never>? = nil
    @State private var selectedDayId: String? = nil
    @State private var showTaskAddedToast = false
    @State private var addedTaskTitle = ""
    @State private var toastOffset: CGFloat = -100
    
    private let relativeFormatter: RelativeDateTimeFormatter = {
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .full
        return formatter
    }()

    var body: some View {
        ZStack {
            // Full screen background for all states
            if let weather = viewModel.weather {
                dynamicBackground(for: weather.current.condition.code)
            } else {
                // Default background for loading/error states
                LinearGradient(
                    colors: [Color.blue.opacity(0.6), Color.cyan.opacity(0.4), Color.white.opacity(0.2)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()
            }
            
            // Content
            ScrollView {
                VStack(spacing: AppConstants.UI.defaultSpacing) {
                    contentView
                }
                .padding()
            }
        .refreshable {
            if let coord = locationManager.lastLocation {
                // Clear any cached data to force fresh fetch
                lastUpdated = nil
                lastCoord = nil
                await loadWeather(for: coord)
            }
        }
        }
        .onAppear {
            locationManager.requestLocation()
        }
        .onReceive(locationManager.$lastLocation.compactMap { $0 }) { coord in
            lastCoord = coord
            Task { await loadWeather(for: coord) }
        }
    }
    
    // MARK: - Content View
    
    @ViewBuilder
    private var contentView: some View {
        if let error = viewModel.lastError {
            errorView(error: error, isRetryable: error.isRetryable)
        } else if let error = locationManager.locationError {
            errorView(error: error, isRetryable: error.isRetryable)
        } else if viewModel.isLoading || locationManager.isRequestingLocation {
            loadingView
        } else if let weather = viewModel.weather {
            weatherContentView(weather: weather)
        } else if locationManager.authorizationStatus == .denied {
            locationDeniedView
        } else {
            waitingForLocationView
        }
    }
    
    // MARK: - Error View
    
    private func errorView(error: AppError, isRetryable: Bool) -> some View {
        ErrorView(
            error: error,
            onRetry: isRetryable ? {
                if let location = locationManager.lastLocation {
                    Task {
                        await viewModel.load(for: location)
                    }
                } else {
                    locationManager.requestLocation()
                }
            } : nil,
            onDismiss: !isRetryable ? {
                if error == viewModel.lastError {
                    viewModel.lastError = nil
                } else {
                    locationManager.locationError = nil
                }
            } : nil
        )
    }
    
    // MARK: - Loading View
    
    private var loadingView: some View {
        VStack(spacing: 24) {
            ProgressView()
                .scaleEffect(1.2)
                .tint(.blue)
            
            VStack(spacing: 8) {
                Text("Loading Weather...")
                    .font(.headline)
                    .fontWeight(.medium)
                    .foregroundColor(.primary)
                
                if locationManager.isRequestingLocation {
                    Text("Getting your location...")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(
            LinearGradient(
                colors: [Color(.systemBackground), Color(.systemBackground).opacity(0.95)],
                startPoint: .top,
                endPoint: .bottom
            )
        )
    }
    
    // MARK: - Weather Content View
    
    private func weatherContentView(weather: WeatherResponse) -> some View {
        LazyVStack(spacing: 24) {
            headerCard(weather: weather)
            todayDetailsCard(weather: weather)
            lastUpdatedView
            weatherSuggestionsCard(weather: weather)
            hourlyForecastCard(weather: weather)
            dailyForecastCard(weather: weather)
            weeklyForecastChart(weather: weather)
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 16)
        .overlay(
            // Elegant toast notification
            Group {
                if showTaskAddedToast {
                    VStack {
                        HStack(spacing: 12) {
                            Image(systemName: "checkmark.circle.fill")
                                .font(.title2)
                                .foregroundColor(.green)
                            
                            VStack(alignment: .leading, spacing: 2) {
                                Text("Task Added!")
                                    .font(.headline)
                                    .fontWeight(.semibold)
                                    .foregroundColor(.primary)
                                
                                Text("'\(addedTaskTitle)' added to your list")
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                            }
                            
                            Spacer()
                        }
                        .padding(16)
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(.ultraThinMaterial.opacity(0.8))
                                .shadow(color: .black.opacity(0.1), radius: 10, x: 0, y: 5)
                        )
                        .padding(.horizontal, 20)
                        .offset(y: toastOffset)
                        
                        Spacer()
                    }
                    .transition(.move(edge: .top).combined(with: .opacity))
                }
            }
        )
    }
    
    // MARK: - Header Card
    
    private func headerCard(weather: WeatherResponse) -> some View {
        GlassCard(cornerRadius: 20, shadowRadius: 20) {
            VStack(spacing: 20) {
                locationView(weather: weather)
                currentWeatherView(weather: weather)
                currentDetailsView(weather: weather)
            }
        }
    }
    
    private func locationView(weather: WeatherResponse) -> some View {
        VStack(spacing: 4) {
            GradientText(
                text: weather.location.name,
                colors: [.primary, .blue],
                font: .title2
            )
            .fontWeight(.semibold)
            
            Text(weather.location.country)
                .font(.subheadline)
                .foregroundColor(.secondary)
        }
        .accessibilityLabel("Location: \(weather.location.name), \(weather.location.country)")
    }
    
    private func currentWeatherView(weather: WeatherResponse) -> some View {
        HStack(spacing: 20) {
            AnimatedWeatherIcon(condition: weather.current.condition.code)
                .frame(width: 80, height: 80)
            
            VStack(alignment: .leading, spacing: 4) {
                Text("\(formatTemperature(weather.current.temp_c))°")
                    .font(.system(size: 48, weight: .thin, design: .default))
                    .foregroundColor(.primary)
                
                Text(weather.current.condition.text)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Current temperature \(formatTemperature(weather.current.temp_c)) degrees, \(weather.current.condition.text)")
    }
    
    private func currentDetailsView(weather: WeatherResponse) -> some View {
        VStack(spacing: 16) {
            // Top row - Main details
            HStack(spacing: 0) {
                VStack(spacing: 8) {
                    ModernProgressIndicator(
                        progress: Double(weather.current.humidity) / 100.0,
                        color: .blue,
                        size: 50
                    )
                    
                    Text("Humidity")
                        .font(.caption)
                        .fontWeight(.medium)
                        .foregroundColor(.secondary)
                        .padding(.top, 2)
                }
                .frame(maxWidth: .infinity)
                
                VStack(spacing: 8) {
                    AnimatedTemperatureDisplay(
                        temperature: weather.current.feelslike_c,
                        size: 32,
                        color: .orange
                    )
                    
                    Text("Feels like")
                        .font(.caption)
                        .fontWeight(.medium)
                        .foregroundColor(.secondary)
                        .padding(.top, 3)
                }
                .frame(maxWidth: .infinity)
                
                VStack(spacing: 8) {
                    HStack(alignment: .center, spacing: 1) {
                        Image(systemName: "wind")
                            .font(.system(size: 38, weight: .medium))
                            .foregroundColor(.blue)
                            .offset(y: 2)
                        
                        Text("\(Int(weather.current.wind_kph))")
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundColor(.primary)
                    }
                    
                    Text("Wind speed")
                        .font(.caption)
                        .fontWeight(.medium)
                        .foregroundColor(.secondary)
                        .padding(.top, 14)
                }
                .frame(maxWidth: .infinity)
            }
            
            // Bottom row - Precipitation probabilities
            HStack(spacing: 24) {
                // Rain probability
                VStack(spacing: 8) {
                    HStack(spacing: 6) {
                        Image(systemName: "cloud.rain.fill")
                            .font(.title3)
                            .foregroundColor(.blue)
                        
                        Text("\(getRainProbability(weather))%")
                            .font(.title3)
                            .fontWeight(.bold)
                            .foregroundColor(.primary)
                    }
                    
                    Text("Rain chance")
                        .font(.caption)
                        .fontWeight(.medium)
                            .foregroundColor(.secondary)
                        .padding(.top, 2)
                }
                
                // Snow probability
                VStack(spacing: 8) {
                    HStack(spacing: 6) {
                        Image(systemName: "snowflake")
                            .font(.title3)
                            .foregroundColor(.cyan)
                        
                        Text("\(getSnowProbability(weather))%")
                            .font(.title3)
                            .fontWeight(.bold)
                            .foregroundColor(.primary)
                    }
                    
                    Text("Snow chance")
                                        .font(.caption)
                            .fontWeight(.medium)
                                        .foregroundColor(.secondary)
                            .padding(.top, 2) 
                }
                
                // Visibility
                VStack(spacing: 8) {
                    HStack(spacing: 6) {
                        Image(systemName: "eye")
                            .font(.title3)
                            .foregroundColor(.purple)
                        
                        Text("\(Int(weather.current.vis_km))")
                            .font(.title3)
                            .fontWeight(.bold)
                            .foregroundColor(.primary)
                    }
                    
                    Text("km visibility")
                                        .font(.caption)
                        .fontWeight(.medium)
                                        .foregroundColor(.secondary)
                        .padding(.top, 2)
                }
            }
        }
        .padding(.top, 8)
    }
    
    private func getRainProbability(_ weather: WeatherResponse) -> Int {
        // Get rain probability from current hour or first forecast day
        if let currentHour = weather.forecast.forecastday.first?.hour.first,
           let rainChance = currentHour.chance_of_rain {
            return rainChance
        }
        return 0
    }
    
    private func getSnowProbability(_ weather: WeatherResponse) -> Int {
        // Get snow probability from current hour or first forecast day
        if let currentHour = weather.forecast.forecastday.first?.hour.first,
           let snowChance = currentHour.chance_of_snow {
            return snowChance
        }
        return 0
    }
    
    // MARK: - Weather Suggestions Card
    
    private func weatherSuggestionsCard(weather: WeatherResponse) -> some View {
        let suggestions = WeatherTaskSuggestions.getSuggestions(for: weather)
        
        return WeatherSuggestionsView(suggestions: suggestions) { suggestion in
            // Add the suggested task directly to the task list
            addSuggestedTask(suggestion)
        }
    }
    
    private func addSuggestedTask(_ suggestion: TaskSuggestion) {
        // Haptic feedback for premium feel
        let impactFeedback = UIImpactFeedbackGenerator(style: .medium)
        impactFeedback.impactOccurred()
        
        // Create a new task with the suggestion data
        let newTask = TaskItem(
            title: suggestion.title,
            details: suggestion.description,
            category: suggestion.category,
            dueDate: nil // No due date for weather suggestions
        )
        
        // Add to SwiftData
        modelContext.insert(newTask)
        
        // Save the context
        do {
            try modelContext.save()
            addedTaskTitle = suggestion.title
            
            // Show elegant toast notification
            withAnimation(.spring(response: 0.6, dampingFraction: 0.8)) {
                showTaskAddedToast = true
                toastOffset = 0
            }
            
            // Auto-hide toast after 3 seconds
            DispatchQueue.main.asyncAfter(deadline: .now() + 3.0) {
                withAnimation(.easeInOut(duration: 0.5)) {
                    showTaskAddedToast = false
                    toastOffset = -100
                }
            }
            
            print("✅ Task added: \(suggestion.title)")
        } catch {
            print("❌ Failed to add task: \(error)")
        }
    }
    
    // MARK: - Today Details Card
    
    private func todayDetailsCard(weather: WeatherResponse) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Today's Details")
                .font(.headline)
                .fontWeight(.semibold)
                .foregroundColor(.primary)
            
            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 2), spacing: 16) {
                DetailItem(
                    icon: "thermometer.low",
                    title: "Low",
                    value: "\(formatTemperature(weather.forecast.forecastday.first?.day.mintemp_c ?? 0))°C",
                    color: .blue
                )
                
                DetailItem(
                    icon: "thermometer.high",
                    title: "High",
                    value: "\(formatTemperature(weather.forecast.forecastday.first?.day.maxtemp_c ?? 0))°C",
                    color: .red
                )
                
                DetailItem(
                    icon: "sunrise.fill",
                    title: "Sunrise",
                    value: weather.forecast.forecastday.first?.astro.sunrise ?? "N/A",
                    color: .orange
                )
                
                DetailItem(
                    icon: "sunset.fill",
                    title: "Sunset",
                    value: weather.forecast.forecastday.first?.astro.sunset ?? "N/A",
                    color: .purple
                )
            }
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(.ultraThinMaterial)
                .shadow(color: .black.opacity(0.1), radius: 10, x: 0, y: 5)
        )
    }
    
    // MARK: - Hourly Forecast Card
    
    private func hourlyForecastCard(weather: WeatherResponse) -> some View {
        VStack(alignment: .leading, spacing: 16) {
                                Text("Hourly Forecast")
                                    .font(.headline)
                .fontWeight(.semibold)
                .foregroundColor(.primary)
                                
                                ScrollView(.horizontal, showsIndicators: false) {
                LazyHStack(spacing: 16) {
                    ForEach(weather.forecast.forecastday.first?.hour.prefix(24) ?? []) { hour in
                        hourlyForecastItem(hour: hour)
                    }
                }
                .padding(.horizontal, 4)
            }
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(.ultraThinMaterial)
                .shadow(color: .black.opacity(0.1), radius: 10, x: 0, y: 5)
        )
    }
    
    private func hourlyForecastItem(hour: Hour) -> some View {
        VStack(spacing: 6) {
                                                Text(hour.hourString)
                                                    .font(.caption)
                .fontWeight(.medium)
                .foregroundColor(.primary)
                                                
            CachedAsyncImage(url: URL(string: "https:\(hour.condition.icon)")) { image in
                                                    image.resizable().scaledToFit()
                                                } placeholder: {
                                                    ProgressView()
                    .scaleEffect(0.8)
                                                }
            .frame(width: 32, height: 32)
                                                
                                                Text("\(Int(hour.temp_c))°")
                                                    .font(.caption)
                .fontWeight(.semibold)
                .foregroundColor(.primary)
            
            rainChanceView(hour: hour)
            snowChanceView(hour: hour)
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 6)
        .background(
            RoundedRectangle(cornerRadius: 8)
                .fill(.ultraThinMaterial)
        )
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(hour.hourString): \(Int(hour.temp_c)) degrees, \(hour.condition.text)")
    }
    
    private func rainChanceView(hour: Hour) -> some View {
        Group {
                                                if let rain = hour.chance_of_rain, rain > 0 {
                HStack(spacing: 3) {
                                                        Image(systemName: "cloud.rain.fill")
                        .font(.caption2)
                                                        Text("\(rain)%")
                                                    .font(.caption2)
                }
                                                    .foregroundColor(.blue)
            } else {
                HStack(spacing: 3) {
                    Image(systemName: "cloud.rain.fill")
                        .font(.caption2)
                    Text("0%")
                        .font(.caption2)
                }
                .foregroundColor(.clear)
                .accessibilityHidden(true)
            }
        }
    }
    
    private func snowChanceView(hour: Hour) -> some View {
        Group {
                                                if let snow = hour.chance_of_snow, snow > 0 {
                HStack(spacing: 3) {
                                                        Image(systemName: "snowflake")
                        .font(.caption2)
                                                        Text("\(snow)%")
                        .font(.caption2)
                                                    }
                        .foregroundColor(.cyan)
            } else {
                HStack(spacing: 3) {
                    Image(systemName: "snowflake")
                                                    .font(.caption2)
                    Text("0%")
                        .font(.caption2)
                }
                .foregroundColor(.clear)
                .accessibilityHidden(true)
            }
        }
    }
    
    // MARK: - Daily Forecast Card
    
    private func dailyForecastCard(weather: WeatherResponse) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("\(weather.forecast.forecastday.count)-Day Forecast")
                                .font(.headline)
                .fontWeight(.semibold)
                .foregroundColor(.primary)
                            
            LazyVStack(alignment: .leading, spacing: 10) {
                            ForEach(weather.forecast.forecastday) { day in
                    dailyForecastItem(day: day)
                }
            }
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(.ultraThinMaterial)
                .shadow(color: .black.opacity(0.1), radius: 10, x: 0, y: 5)
        )
    }
    
    private func dailyForecastItem(day: ForecastDay) -> some View {
        VStack(spacing: 0) {
            VStack(spacing: 8) {
                    HStack(spacing: 12) {
                                        Text(day.weekday)
                        .font(.subheadline)
                        .fontWeight(.medium)
                        .foregroundColor(.primary)
                                            .frame(width: 50, alignment: .leading)
                        .accessibilityLabel("Day: \(day.weekdayFull)")
                                        
                    CachedAsyncImage(url: URL(string: "https:\(day.day.condition.icon)")) { image in
                                            image.resizable().scaledToFit()
                                        } placeholder: {
                                            ProgressView()
                            .scaleEffect(0.8)
                    }
                    .frame(width: 28, height: 28)
                    .accessibilityLabel("Weather icon for \(day.weekdayFull)")
                    
                    HStack(spacing: 6) {
                        Text("\(formatTemperature(day.day.mintemp_c))° /")
                            .font(.subheadline)
                            .fontWeight(.semibold)
                            .foregroundColor(.primary)
                        
                        Text("\(formatTemperature(day.day.maxtemp_c))°")
                            .font(.subheadline)
                            .fontWeight(.semibold)
                            .foregroundColor(.primary)
                    }
                    .frame(width: 70, alignment: .leading)
                    
                    VStack(spacing: 4) {
                        // Rain probability
                                    if let rain = day.day.daily_chance_of_rain, rain > 0 {
                            HStack(spacing: 3) {
                                            Image(systemName: "cloud.rain.fill")
                                    .font(.caption2)
                                Text("\(rain)%")
                                    .font(.caption2)
                                    .fontWeight(.semibold)
                                        }
                                        .foregroundColor(.blue)
                                    }
                                    
                        // Snow probability
                                    if let snow = day.day.daily_chance_of_snow, snow > 0 {
                            HStack(spacing: 3) {
                                            Image(systemName: "snowflake")
                                    .font(.caption2)
                                Text("\(snow)%")
                                    .font(.caption2)
                                    .fontWeight(.semibold)
                            }
                            .foregroundColor(.cyan)
                        }
                    }
                    
                    Spacer()
                    
                    Button(action: {
                        withAnimation(.easeInOut(duration: 0.3)) {
                            selectedDayId = selectedDayId == day.id ? nil : day.id
                        }
                    }) {
                        Image(systemName: selectedDayId == day.id ? "chevron.up" : "chevron.down")
                                        .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    .accessibilityLabel("\(day.weekdayFull): \(formatTemperature(day.day.mintemp_c)) to \(formatTemperature(day.day.maxtemp_c)) degrees, \(day.day.condition.text)\(rainSnowAccessibilityText(day: day)). Tap to \(selectedDayId == day.id ? "collapse" : "expand") hourly forecast")
                }
                
                // Condition text on its own line
                HStack {
                    Text(day.day.condition.text)
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.leading)
                    
                    Spacer()
                }
                .padding(.leading, 76) // Align with the content above (60 + 16)
            }
            .padding(.vertical, 4)
            
                                    if selectedDayId == day.id {
                expandedHourlyForecast(day: day)
            }
        }
    }
    
    private func expandedHourlyForecast(day: ForecastDay) -> some View {
                                        ScrollView(.horizontal, showsIndicators: false) {
            LazyHStack(spacing: 16) {
                                                ForEach(day.hour) { hour in
                    hourlyForecastItem(hour: hour)
                }
            }
            .padding(.horizontal, 4)
        }
        .padding(.top, 8)
    }
    
    // MARK: - Weekly Forecast Chart
    
    private func weeklyForecastChart(weather: WeatherResponse) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Temperature Trend")
                .font(.headline)
                .fontWeight(.semibold)
                .foregroundColor(.primary)
            
            WeeklyForecastChart(forecast: weather.forecast.forecastday)
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(.ultraThinMaterial)
                .shadow(color: .black.opacity(0.1), radius: 10, x: 0, y: 5)
        )
    }
    
    // MARK: - Last Updated View
    
    private var lastUpdatedView: some View {
        Group {
            if let lastUpdated = lastUpdated {
                HStack {
                    Spacer()
                    Text("Last updated: \(lastUpdated, formatter: relativeFormatter)")
                                                            .font(.caption)
                        .foregroundColor(.secondary)
                        .accessibilityLabel("Last updated \(lastUpdated, formatter: relativeFormatter)")
                    Spacer()
                }
                .padding(.top, 8)
            }
        }
    }
    
    // MARK: - Location Denied View
    
    private var locationDeniedView: some View {
        VStack(spacing: 16) {
            Image(systemName: "location.slash")
                .font(.largeTitle)
                        .foregroundColor(.red)
            
            Text("Location Access Required")
                .font(.headline)
            
            Text("Location access is required for weather updates. Please enable location access in Settings.")
                .font(.subheadline)
                        .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
            
            Button("Open Settings") {
                if let settingsUrl = URL(string: UIApplication.openSettingsURLString) {
                    UIApplication.shared.open(settingsUrl)
                }
            }
            .buttonStyle(.borderedProminent)
            }
            .padding()
        .accessibilityLabel("Location access denied. Please enable it in Settings.")
        .accessibilityAddTraits(.isStaticText)
    }
    
    // MARK: - Waiting for Location View
    
    private var waitingForLocationView: some View {
        VStack(spacing: 16) {
                                                            ProgressView()
                .scaleEffect(1.2)
            
            Text("Getting your location…")
                .font(.headline)
            
            Text("Please allow location access to get weather for your current location.")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding()
        .accessibilityLabel("Waiting for location permission")
        .accessibilityAddTraits(.isStaticText)
    }
    
    // MARK: - Helper Functions
    
    private func formatTemperature(_ temperature: Double) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.usesGroupingSeparator = false
        formatter.minimumFractionDigits = 0
        formatter.maximumFractionDigits = 0
        formatter.negativePrefix = "−"  // Use proper minus sign
        return formatter.string(from: NSNumber(value: temperature.rounded())) ?? "\(Int(temperature.rounded()))"
    }
    
    private func rainSnowAccessibilityText(day: ForecastDay) -> String {
        var accessibilityText = ""
        
        if let rain = day.day.daily_chance_of_rain, rain > 0 {
            accessibilityText += ", \(rain) percent chance of rain"
        }
        
        if let snow = day.day.daily_chance_of_snow, snow > 0 {
            accessibilityText += ", \(snow) percent chance of snow"
        }
        
        return accessibilityText
    }
    
    
    private func loadWeather(for coord: CLLocationCoordinate2D) async {
        // Check if we already have recent weather data for this location
        if let lastUpdated = lastUpdated,
           let lastCoord = lastCoord,
           lastCoord.latitude == coord.latitude && lastCoord.longitude == coord.longitude,
           Date().timeIntervalSince(lastUpdated) < AppConstants.Network.weatherDataCacheTimeInterval {
            Logger.debug("Using cached weather data for location", category: .weather)
            return
        }
        weatherTask?.cancel()
        weatherTask = Task {
            await viewModel.load(for: coord)
            lastUpdated = Date()
        }
    }
    
    // MARK: - Dynamic Background
    
    private func dynamicBackground(for conditionCode: Int) -> some View {
        ZStack {
            // Base gradient
            LinearGradient(
                colors: backgroundColors(for: conditionCode),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            
            // Animated overlay
            animatedOverlay(for: conditionCode)
        }
        .ignoresSafeArea()
    }
    
    private func backgroundColors(for conditionCode: Int) -> [Color] {
        switch conditionCode {
        case 1000: // Clear sky
            return [Color.blue.opacity(0.8), Color.cyan.opacity(0.6), Color.yellow.opacity(0.4)]
        case 1003, 1006, 1009: // Partly cloudy, cloudy
            return [Color.gray.opacity(0.7), Color.blue.opacity(0.5), Color.white.opacity(0.3)]
        case 1063, 1180, 1183, 1186, 1189, 1192, 1195: // Rain
            return [Color.blue.opacity(0.8), Color.indigo.opacity(0.6), Color.purple.opacity(0.4)]
        case 1066, 1114, 1117, 1210, 1213, 1216, 1219, 1222, 1225: // Snow
            return [Color.cyan.opacity(0.7), Color.blue.opacity(0.5), Color.white.opacity(0.6)]
        case 1087, 1273, 1276: // Thunderstorm
            return [Color.purple.opacity(0.8), Color.indigo.opacity(0.6), Color.blue.opacity(0.4)]
        case 1030, 1135, 1147: // Fog
            return [Color.gray.opacity(0.6), Color.white.opacity(0.4), Color.blue.opacity(0.3)]
        default:
            return [Color.blue.opacity(0.6), Color.cyan.opacity(0.4), Color.white.opacity(0.2)]
        }
    }
    
    private func animatedOverlay(for conditionCode: Int) -> some View {
        Group {
            switch conditionCode {
            case 1000: // Clear sky - sun rays
                SunRaysView()
            case 1003, 1006, 1009: // Clouds
                CloudAnimationView()
            case 1063, 1180, 1183, 1186, 1189, 1192, 1195: // Rain
                RainAnimationView()
            case 1066, 1114, 1117, 1210, 1213, 1216, 1219, 1222, 1225: // Snow
                SnowAnimationView()
            case 1087, 1273, 1276: // Thunderstorm
                LightningView()
            case 1030, 1135, 1147: // Fog
                FogAnimationView()
            default:
                EmptyView()
            }
        }
    }
}

// MARK: - Detail Item Component

struct DetailItem: View {
    let icon: String
    let title: String
    let value: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(color)
            
            Text(title)
                                                            .font(.caption)
                .foregroundColor(.secondary)
            
            Text(value)
                .font(.headline)
                .fontWeight(.semibold)
                .foregroundColor(.primary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .background(
            RoundedRectangle(cornerRadius: 8)
                .fill(.ultraThinMaterial)
        )
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(title): \(value)")
    }
}

//code 1
// import SwiftUI
// import CoreLocation

// struct WeatherView: View {
//     @StateObject private var viewModel = WeatherViewModel()
//     @EnvironmentObject private var locationManager: DebouncedLocationManager
    
//     @State private var lastUpdated: Date?
//     @State private var lastCoord: CLLocationCoordinate2D? = nil
//     @State private var weatherTask: Task<Void, Never>? = nil
//     @State private var selectedDayId: String? = nil
    
//     private let relativeFormatter: RelativeDateTimeFormatter = {
//         let formatter = RelativeDateTimeFormatter()
//         formatter.unitsStyle = .full
//         return formatter
//     }()

//     var body: some View {
//         ScrollView {
//             VStack(spacing: AppConstants.UI.defaultSpacing) {
//                 contentView
//             }
//             .padding()
//         }
//         .refreshable {
//             if let coord = locationManager.lastLocation {
//                 await loadWeather(for: coord)
//             }
//         }
//         .onAppear {
//             locationManager.requestLocation()
//         }
//         .onReceive(locationManager.$lastLocation.compactMap { $0 }) { coord in
//             lastCoord = coord
//             Task { await loadWeather(for: coord) }
//         }
//     }
    
//     // MARK: - Content View
    
//     @ViewBuilder
//     private var contentView: some View {
//         if let error = viewModel.lastError {
//             errorView(error: error, isRetryable: error.isRetryable)
//         } else if let error = locationManager.locationError {
//             errorView(error: error, isRetryable: error.isRetryable)
//         } else if viewModel.isLoading || locationManager.isRequestingLocation {
//             loadingView
//         } else if let weather = viewModel.weather {
//             weatherContentView(weather: weather)
//         } else if locationManager.authorizationStatus == .denied {
//             locationDeniedView
//         } else {
//             waitingForLocationView
//         }
//     }
    
//     // MARK: - Error View
    
//     private func errorView(error: AppError, isRetryable: Bool) -> some View {
//         ErrorView(
//             error: error,
//             onRetry: isRetryable ? {
//                 if let location = locationManager.lastLocation {
//                     Task {
//                         await viewModel.load(for: location)
//                     }
//                 } else {
//                     locationManager.requestLocation()
//                 }
//             } : nil,
//             onDismiss: !isRetryable ? {
//                 if error == viewModel.lastError {
//                     viewModel.lastError = nil
//                 } else {
//                     locationManager.locationError = nil
//                 }
//             } : nil
//         )
//     }
    
//     // MARK: - Loading View
    
//     private var loadingView: some View {
//         VStack(spacing: AppConstants.UI.defaultSpacing) {
//             ProgressView(AppConstants.Text.loadingWeather)
//                 .accessibilityLabel(AppConstants.Text.loadingWeatherData)
//                 .accessibilityAddTraits(.updatesFrequently)
            
//             if locationManager.isRequestingLocation {
//                 Text(AppConstants.Text.gettingLocation)
//                     .font(.caption)
//                     .foregroundColor(.secondary)
//                     .accessibilityLabel("Getting your current location")
//             }
//         }
//         .padding()
//     }
    
//     // MARK: - Weather Content View
    
//     private func weatherContentView(weather: WeatherResponse) -> some View {
//         ScrollView {
//             LazyVStack(spacing: 24) {
//                 headerCard(weather: weather)
//                 todayDetailsCard(weather: weather)
//                 hourlyForecastCard(weather: weather)
//                 dailyForecastCard(weather: weather)
//                 weeklyForecastChart(weather: weather)
//                 lastUpdatedView
//             }
//         }
//     }
    
//     // MARK: - Header Card
    
//     private func headerCard(weather: WeatherResponse) -> some View {
//         VStack(spacing: 16) {
//             locationView(weather: weather)
//             currentWeatherView(weather: weather)
//             currentDetailsView(weather: weather)
//         }
//         .padding(20)
//         .background(
//             RoundedRectangle(cornerRadius: 16)
//                 .fill(.ultraThinMaterial)
//                 .shadow(color: .black.opacity(0.1), radius: 10, x: 0, y: 5)
//         )
//     }
    
//     private func locationView(weather: WeatherResponse) -> some View {
//         VStack(spacing: 4) {
//             Text(weather.location.name)
//                 .font(.title2)
//                 .fontWeight(.semibold)
//                 .foregroundColor(.primary)
            
//             Text(weather.location.country)
//                 .font(.subheadline)
//                 .foregroundColor(.secondary)
//         }
//         .accessibilityLabel("Location: \(weather.location.name), \(weather.location.country)")
//     }
    
//     private func currentWeatherView(weather: WeatherResponse) -> some View {
//         HStack(spacing: 20) {
//             CachedAsyncImage(url: URL(string: "https:\(weather.current.condition.icon)")) { image in
//                 image.resizable().scaledToFit()
//             } placeholder: {
//                 ProgressView()
//                     .scaleEffect(0.8)
//             }
//             .frame(width: 80, height: 80)
            
//             VStack(alignment: .leading, spacing: 4) {
//                 Text("\(Int(weather.current.temp_c))°C")
//                     .font(.largeTitle)
//                     .fontWeight(.bold)
//                     .foregroundColor(.primary)
                
//                 Text(weather.current.condition.text)
//                     .font(.subheadline)
//                     .foregroundColor(.secondary)
//             }
//         }
//         .accessibilityElement(children: .combine)
//         .accessibilityLabel("Current temperature \(Int(weather.current.temp_c)) degrees, \(weather.current.condition.text)")
//     }
    
//     private func currentDetailsView(weather: WeatherResponse) -> some View {
//         HStack(spacing: 20) {
//             VStack(spacing: 4) {
//                 Text("Feels like")
//                     .font(.caption)
//                     .foregroundColor(.secondary)
//                 Text("\(Int(weather.current.feelslike_c))°C")
//                     .font(.headline)
//                     .fontWeight(.semibold)
//             }
            
//             VStack(spacing: 4) {
//                 Text("Humidity")
//                     .font(.caption)
//                     .foregroundColor(.secondary)
//                 Text("\(weather.current.humidity)%")
//                     .font(.headline)
//                     .fontWeight(.semibold)
//             }
            
//             VStack(spacing: 4) {
//                 Text("Wind")
//                     .font(.caption)
//                     .foregroundColor(.secondary)
//                 Text("\(Int(weather.current.wind_kph)) km/h")
//                     .font(.headline)
//                     .fontWeight(.semibold)
//             }
//         }
//         .padding(.top, 8)
//     }
    
//     // MARK: - Today Details Card
    
//     private func todayDetailsCard(weather: WeatherResponse) -> some View {
//         VStack(alignment: .leading, spacing: 16) {
//             Text("Today's Details")
//                 .font(.headline)
//                 .fontWeight(.semibold)
//                 .foregroundColor(.primary)
            
//             LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 2), spacing: 16) {
//                 DetailItem(
//                     icon: "thermometer.low",
//                     title: "Low",
//                     value: "\(formatTemperature(weather.forecast.forecastday.first?.day.mintemp_c ?? 0))°C",
//                     color: .blue
//                 )
                
//                 DetailItem(
//                     icon: "thermometer.high",
//                     title: "High",
//                     value: "\(formatTemperature(weather.forecast.forecastday.first?.day.maxtemp_c ?? 0))°C",
//                     color: .red
//                 )
                
//                 DetailItem(
//                     icon: "sunrise.fill",
//                     title: "Sunrise",
//                     value: weather.forecast.forecastday.first?.astro.sunrise ?? "N/A",
//                     color: .orange
//                 )
                
//                 DetailItem(
//                     icon: "sunset.fill",
//                     title: "Sunset",
//                     value: weather.forecast.forecastday.first?.astro.sunset ?? "N/A",
//                     color: .purple
//                 )
//             }
//         }
//         .padding(20)
//         .background(
//             RoundedRectangle(cornerRadius: 16)
//                 .fill(.ultraThinMaterial)
//                 .shadow(color: .black.opacity(0.1), radius: 10, x: 0, y: 5)
//         )
//     }
    
//     // MARK: - Hourly Forecast Card
    
//     private func hourlyForecastCard(weather: WeatherResponse) -> some View {
//         VStack(alignment: .leading, spacing: 16) {
//             Text("Hourly Forecast")
//                 .font(.headline)
//                 .fontWeight(.semibold)
//                 .foregroundColor(.primary)
            
//             ScrollView(.horizontal, showsIndicators: false) {
//                 LazyHStack(spacing: 16) {
//                     ForEach(weather.forecast.forecastday.first?.hour.prefix(24) ?? []) { hour in
//                         hourlyForecastItem(hour: hour)
//                     }
//                 }
//                 .padding(.horizontal, 4)
//             }
//         }
//         .padding(20)
//         .background(
//             RoundedRectangle(cornerRadius: 16)
//                 .fill(.ultraThinMaterial)
//                 .shadow(color: .black.opacity(0.1), radius: 10, x: 0, y: 5)
//         )
//     }
    
//     private func hourlyForecastItem(hour: Hour) -> some View {
//         VStack(spacing: 6) {
//             Text(hour.hourString)
//                 .font(.caption)
//                 .fontWeight(.medium)
//                 .foregroundColor(.primary)
            
//             CachedAsyncImage(url: URL(string: "https:\(hour.condition.icon)")) { image in
//                 image.resizable().scaledToFit()
//             } placeholder: {
//                 ProgressView()
//                     .scaleEffect(0.8)
//             }
//             .frame(width: 32, height: 32)
            
//             Text("\(Int(hour.temp_c))°")
//                 .font(.caption)
//                 .fontWeight(.semibold)
//                 .foregroundColor(.primary)
            
//             rainChanceView(hour: hour)
//             snowChanceView(hour: hour)
//         }
//         .padding(.horizontal, 8)
//         .padding(.vertical, 6)
//         .background(
//             RoundedRectangle(cornerRadius: 8)
//                 .fill(.ultraThinMaterial)
//         )
//         .accessibilityElement(children: .combine)
//         .accessibilityLabel("\(hour.hourString): \(Int(hour.temp_c)) degrees, \(hour.condition.text)")
//     }
    
//     private func rainChanceView(hour: Hour) -> some View {
//         Group {
//             if let rain = hour.chance_of_rain, rain > 0 {
//                 HStack(spacing: 3) {
//                     Image(systemName: "cloud.rain.fill")
//                         .font(.caption2)
//                     Text("\(rain)%")
//                         .font(.caption2)
//                 }
//                 .foregroundColor(.blue)
//             } else {
//                 HStack(spacing: 3) {
//                     Image(systemName: "cloud.rain.fill")
//                         .font(.caption2)
//                     Text("0%")
//                         .font(.caption2)
//                 }
//                 .foregroundColor(.clear)
//                 .accessibilityHidden(true)
//             }
//         }
//     }
    
//     private func snowChanceView(hour: Hour) -> some View {
//         Group {
//             if let snow = hour.chance_of_snow, snow > 0 {
//                 HStack(spacing: 3) {
//                     Image(systemName: "snowflake")
//                         .font(.caption2)
//                     Text("\(snow)%")
//                         .font(.caption2)
//                 }
//                 .foregroundColor(.cyan)
//             } else {
//                 HStack(spacing: 3) {
//                     Image(systemName: "snowflake")
//                         .font(.caption2)
//                     Text("0%")
//                         .font(.caption2)
//                 }
//                 .foregroundColor(.clear)
//                 .accessibilityHidden(true)
//             }
//         }
//     }
    
//     // MARK: - Daily Forecast Card
    
//     private func dailyForecastCard(weather: WeatherResponse) -> some View {
//         VStack(alignment: .leading, spacing: 16) {
//             Text("\(weather.forecast.forecastday.count)-Day Forecast")
//                 .font(.headline)
//                 .fontWeight(.semibold)
//                 .foregroundColor(.primary)
            
//             LazyVStack(alignment: .leading, spacing: 10) {
//                 ForEach(weather.forecast.forecastday) { day in
//                     dailyForecastItem(day: day)
//                 }
//             }
//         }
//         .padding(20)
//         .background(
//             RoundedRectangle(cornerRadius: 16)
//                 .fill(.ultraThinMaterial)
//                 .shadow(color: .black.opacity(0.1), radius: 10, x: 0, y: 5)
//         )
//     }
    
//     private func dailyForecastItem(day: ForecastDay) -> some View {
//         VStack(spacing: 0) {
//             VStack(spacing: 8) {
//                 HStack(spacing: 16) {
//                     Text(day.weekday)
//                         .font(.subheadline)
//                         .fontWeight(.medium)
//                         .foregroundColor(.primary)
//                         .frame(width: 60, alignment: .leading)
//                         .accessibilityLabel("Day: \(day.weekdayFull)")
                    
//                     CachedAsyncImage(url: URL(string: "https:\(day.day.condition.icon)")) { image in
//                         image.resizable().scaledToFit()
//                     } placeholder: {
//                         ProgressView()
//                             .scaleEffect(0.8)
//                     }
//                     .frame(width: 32, height: 32)
//                     .accessibilityLabel("Weather icon for \(day.weekdayFull)")
                    
//                     HStack(spacing: 8) {
//                         Text("\(formatTemperature(day.day.mintemp_c))° /")
//                             .font(.subheadline)
//                             .fontWeight(.semibold)
//                             .foregroundColor(.primary)
                        
//                         Text("\(formatTemperature(day.day.maxtemp_c))°")
//                             .font(.subheadline)
//                             .fontWeight(.semibold)
//                             .foregroundColor(.primary)
//                     }
//                     .frame(width: 80, alignment: .leading)
                    
//                     Spacer()
                    
//                     HStack(spacing: 8) {
//                         if let rain = day.day.daily_chance_of_rain, rain > 0 {
//                             HStack(spacing: 3) {
//                                 Image(systemName: "cloud.rain.fill")
//                                     .font(.caption2)
//                                 Text("\(rain)%")
//                                     .font(.caption2)
//                             }
//                             .foregroundColor(.blue)
//                         }
                        
//                         if let snow = day.day.daily_chance_of_snow, snow > 0 {
//                             HStack(spacing: 3) {
//                                 Image(systemName: "snowflake")
//                                     .font(.caption2)
//                                 Text("\(snow)%")
//                                     .font(.caption2)
//                             }
//                             .foregroundColor(.cyan)
//                         }
//                     }
                    
//                     Button(action: {
//                         withAnimation(.easeInOut(duration: 0.3)) {
//                             selectedDayId = selectedDayId == day.id ? nil : day.id
//                         }
//                     }) {
//                         Image(systemName: selectedDayId == day.id ? "chevron.up" : "chevron.down")
//                             .font(.caption)
//                             .foregroundColor(.secondary)
//                     }
//                     .accessibilityLabel("\(day.weekdayFull): \(formatTemperature(day.day.mintemp_c)) to \(formatTemperature(day.day.maxtemp_c)) degrees, \(day.day.condition.text)\(rainSnowAccessibilityText(day: day)). Tap to \(selectedDayId == day.id ? "collapse" : "expand") hourly forecast")
//                 }
                
//                 // Condition text on its own line
//                 HStack {
//                     Text(day.day.condition.text)
//                         .font(.caption)
//                         .foregroundColor(.secondary)
//                         .multilineTextAlignment(.leading)
                    
//                     Spacer()
//                 }
//                 .padding(.leading, 76) // Align with the content above (60 + 16)
//             }
//             .padding(.vertical, 4)
            
//             if selectedDayId == day.id {
//                 expandedHourlyForecast(day: day)
//             }
//         }
//     }
    
//     private func expandedHourlyForecast(day: ForecastDay) -> some View {
//         ScrollView(.horizontal, showsIndicators: false) {
//             LazyHStack(spacing: 16) {
//                 ForEach(day.hour) { hour in
//                     hourlyForecastItem(hour: hour)
//                 }
//             }
//             .padding(.horizontal, 4)
//         }
//         .padding(.top, 8)
//     }
    
//     // MARK: - Weekly Forecast Chart
    
//     private func weeklyForecastChart(weather: WeatherResponse) -> some View {
//         VStack(alignment: .leading, spacing: 16) {
//             Text("Temperature Trend")
//                 .font(.headline)
//                 .fontWeight(.semibold)
//                 .foregroundColor(.primary)
            
//             WeeklyForecastChart(forecast: weather.forecast.forecastday)
//         }
//         .padding(20)
//         .background(
//             RoundedRectangle(cornerRadius: 16)
//                 .fill(.ultraThinMaterial)
//                 .shadow(color: .black.opacity(0.1), radius: 10, x: 0, y: 5)
//         )
//     }
    
//     // MARK: - Last Updated View
    
//     private var lastUpdatedView: some View {
//         Group {
//             if let lastUpdated = lastUpdated {
//                 HStack {
//                     Spacer()
//                     Text("Last updated: \(lastUpdated, formatter: relativeFormatter)")
//                         .font(.caption)
//                         .foregroundColor(.secondary)
//                         .accessibilityLabel("Last updated \(lastUpdated, formatter: relativeFormatter)")
//                     Spacer()
//                 }
//                 .padding(.top, 8)
//             }
//         }
//     }
    
//     // MARK: - Location Denied View
    
//     private var locationDeniedView: some View {
//         VStack(spacing: 16) {
//             Image(systemName: "location.slash")
//                 .font(.largeTitle)
//                 .foregroundColor(.red)
            
//             Text("Location Access Required")
//                 .font(.headline)
            
//             Text("Location access is required for weather updates. Please enable location access in Settings.")
//                 .font(.subheadline)
//                 .foregroundColor(.secondary)
//                 .multilineTextAlignment(.center)
            
//             Button("Open Settings") {
//                 if let settingsUrl = URL(string: UIApplication.openSettingsURLString) {
//                     UIApplication.shared.open(settingsUrl)
//                 }
//             }
//             .buttonStyle(.borderedProminent)
//         }
//         .padding()
//         .accessibilityLabel("Location access denied. Please enable it in Settings.")
//         .accessibilityAddTraits(.isStaticText)
//     }
    
//     // MARK: - Waiting for Location View
    
//     private var waitingForLocationView: some View {
//         VStack(spacing: 16) {
//             ProgressView()
//                 .scaleEffect(1.2)
            
//             Text("Getting your location…")
//                 .font(.headline)
            
//             Text("Please allow location access to get weather for your current location.")
//                 .font(.subheadline)
//                 .foregroundColor(.secondary)
//                 .multilineTextAlignment(.center)
//         }
//         .padding()
//         .accessibilityLabel("Waiting for location permission")
//         .accessibilityAddTraits(.isStaticText)
//     }
    
//     // MARK: - Helper Functions
    
//     private func formatTemperature(_ temperature: Double) -> String {
//         let formatter = NumberFormatter()
//         formatter.numberStyle = .decimal
//         formatter.usesGroupingSeparator = false
//         formatter.minimumFractionDigits = 0
//         formatter.maximumFractionDigits = 0
//         formatter.negativePrefix = "−"  // Use proper minus sign
//         return formatter.string(from: NSNumber(value: temperature.rounded())) ?? "\(Int(temperature.rounded()))"
//     }
    
//     private func rainSnowAccessibilityText(day: ForecastDay) -> String {
//         var accessibilityText = ""
        
//         if let rain = day.day.daily_chance_of_rain, rain > 0 {
//             accessibilityText += ", \(rain) percent chance of rain"
//         }
        
//         if let snow = day.day.daily_chance_of_snow, snow > 0 {
//             accessibilityText += ", \(snow) percent chance of snow"
//         }
        
//         return accessibilityText
//     }
    
    
//     private func loadWeather(for coord: CLLocationCoordinate2D) async {
//         // Check if we already have recent weather data for this location
//         if let lastUpdated = lastUpdated,
//            let lastCoord = lastCoord,
//            lastCoord.latitude == coord.latitude && lastCoord.longitude == coord.longitude,
//            Date().timeIntervalSince(lastUpdated) < AppConstants.Network.weatherDataCacheTimeInterval {
//             Logger.debug("Using cached weather data for location", category: .weather)
//             return
//         }
        
//         weatherTask?.cancel()
//         weatherTask = Task {
//             await viewModel.load(for: coord)
//             lastUpdated = Date()
//         }
//     }
// }

// // MARK: - Detail Item Component

// struct DetailItem: View {
//     let icon: String
//     let title: String
//     let value: String
//     let color: Color
    
//     var body: some View {
//         VStack(spacing: 8) {
//             Image(systemName: icon)
//                 .font(.title2)
//                 .foregroundColor(color)
            
//             Text(title)
//                 .font(.caption)
//                 .foregroundColor(.secondary)
            
//             Text(value)
//                 .font(.headline)
//                 .fontWeight(.semibold)
//                 .foregroundColor(.primary)
//         }
//         .frame(maxWidth: .infinity)
//         .padding(.vertical, 12)
//         .background(
//             RoundedRectangle(cornerRadius: 8)
//                 .fill(.ultraThinMaterial)
//         )
//         .accessibilityElement(children: .combine)
//         .accessibilityLabel("\(title): \(value)")
//     }
// }

// MARK: - Animated Weather Icon

struct AnimatedWeatherIcon: View {
    let condition: Int
    @State private var animationOffset: CGFloat = 0
    @State private var rotationAngle: Double = 0
    
    var body: some View {
        ZStack {
            // Background circle
            Circle()
                .fill(.ultraThinMaterial)
                .frame(width: 80, height: 80)
                .shadow(color: .black.opacity(0.1), radius: 10, x: 0, y: 5)
            
            // Animated icon
            Group {
                switch condition {
                case 1000: // Clear sky
                    SunIcon()
                case 1003, 1006, 1009: // Clouds
                    CloudIcon()
                case 1063, 1180, 1183, 1186, 1189, 1192, 1195: // Rain
                    RainIcon()
                case 1066, 1114, 1117, 1210, 1213, 1216, 1219, 1222, 1225: // Snow
                    SnowIcon()
                case 1087, 1273, 1276: // Thunderstorm
                    LightningIcon()
                case 1030, 1135, 1147: // Fog
                    FogIcon()
                default:
                    CloudIcon()
                }
            }
            .font(.system(size: 40))
            .foregroundColor(iconColor)
            .offset(y: animationOffset)
            .rotationEffect(.degrees(rotationAngle))
        }
        .onAppear {
            startAnimation()
        }
    }
    
    private var iconColor: Color {
        switch condition {
        case 1000: return .yellow
        case 1003, 1006, 1009: return .gray
        case 1063, 1180, 1183, 1186, 1189, 1192, 1195: return .blue
        case 1066, 1114, 1117, 1210, 1213, 1216, 1219, 1222, 1225: return .cyan
        case 1087, 1273, 1276: return .purple
        case 1030, 1135, 1147: return .gray
        default: return .blue
        }
    }
    
    private func startAnimation() {
        withAnimation(.easeInOut(duration: 2.0).repeatForever(autoreverses: true)) {
            animationOffset = condition == 1000 ? -5 : 0 // Sun bobs
        }
        
        if condition == 1000 { // Sun rotates
            withAnimation(.linear(duration: 10.0).repeatForever(autoreverses: false)) {
                rotationAngle = 360
            }
        }
    }
}

// MARK: - Weather Icon Components

struct SunIcon: View {
    var body: some View {
        ZStack {
            Image(systemName: "sun.max.fill")
            // Add sun rays
            ForEach(0..<8, id: \.self) { index in
                Rectangle()
                    .fill(Color.yellow)
                    .frame(width: 2, height: 8)
                    .offset(y: -25)
                    .rotationEffect(.degrees(Double(index) * 45))
            }
        }
    }
}

struct CloudIcon: View {
    @State private var cloudOffset: CGFloat = 0
    
    var body: some View {
        HStack(spacing: -5) {
            Image(systemName: "cloud.fill")
            Image(systemName: "cloud.fill")
                .scaleEffect(0.8)
            Image(systemName: "cloud.fill")
                .scaleEffect(0.6)
        }
        .offset(x: cloudOffset)
        .onAppear {
            withAnimation(.easeInOut(duration: 3.0).repeatForever(autoreverses: true)) {
                cloudOffset = 5
            }
        }
    }
}

struct RainIcon: View {
    @State private var rainOffset: CGFloat = 0
    
    var body: some View {
        ZStack {
                                                                Image(systemName: "cloud.rain.fill")
            // Animated rain drops
            ForEach(0..<5, id: \.self) { index in
                Rectangle()
                    .fill(Color.blue)
                    .frame(width: 1, height: 8)
                    .offset(x: CGFloat(index * 3 - 6), y: rainOffset + CGFloat(index * 2))
            }
        }
        .onAppear {
            withAnimation(.linear(duration: 1.0).repeatForever(autoreverses: false)) {
                rainOffset = 15
            }
        }
    }
}

struct SnowIcon: View {
    @State private var snowOffset: CGFloat = 0
    
    var body: some View {
        ZStack {
            Image(systemName: "cloud.snow.fill")
            // Animated snowflakes
            ForEach(0..<6, id: \.self) { index in
                                                                Image(systemName: "snowflake")
                                                            .font(.caption2)
                    .offset(x: CGFloat(index * 4 - 10), y: snowOffset + CGFloat(index * 3))
            }
        }
        .onAppear {
            withAnimation(.linear(duration: 2.0).repeatForever(autoreverses: false)) {
                snowOffset = 20
            }
        }
    }
}

struct LightningIcon: View {
    @State private var flashOpacity: Double = 0
    
    var body: some View {
        ZStack {
            Image(systemName: "cloud.bolt.fill")
            // Flash effect
            Rectangle()
                .fill(Color.yellow)
                .opacity(flashOpacity)
                .frame(width: 60, height: 60)
                .blendMode(.screen)
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 0.5).repeatForever(autoreverses: true)) {
                flashOpacity = 0.3
            }
        }
    }
}

struct FogIcon: View {
    @State private var fogOffset: CGFloat = 0
    
    var body: some View {
        ZStack {
            Image(systemName: "cloud.fog.fill")
            // Animated fog lines
            ForEach(0..<3, id: \.self) { index in
                Rectangle()
                    .fill(Color.white.opacity(0.3))
                    .frame(width: 40, height: 2)
                    .offset(x: fogOffset + CGFloat(index * 10), y: CGFloat(index * 5 - 5))
            }
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 4.0).repeatForever(autoreverses: true)) {
                fogOffset = 10
            }
        }
    }
}

// MARK: - Background Animation Views

struct SunRaysView: View {
    @State private var rotation: Double = 0
    @State private var pulseScale: CGFloat = 1.0
    
    var body: some View {
        ZStack {
            // Main sun rays
            ForEach(0..<16, id: \.self) { index in
                Rectangle()
                    .fill(
                        LinearGradient(
                            colors: [Color.yellow.opacity(0.4), Color.orange.opacity(0.2)],
                            startPoint: .center,
                            endPoint: .trailing
                        )
                    )
                    .frame(width: 3, height: 120)
                    .offset(y: -60)
                    .rotationEffect(.degrees(Double(index) * 22.5 + rotation))
            }
            
            // Secondary rays (shorter)
            ForEach(0..<16, id: \.self) { index in
                Rectangle()
                    .fill(Color.yellow.opacity(0.2))
                    .frame(width: 1, height: 80)
                    .offset(y: -40)
                    .rotationEffect(.degrees(Double(index) * 22.5 + rotation + 11.25))
            }
            
            // Central sun glow
            Circle()
                .fill(
                    RadialGradient(
                        colors: [Color.yellow.opacity(0.3), Color.clear],
                        center: .center,
                        startRadius: 0,
                        endRadius: 50
                    )
                )
                .frame(width: 100, height: 100)
                .scaleEffect(pulseScale)
        }
        .onAppear {
            withAnimation(.linear(duration: 15.0).repeatForever(autoreverses: false)) {
                rotation = 360
            }
            
            withAnimation(.easeInOut(duration: 2.0).repeatForever(autoreverses: true)) {
                pulseScale = 1.2
            }
        }
    }
}

struct CloudAnimationView: View {
    @State private var cloudOffset: CGFloat = -150
    @State private var cloudOffset2: CGFloat = -200
    @State private var cloudOffset3: CGFloat = -100
    
    var body: some View {
        ZStack {
            // First layer of clouds
            HStack(spacing: 80) {
                ForEach(0..<4, id: \.self) { index in
                    VStack {
                        Image(systemName: "cloud.fill")
                            .font(.system(size: 70))
                            .foregroundColor(.white.opacity(0.4))
                            .offset(x: cloudOffset + CGFloat(index * 120))
                        
                        Image(systemName: "cloud.fill")
                            .font(.system(size: 50))
                            .foregroundColor(.white.opacity(0.3))
                            .offset(x: cloudOffset + CGFloat(index * 120) + 30, y: -20)
                    }
                }
            }
            
            // Second layer of clouds (different speed)
            HStack(spacing: 100) {
                ForEach(0..<3, id: \.self) { index in
                    Image(systemName: "cloud.fill")
                        .font(.system(size: 60))
                        .foregroundColor(.white.opacity(0.25))
                        .offset(x: cloudOffset2 + CGFloat(index * 150), y: 20)
                }
            }
            
            // Third layer of smaller clouds
            HStack(spacing: 60) {
                ForEach(0..<5, id: \.self) { index in
                    Image(systemName: "cloud.fill")
                        .font(.system(size: 40))
                        .foregroundColor(.white.opacity(0.2))
                        .offset(x: cloudOffset3 + CGFloat(index * 100), y: -30)
                }
            }
        }
        .onAppear {
            withAnimation(.linear(duration: 25.0).repeatForever(autoreverses: false)) {
                cloudOffset = UIScreen.main.bounds.width + 200
            }
            
            withAnimation(.linear(duration: 35.0).repeatForever(autoreverses: false)) {
                cloudOffset2 = UIScreen.main.bounds.width + 250
            }
            
            withAnimation(.linear(duration: 20.0).repeatForever(autoreverses: false)) {
                cloudOffset3 = UIScreen.main.bounds.width + 150
            }
        }
    }
}

struct RainAnimationView: View {
    @State private var rainOffset: CGFloat = -100
    
    var body: some View {
        ZStack {
            // Multiple layers of rain for more visibility
            VStack(spacing: 15) {
                ForEach(0..<30, id: \.self) { index in
                    Rectangle()
                        .fill(Color.blue.opacity(0.6))
                        .frame(width: 2, height: 25)
                        .offset(x: CGFloat(index * 15 - 225), y: rainOffset)
                }
            }
            
            VStack(spacing: 20) {
                ForEach(0..<25, id: \.self) { index in
                    Rectangle()
                        .fill(Color.cyan.opacity(0.4))
                        .frame(width: 1, height: 30)
                        .offset(x: CGFloat(index * 18 - 225), y: rainOffset + 50)
                }
            }
        }
        .onAppear {
            withAnimation(.linear(duration: 0.8).repeatForever(autoreverses: false)) {
                rainOffset = UIScreen.main.bounds.height + 100
            }
        }
    }
}

struct SnowAnimationView: View {
    @State private var snowOffset: CGFloat = -100
    
    var body: some View {
        ZStack {
            // Multiple layers of snow
            VStack(spacing: 25) {
                ForEach(0..<20, id: \.self) { index in
                    Image(systemName: "snowflake")
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.8))
                        .offset(x: CGFloat(index * 20 - 200), y: snowOffset + CGFloat(index * 15))
                }
            }
            
            VStack(spacing: 35) {
                ForEach(0..<18, id: \.self) { index in
                    Image(systemName: "snowflake")
                        .font(.caption2)
                        .foregroundColor(.white.opacity(0.6))
                        .offset(x: CGFloat(index * 22 - 200), y: snowOffset + CGFloat(index * 20) + 30)
                }
            }
        }
        .onAppear {
            withAnimation(.linear(duration: 3.0).repeatForever(autoreverses: false)) {
                snowOffset = UIScreen.main.bounds.height + 100
            }
        }
    }
}

struct LightningView: View {
    @State private var flashOpacity: Double = 0
    
    var body: some View {
        Rectangle()
            .fill(Color.yellow.opacity(0.1))
            .opacity(flashOpacity)
            .ignoresSafeArea()
            .onAppear {
                withAnimation(.easeInOut(duration: 0.1).repeatForever(autoreverses: true)) {
                    flashOpacity = 0.3
                }
            }
    }
}

struct FogAnimationView: View {
    @State private var fogOffset: CGFloat = -100
    
    var body: some View {
        HStack(spacing: 40) {
            ForEach(0..<5, id: \.self) { index in
                Rectangle()
                    .fill(Color.white.opacity(0.2))
                    .frame(width: 80, height: 20)
                    .offset(x: fogOffset + CGFloat(index * 80))
            }
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 8.0).repeatForever(autoreverses: true)) {
                fogOffset = UIScreen.main.bounds.width + 100
            }
        }
    }
}

#Preview {
    WeatherView()
        .environmentObject(DebouncedLocationManager())
}