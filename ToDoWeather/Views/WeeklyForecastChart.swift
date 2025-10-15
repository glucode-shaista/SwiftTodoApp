//
//  WeeklyForecastChart.swift
//  ToDoWeather
//
//  Created by Shaista Naran Kara on 2025/08/25.
//

//import SwiftUI
//import Charts
//
//struct WeeklyForecastChart: View {
//    let forecast: [ForecastDay]
//    
//    var body: some View {
//        VStack(alignment: .leading) {
//            Text(String(localized: "weekly_forecast"))
//                .font(.headline)
//                .padding(.bottom, 8)
//            
//            Chart(forecast) { day in
//                LineMark(
//                    x: .value("Day", day.date),
//                    y: .value("Max Temp", day.day.maxtemp_c)
//                )
//                .foregroundStyle(.red)
//                .symbol(Circle())
//                
//                LineMark(
//                    x: .value("Day", day.date),
//                    y: .value("Min Temp", day.day.mintemp_c)
//                )
//                .foregroundStyle(.blue)
//                .symbol(Circle())
//            }
//            .frame(height: 200)
//        }
//        .padding()
//    }
//}

//import SwiftUI
//import Charts
//
//struct WeeklyForecastChart: View {
//    let forecast: [ForecastDay]
//    
//    private func dayLabel(from dateString: String) -> String {
//        let formatter = DateFormatter()
//        formatter.dateFormat = "yyyy-MM-dd"
//        if let date = formatter.date(from: dateString) {
//            let weekdayFormatter = DateFormatter()
//            weekdayFormatter.dateFormat = "E" // Mon, Tue, etc.
//            return weekdayFormatter.string(from: date)
//        }
//        return dateString
//    }
//    
//    var body: some View {
//        VStack(alignment: .leading) {
//            Text(String(localized: "weekly_forecast"))
//                .font(.headline)
//                .padding(.bottom, 8)
//            
//            Chart {
//                ForEach(forecast) { day in
//                    LineMark(
//                        x: .value("Day", dayLabel(from: day.date)),
//                        y: .value("Max Temp", day.day.maxtemp_c)
//                    )
//                    .foregroundStyle(.red)
//                    .symbol(Circle())
//                    .interpolationMethod(.catmullRom)
//                    
//                    LineMark(
//                        x: .value("Day", dayLabel(from: day.date)),
//                        y: .value("Min Temp", day.day.mintemp_c)
//                    )
//                    .foregroundStyle(.blue)
//                    .symbol(Circle())
//                    .interpolationMethod(.catmullRom)
//                }
//            }
//            .chartLegend(position: .bottom)
//            .frame(height: 200)
//        }
//        .padding()
//    }
//}

//
import SwiftUI
import Charts

struct WeeklyForecastChart: View {
    let forecast: [ForecastDay]
    
    private func dayLabel(from dateString: String) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        if let date = formatter.date(from: dateString) {
            let weekdayFormatter = DateFormatter()
            weekdayFormatter.dateFormat = AppConstants.DateFormatting.weekdayFormat
            return weekdayFormatter.string(from: date)
        }
        return dateString
    }
    
    private func dayLabelFull(from dateString: String) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        if let date = formatter.date(from: dateString) {
            let weekdayFormatter = DateFormatter()
            weekdayFormatter.dateFormat = AppConstants.DateFormatting.weekdayFormatFull
            return weekdayFormatter.string(from: date)
        }
        return dateString
    }
    
    var body: some View {
        VStack(alignment: .leading) {
            headerView
            chartView
        }
        .padding()
    }
    
    // MARK: - Header View
    private var headerView: some View {
        Text(String(localized: "weekly_forecast"))
            .font(.headline)
            .padding(.bottom, 8)
            .accessibilityAddTraits(.isHeader)
    }
    
    // MARK: - Chart View
    private var chartView: some View {
        Chart {
            ForEach(forecast) { day in
                maxTempLine(for: day)
                minTempLine(for: day)
                
                // Max temp points
                PointMark(
                    x: .value("Day", dayLabel(from: day.date)),
                    y: .value("Max Temp", day.day.maxtemp_c)
                )
                .foregroundStyle(Color.red)
                .symbol(Circle())
                .symbolSize(8)
                
                // Min temp points
                PointMark(
                    x: .value("Day", dayLabel(from: day.date)),
                    y: .value("Min Temp", day.day.mintemp_c)
                )
                .foregroundStyle(Color.blue)
                .symbol(Circle())
                .symbolSize(8)
            }
        }
        .chartXAxis {
            xAxisView
        }
        .chartYAxis {
            yAxisView
        }
        .chartLegend(position: .bottom, alignment: .center) {
            legendView
        }
        .frame(height: 220)
        .padding(.horizontal, 8)
        .padding(.bottom, 10)
        .accessibilityLabel("Weekly temperature forecast chart")
        .accessibilityHint("Shows maximum and minimum temperatures for the next 7 days")
    }
    
    // MARK: - Max Temperature Line
    private func maxTempLine(for day: ForecastDay) -> some ChartContent {
        LineMark(
            x: .value("Day", dayLabel(from: day.date)),
            y: .value("Max Temp", day.day.maxtemp_c)
        )
        .foregroundStyle(Color.gray)
        .symbol(Circle())
        .symbolSize(100)
        .interpolationMethod(.catmullRom)
        .lineStyle(StrokeStyle(lineWidth: 3))
        .accessibilityLabel("\(dayLabelFull(from: day.date)): Maximum temperature \(formatTemperature(day.day.maxtemp_c)) degrees")
    }
    
    // MARK: - Min Temperature Line
    private func minTempLine(for day: ForecastDay) -> some ChartContent {
        LineMark(
            x: .value("Day", dayLabel(from: day.date)),
            y: .value("Min Temp", day.day.mintemp_c)
        )
        .foregroundStyle(Color.gray)
        .symbol(Circle())
        .symbolSize(100)
        .interpolationMethod(.catmullRom)
        .lineStyle(StrokeStyle(lineWidth: 3))
        .accessibilityLabel("\(dayLabelFull(from: day.date)): Minimum temperature \(formatTemperature(day.day.mintemp_c)) degrees")
    }
    
    // MARK: - X Axis View
    private var xAxisView: some AxisContent {
        AxisMarks(values: .automatic(desiredCount: forecast.count)) { value in
            AxisValueLabel {
                if let dayString = value.as(String.self) {
                    Text(dayString)
                        .font(.caption)
                }
            }
        }
    }
    
    // MARK: - Y Axis View
    private var yAxisView: some AxisContent {
        AxisMarks(position: .leading) { value in
            AxisValueLabel {
                if let temp = value.as(Double.self) {
                    Text("\(Int(temp))°")
                        .font(.caption)
                }
            }
        }
    }
    
    // MARK: - Legend View
    private var legendView: some View {
        HStack {
            HStack(spacing: 4) {
                Circle()
                    .fill(Color.red)
                    .frame(width: 8, height: 8)
                Text(String(localized: "max_temp"))
                    .font(.caption)
            }
            .accessibilityLabel("Maximum temperature")
            
            HStack(spacing: 4) {
                Circle()
                    .fill(Color.blue)
                    .frame(width: 8, height: 8)
                Text(String(localized: "min_temp"))
                    .font(.caption)
            }
            .accessibilityLabel("Minimum temperature")
        }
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
}

