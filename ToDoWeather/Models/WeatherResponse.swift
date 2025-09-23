//
//  WeatherResponse.swift
//  ToDoWeather
//
//  Created by Shaista Naran Kara on 2025/08/25.
//

//import Foundation

//struct WeatherResponse: Codable {
//    let location: Location
//    let current: Current
//    let forecast: Forecast
//}
//
//struct Location: Codable {
//    let name: String
//    let country: String
//}
//
//struct Current: Codable {
//    let temp_c: Double
//    let condition: Condition
//}
//
//struct Condition: Codable {
//    let text: String
//    let icon: String
//}
//
//struct Forecast: Codable {
//    let forecastday: [ForecastDay]
//}
//
////struct ForecastDay: Codable, Identifiable {
////    var id: String { date }
////    let date: String
////    let day: Day
////}
//
////Showing weekdays in your WeeklyForecastChart without changing the API parsing.
//struct ForecastDay: Codable, Identifiable {
//    let date: String
//    let day: Day
//    let astro: Astro
//    
//    var id: String { date } // keep as String for now
//    var dateValue: Date? {
//        let formatter = DateFormatter()
//        formatter.dateFormat = "yyyy-MM-dd"
//        return formatter.date(from: date)
//    }
//    
//    var weekday: String {
//        guard let dateValue = dateValue else { return "" }
//        let formatter = DateFormatter()
//        formatter.dateFormat = "E" // Mon, Tue, etc.
//        return formatter.string(from: dateValue)
//    }
//}
//
//struct Day: Codable {
//    let maxtemp_c: Double
//    let mintemp_c: Double
//    let condition: Condition
//}
//
//struct Astro: Codable {
//    let sunrise: String
//    let sunset: String
//}


//added hourly temp
//import Foundation
//
//struct WeatherResponse: Codable {
//    let location: Location
//    let current: Current
//    let forecast: Forecast
//}
//
//struct Location: Codable {
//    let name: String
//    let country: String
//}
//
//struct Current: Codable {
//    let temp_c: Double
//    let condition: Condition
//}
//
//struct Condition: Codable {
//    let text: String
//    let icon: String
//}
//
//struct Forecast: Codable {
//    let forecastday: [ForecastDay]
//}
//
//// Forecast day with daily, astro, and hourly info
//struct ForecastDay: Codable, Identifiable {
//    let date: String
//    let day: Day
//    let astro: Astro
//    let hour: [Hour]
//    
//    var id: String { date }
//    
//    var dateValue: Date? {
//        let formatter = DateFormatter()
//        formatter.dateFormat = "yyyy-MM-dd"
//        return formatter.date(from: date)
//    }
//    
//    var weekday: String {
//        guard let dateValue = dateValue else { return "" }
//        let formatter = DateFormatter()
//        formatter.dateFormat = "E" // Mon, Tue, etc.
//        return formatter.string(from: dateValue)
//    }
//}
//
//struct Day: Codable {
//    let maxtemp_c: Double
//    let mintemp_c: Double
//    let condition: Condition
//    let daily_chance_of_rain: Int?
//    let daily_chance_of_snow: Int?
//}
//
//struct Astro: Codable {
//    let sunrise: String
//    let sunset: String
//}
//
//// Hourly forecast
//struct Hour: Codable, Identifiable {
//    let time: String
//    let temp_c: Double
//    let condition: Condition
//    let chance_of_rain: Int?
//    let chance_of_snow: Int?
//    
//    var id: String { time }
//    
//    var timeValue: Date? {
//        let formatter = DateFormatter()
//        formatter.dateFormat = "yyyy-MM-dd HH:mm"
//        return formatter.date(from: time)
//    }
//    
//    var hourString: String {
//        guard let timeValue = timeValue else { return "" }
//        let formatter = DateFormatter()
//        formatter.dateFormat = "ha" // e.g., 1PM
//        return formatter.string(from: timeValue)
//    }
//}




//added hourly to days
import Foundation

struct WeatherResponse: Codable {
    let location: Location
    let current: Current
    let forecast: Forecast
}

struct Location: Codable {
    let name: String
    let country: String
}

struct Current: Codable {
    let temp_c: Double
    let feelslike_c: Double
    let humidity: Int
    let wind_kph: Double
    let vis_km: Double
    let uv: Double
    let condition: Condition
}

struct Condition: Codable {
    let text: String
    let icon: String
    let code: Int
}

struct Forecast: Codable {
    let forecastday: [ForecastDay]
}

// Forecast day with daily, astro, and hourly info
struct ForecastDay: Codable, Identifiable {
    let date: String
    let day: Day
    let astro: Astro
    let hour: [Hour]
    
    var id: String { date }
    
    /// Convert API date string ("yyyy-MM-dd") to `Date`
    var dateValue: Date? {
        Self.dateFormatter.date(from: date)
    }
    
    /// Display weekday (e.g., Mon, Tue)
    var weekday: String {
        guard let dateValue else { return "" }
        return Self.weekdayFormatter.string(from: dateValue)
    }
    
    /// Full weekday name for accessibility (e.g., Monday, Tuesday)
    var weekdayFull: String {
        guard let dateValue else { return "" }
        return Self.weekdayFormatterFull.string(from: dateValue)
    }
    
    // Static formatters (avoid re-creating formatters for performance)
    private static let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        formatter.locale = .current
        return formatter
    }()
    
    private static let weekdayFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = AppConstants.DateFormatting.weekdayFormat
        formatter.locale = .current
        return formatter
    }()
    
    private static let weekdayFormatterFull: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = AppConstants.DateFormatting.weekdayFormatFull
        formatter.locale = .current
        return formatter
    }()
}

struct Day: Codable {
    let maxtemp_c: Double
    let mintemp_c: Double
    let condition: Condition
    let daily_chance_of_rain: Int?
    let daily_chance_of_snow: Int?
}

struct Astro: Codable {
    let sunrise: String
    let sunset: String
}

// Hourly forecast
struct Hour: Codable, Identifiable {
    let time: String
    let temp_c: Double
    let condition: Condition
    let chance_of_rain: Int?
    let chance_of_snow: Int?
    
    var id: String { time }
    
    /// Convert API time string ("yyyy-MM-dd HH:mm") to `Date`
    var timeValue: Date? {
        Self.timeFormatter.date(from: time)
    }
    
    /// Hour-only string (e.g., 1PM)
    var hourString: String {
        guard let timeValue else { return "" }
        return Self.hourFormatter.string(from: timeValue)
    }
    
    // Static formatters
    private static let timeFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd HH:mm"
        formatter.locale = .current
        return formatter
    }()
    
    private static let hourFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "ha"
        formatter.locale = .current
        return formatter
    }()
}

