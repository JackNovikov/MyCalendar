//
//  WorkoutServiceTests.swift
//  MyCalendarTests
//
//  Created by Jack Novikov on 15.12.25.
//

import XCTest
@testable import MyCalendar

final class WorkoutServiceTests: XCTestCase {
    var sut: WorkoutService!
    var mockNetworkClient: MockNetworkClientForTests!
    
    override func setUp() {
        super.setUp()
        mockNetworkClient = MockNetworkClientForTests()
        sut = WorkoutService(networkClient: mockNetworkClient)
    }
    
    override func tearDown() {
        sut = nil
        mockNetworkClient = nil
        super.tearDown()
    }
    
    // MARK: - Fetch Workouts Tests
    
    func testFetchWorkoutsSuccess() async throws {
        let workout1 = createWorkout(key: "1", date: Date())
        let workout2 = createWorkout(key: "2", date: Date())
        let response = ListWorkoutsResponse(description: "Success", data: [workout1, workout2])
        mockNetworkClient.responseToReturn = response
        
        let workouts = try await sut.fetchWorkouts(email: "test@test.com", lastDate: "2020-01-01")
        
        XCTAssertEqual(workouts.count, 2)
        XCTAssertEqual(workouts[0].workoutKey, "1")
        XCTAssertEqual(workouts[1].workoutKey, "2")
    }
    
    func testFetchWorkoutsFailure() async {
        let testError = NetworkError.requestFailed(NSError(domain: "Test", code: 500, userInfo: nil))
        mockNetworkClient.errorToThrow = testError
        
        do {
            _ = try await sut.fetchWorkouts(email: "test@test.com", lastDate: "2020-01-01")
            XCTFail("Should have thrown an error")
        } catch {
            XCTAssertNotNil(error)
        }
    }
    
    // MARK: - Fetch Workout Detail Tests
    
    func testFetchWorkoutDetailSuccess() async throws {
        let detail = createWorkoutDetail(key: "test-key")
        let response = MetadataResponse(description: "Success", workouts: ["test-key": detail])
        mockNetworkClient.responseToReturn = response
        
        let result = try await sut.fetchWorkoutDetail(workoutId: "test-key", email: "test@test.com")
        
        XCTAssertNotNil(result)
        XCTAssertEqual(result?.workoutKey, "test-key")
    }
    
    func testFetchWorkoutDetailNotFound() async throws {
        let response = MetadataResponse(description: "Success", workouts: [:])
        mockNetworkClient.responseToReturn = response
        
        let result = try await sut.fetchWorkoutDetail(workoutId: "non-existent", email: "test@test.com")
        
        XCTAssertNil(result)
    }
    
    // MARK: - Fetch Diagram Data Tests
    
    func testFetchDiagramDataSuccess() async throws {
        let diagramData = createDiagramData()
        let response = DiagramDataResponse(description: "Success", workouts: ["test-key": diagramData])
        mockNetworkClient.responseToReturn = response
        
        let result = try await sut.fetchDiagramData(workoutId: "test-key", email: "test@test.com")
        
        XCTAssertNotNil(result)
        XCTAssertEqual(result?.data.count, 1)
    }
    
    // MARK: - Helper Methods
    
    private func createWorkout(key: String, date: Date) -> WorkoutModel {
        let formatter = DateFormatter.ruTimestamp
        return WorkoutModel(
            workoutKey: key,
            workoutActivityType: "Walking/Running",
            workoutStartDate: formatter.string(from: date)
        )
    }
    
    private func createWorkoutDetail(key: String) -> WorkoutDetailsModel {
        let formatter = DateFormatter.ruTimestamp
        return WorkoutDetailsModel(
            workoutKey: key,
            workoutActivityType: "Walking/Running",
            workoutStartDate: formatter.string(from: Date()),
            distance: "5000",
            duration: "3600",
            maxLayer: 2,
            maxSubLayer: 3,
            avgHumidity: "60",
            avgTemp: "20",
            comment: nil,
            photoBefore: nil,
            photoAfter: nil,
            heartRateGraph: nil,
            activityGraph: nil,
            map: nil
        )
    }
    
    private func createDiagramData() -> DiagramDataModel {
        let formatter = DateFormatter.ruTimestamp
        let point = DiagramDataPoint(
            timeNumeric: 0,
            heartRate: 120,
            speedKmh: 10.5,
            distanceMeters: 1000,
            steps: 1500,
            elevation: 50.0,
            latitude: 55.7558,
            longitude: 37.6173,
            temperatureCelsius: 20.0,
            currentLayer: 1,
            currentSubLayer: 1,
            currentTimestamp: formatter.string(from: Date())
        )
        
        return DiagramDataModel(
            description: "Test",
            data: [point],
            states: []
        )
    }
}

// MARK: - Mock Network Client for Tests

class MockNetworkClientForTests: NetworkClientProtocol {
    var responseToReturn: Any?
    var errorToThrow: Error?
    
    func request<T: Decodable>(_ endpoint: APIEndpoint) async throws -> T {
        if let error = errorToThrow {
            throw error
        }
        
        guard let response = responseToReturn as? T else {
            throw NetworkError.decodingFailed(NSError(domain: "Test", code: 0, userInfo: nil))
        }
        
        return response
    }
}

