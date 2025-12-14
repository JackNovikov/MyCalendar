//
//  WorkoutEndpoints.swift
//  MyCalendar
//
//  Created by Jack Novikov on 14.12.25.
//

import Foundation

enum WorkoutEndpoint: APIEndpoint {
    case listWorkouts(email: String, lastDate: String)
    case workoutMetadata(workoutId: String, email: String)
    case diagramData(workoutId: String, email: String)

    var baseURL: URL {
        return URL(string: "https://api.my_calendar.com")!
    }

    var path: String {
        switch self {
        case .listWorkouts:
            return "/list_workouts"
        case .workoutMetadata:
            return "/metadata"
        case .diagramData:
            return "/get_diagram_data"
        }
    }

    var method: HTTPMethod {
        return .get
    }

    var queryParameters: [String: String]? {
        switch self {
        case .listWorkouts(let email, let lastDate):
            return ["email": email, "lastDate": lastDate]
        case .workoutMetadata(let workoutId, let email):
            return ["workoutId": workoutId, "email": email]
        case .diagramData(let workoutId, let email):
            return ["workoutId": workoutId, "email": email]
        }
    }
}
