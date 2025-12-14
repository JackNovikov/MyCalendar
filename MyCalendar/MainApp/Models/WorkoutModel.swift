//
//  WorkoutModel.swift
//  MyCalendar
//
//  Created by Jack Novikov on 14.12.25.
//

import Foundation
import SwiftUI

struct WorkoutModel: Identifiable, Codable, Hashable {
    let workoutKey: String
    let workoutActivityType: String
    let workoutStartDate: String
    
    var id: String { workoutKey }
    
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
    
    var activityType: ActivityType {
        ActivityType(rawValue: workoutActivityType) ?? .unknown
    }
}

enum ActivityType: String, Codable, CaseIterable {
    case walkingRunning = "Walking/Running"
    case yoga = "Yoga"
    case water = "Water"
    case cycling = "Cycling"
    case strength = "Strength"
    case unknown = "unknown"
    
    var displayName: String {
        switch self {
        case .walkingRunning: return "Ходьба/Бег"
        case .yoga: return "Йога"
        case .water: return "Вода"
        case .cycling: return "Велоспорт"
        case .strength: return "Силовая тренировка"
        case .unknown: return "Другая тренировка"
        }
    }
    
    var iconName: String {
        switch self {
        case .walkingRunning: return "figure.walk"
        case .yoga: return "figure.mind.and.body"
        case .water: return "drop.fill"
        case .cycling: return "bicycle"
        case .strength: return "figure.strengthtraining.traditional"
        case .unknown: return "questionmark.circle"
        }
    }
    
    var color: Color {
        switch self {
        case .walkingRunning:
            return .green
        case .yoga:
            return .purple
        case .water:
            return .blue
        case .cycling:
            return .orange
        case .strength:
            return .red
        case .unknown:
            return .gray
        }
    }
}
