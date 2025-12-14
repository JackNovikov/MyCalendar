//
//  WorkoutService.swift
//  MyCalendar
//
//  Created by Jack Novikov on 14.12.25.
//

import Foundation

protocol WorkoutServiceProtocol {
    func fetchWorkouts(email: String, lastDate: String) async throws -> [WorkoutModel]
    func fetchWorkoutDetail(workoutId: String, email: String) async throws -> WorkoutDetailsModel?
    func fetchDiagramData(workoutId: String, email: String) async throws -> DiagramDataModel?
}

class WorkoutService: WorkoutServiceProtocol {
    private let networkClient: NetworkClientProtocol

    init(networkClient: NetworkClientProtocol = MockNetworkClient()) {
        self.networkClient = networkClient
    }

    func fetchWorkouts(email: String, lastDate: String) async throws -> [WorkoutModel] {
        let endpoint = WorkoutEndpoint.listWorkouts(email: email, lastDate: lastDate)
        let response: ListWorkoutsResponse = try await networkClient.request(endpoint)
        return response.data
    }

    func fetchWorkoutDetail(workoutId: String, email: String) async throws -> WorkoutDetailsModel? {
        let endpoint = WorkoutEndpoint.workoutMetadata(workoutId: workoutId, email: email)
        let response: MetadataResponse = try await networkClient.request(endpoint)
        return response.workouts[workoutId]
    }

    func fetchDiagramData(workoutId: String, email: String) async throws -> DiagramDataModel? {
        let endpoint = WorkoutEndpoint.diagramData(workoutId: workoutId, email: email)
        let response: DiagramDataResponse = try await networkClient.request(endpoint)
        return response.workouts[workoutId]
    }
}
