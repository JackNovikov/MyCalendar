//
//  WorkoutDetailsModel.swift
//  MyCalendar
//
//  Created by Jack Novikov on 14.12.25.
//

import Foundation

struct WorkoutDetailsModel: Codable {
    let workoutKey: String
    let workoutActivityType: String
    let workoutStartDate: String
    let distance: String
    let duration: String
    let maxLayer: Int
    let maxSubLayer: Int
    let avgHumidity: String
    let avgTemp: String
    let comment: String?
    let photoBefore: String?
    let photoAfter: String?
    let heartRateGraph: String?
    let activityGraph: String?
    let map: String?
    
    var distanceInMeters: Double {
        Double(distance) ?? 0.0
    }
    
    var durationInSeconds: Double {
        Double(duration) ?? 0.0
    }
    
    var startDate: Date? {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "ru_RU")
        formatter.dateFormat = "yyy-MM-dd HH:mm:ss"
        return formatter.date(from: workoutStartDate)
    }
    
    var formattedDate: String {
        guard let date = startDate else { return workoutStartDate }
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "ru_RU")
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return formatter.string(from: date)
    }
    
    var formattedDistance: String {
        if distanceInMeters >= 1000 {
            return String(format: "%.1f км", distanceInMeters / 1000)
        } else {
            return String(format: "%.0f м", distanceInMeters)
        }
    }
    
    var formattedDuration: String {
        let hours = Int(durationInSeconds) / 3600
        let minutes = (Int(durationInSeconds) % 3600) / 60
        let seconds = Int(durationInSeconds) % 60

        if hours > 0 {
            return String(format: "%d:%02d:%02d", hours, minutes, seconds)
        } else {
            return String(format: "%d:%02d", minutes, seconds)
        }
    }
    
    var formattedTemperature: String {
        if let temp = Double(avgTemp) {
            return String(format: "%.1f°C", temp)
        }
        return avgTemp
    }
    
    var formattedHumidity: String {
        if let humidity = Double(avgHumidity) {
            return String(format: "%.0f%%", humidity)
        }
        return avgHumidity
    }

    var activityType: ActivityType {
        ActivityType(rawValue: workoutActivityType) ?? .unknown
    }
    
    enum CodingKeys: String, CodingKey {
        case workoutKey
        case workoutActivityType
        case workoutStartDate
        case distance
        case duration
        case maxLayer
        case maxSubLayer
        case avgHumidity = "avg_humidity"
        case avgTemp = "avg_temp"
        case comment
        case photoBefore
        case photoAfter
        case heartRateGraph
        case activityGraph
        case map
    }
}
