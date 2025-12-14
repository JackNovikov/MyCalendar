//
//  DiagramDataModel.swift
//  MyCalendar
//
//  Created by Jack Novikov on 14.12.25.
//

import Foundation

struct DiagramDataModel: Codable {
    let description: String
    let data: [DiagramDataPoint]
    let states: [String]
}

struct DiagramDataPoint: Identifiable, Codable {
    let timeNumeric: Int
    let heartRate: Int
    let speedKmh: Double
    let distanceMeters: Int
    let steps: Int
    let elevation: Double
    let latitude: Double
    let longitude: Double
    let temperatureCelsius: Double
    let currentLayer: Int
    let currentSubLayer: Int
    let currentTimestamp: String
    
    var id: Int { timeNumeric }
    
    var timestamp: Date? {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "ru_RU")
        formatter.dateFormat = "yyyy-MM-dd HH:mm:ss"
        return formatter.date(from: currentTimestamp)
    }

    var formattedTimestamp: String {
        guard let date = timestamp else { return currentTimestamp }
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "ru_RU")
        formatter.dateStyle = .none
        formatter.timeStyle = .short
        return formatter.string(from: date)
    }
    
    var formattedSpeed: String {
        String(format: "%.1f км/ч", speedKmh)
    }

    var formattedDistance: String {
        if distanceMeters >= 1000 {
            return String(format: "%.2f км", Double(distanceMeters) / 1000.0)
        } else {
            return String(format: "%d м", distanceMeters)
        }
    }
    
    var formattedElevation: String {
        String(format: "%.1f м", elevation)
    }

    var formattedTemperature: String {
        String(format: "%.1f°C", temperatureCelsius)
    }

    var formattedHeartRate: String {
        "\(heartRate) уд/мин"
    }

    var formattedSteps: String {
        "\(steps) шагов"
    }

    var coordinate: (latitude: Double, longitude: Double) {
        (latitude, longitude)
    }
    
    enum CodingKeys: String, CodingKey {
        case timeNumeric = "time_numeric"
        case heartRate
        case speedKmh = "speed_kmh"
        case distanceMeters
        case steps
        case elevation
        case latitude
        case longitude
        case temperatureCelsius
        case currentLayer
        case currentSubLayer
        case currentTimestamp
    }
}
