//
//  MockWorkoutService.swift
//  MyCalendarTests
//
//  Created by Jack Novikov on 15.12.25.
//

import Foundation
@testable import MyCalendar

class MockWorkoutService: WorkoutServiceProtocol {
    var workoutsToReturn: [WorkoutModel] = []
    var workoutDetailToReturn: WorkoutDetailsModel?
    var diagramDataToReturn: DiagramDataModel?
    var errorToThrow: Error?
    
    var fetchWorkoutsCallCount = 0
    var fetchWorkoutDetailCallCount = 0
    var fetchDiagramDataCallCount = 0
    
    func fetchWorkouts(email: String, lastDate: String) async throws -> [WorkoutModel] {
        fetchWorkoutsCallCount += 1
        if let error = errorToThrow {
            throw error
        }
        return workoutsToReturn
    }
    
    func fetchWorkoutDetail(workoutId: String, email: String) async throws -> WorkoutDetailsModel? {
        fetchWorkoutDetailCallCount += 1
        if let error = errorToThrow {
            throw error
        }
        return workoutDetailToReturn
    }
    
    func fetchDiagramData(workoutId: String, email: String) async throws -> DiagramDataModel? {
        fetchDiagramDataCallCount += 1
        if let error = errorToThrow {
            throw error
        }
        return diagramDataToReturn
    }
}

