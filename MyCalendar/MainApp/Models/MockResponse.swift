//
//  MockResponse.swift
//  MyCalendar
//
//  Created by Jack Novikov on 14.12.25.
//

import Foundation

struct ListWorkoutsResponse: Codable {
    let description: String
    let data: [WorkoutModel]
}

struct MetadataResponse: Codable {
    let description: String
    let workouts: [String: WorkoutDetailsModel]
}

struct DiagramDataResponse: Codable {
    let description: String
    let workouts: [String: DiagramDataModel]
}


