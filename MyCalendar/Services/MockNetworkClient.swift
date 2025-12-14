//
//  MockNetworkClient.swift
//  MyCalendar
//
//  Created by Jack Novikov on 14.12.25.
//

import Foundation

class MockNetworkClient: NetworkClientProtocol {
    private let decoder: JSONDecoder

    init() {
        self.decoder = JSONDecoder()
        self.decoder.dateDecodingStrategy = .iso8601
    }

    func request<T: Decodable>(_ endpoint: APIEndpoint) async throws -> T {
        // Imitating 2 sec network request delay
        try await Task.sleep(nanoseconds: 2_000_000_000)

        let filename: String
        print("MockNetworkClient: Processing request for endpoint")
        switch endpoint {
        case is WorkoutEndpoint:
            if let workoutEndpoint = endpoint as? WorkoutEndpoint {
                switch workoutEndpoint {
                case .listWorkouts:
                    filename = "list_workouts"
                case .workoutMetadata:
                    filename = "metadata"
                case .diagramData:
                    filename = "diagram_data"
                }
            } else {
                filename = "list_workouts"
            }
        default:
            filename = "list_workouts"
        }

        print("MockNetworkClient: Loading file \(filename).json")

        // Download data from JSON file
        let fileManager = FileManager.default
        var url: URL?
        
        let path = Bundle.main.bundlePath + "/\(filename).json"
        if fileManager.fileExists(atPath: path) {
            url = URL(fileURLWithPath: path)
        }

        guard let finalUrl = url else {
            throw NetworkError.invalidURL
        }

        do {
            let data = try Data(contentsOf: finalUrl)
            let decoded = try decoder.decode(T.self, from: data)
            print("MockNetworkClient: Successfully decoded \(filename).json")
            return decoded
        } catch {
            print("MockNetworkClient: Failed to decode \(filename).json: \(error)")
            throw NetworkError.decodingFailed(error)
        }
    }
}
