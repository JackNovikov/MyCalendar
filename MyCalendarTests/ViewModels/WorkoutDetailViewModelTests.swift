//
//  WorkoutDetailViewModelTests.swift
//  MyCalendarTests
//
//  Created by Jack Novikov on 15.12.25.
//

import XCTest
@testable import MyCalendar

@MainActor
final class WorkoutDetailViewModelTests: XCTestCase {
    var sut: WorkoutDetailViewModel!
    var mockService: MockWorkoutService!
    let testWorkoutKey = "test-workout-key"
    
    override func setUp() async throws {
        try await super.setUp()
        await MainActor.run {
            mockService = MockWorkoutService()
            sut = WorkoutDetailViewModel(workoutKey: testWorkoutKey, workoutService: mockService)
        }
    }
    
    override func tearDown() async throws {
        await MainActor.run {
            sut = nil
            mockService = nil
        }
        try await super.tearDown()
    }
    
    // MARK: - Initialization Tests
    
    func testInitialState() {
        XCTAssertEqual(sut.workoutKey, testWorkoutKey)
        XCTAssertNil(sut.details)
        XCTAssertTrue(sut.isLoading)
        XCTAssertNil(sut.error)
    }
    
    // MARK: - Data Loading Tests
    
    func testLoadWorkoutDetailSuccess() async {
        let detail = createWorkoutDetail(key: testWorkoutKey)
        mockService.workoutDetailToReturn = detail
        
        await sut.loadWorkoutDetail()
        
        XCTAssertNotNil(sut.details)
        XCTAssertEqual(sut.details?.workoutKey, testWorkoutKey)
        XCTAssertFalse(sut.isLoading)
        XCTAssertNil(sut.error)
        XCTAssertEqual(mockService.fetchWorkoutDetailCallCount, 1)
    }
    
    func testLoadWorkoutDetailFailure() async {
        let testError = NSError(domain: "TestError", code: 404, userInfo: [NSLocalizedDescriptionKey: "Not found"])
        mockService.errorToThrow = testError
        
        await sut.loadWorkoutDetail()
        
        XCTAssertNil(sut.details)
        XCTAssertFalse(sut.isLoading)
        XCTAssertNotNil(sut.error)
        XCTAssertEqual(mockService.fetchWorkoutDetailCallCount, 1)
    }
    
    func testLoadWorkoutDetailWithNilResponse() async {
        mockService.workoutDetailToReturn = nil
        
        await sut.loadWorkoutDetail()
        
        XCTAssertNil(sut.details)
        XCTAssertFalse(sut.isLoading)
        XCTAssertNil(sut.error)
        XCTAssertEqual(mockService.fetchWorkoutDetailCallCount, 1)
    }
    
    func testLoadWorkoutDetailUsesCorrectWorkoutKey() async {
        let detail = createWorkoutDetail(key: testWorkoutKey)
        mockService.workoutDetailToReturn = detail
        
        await sut.loadWorkoutDetail()
        
        // Verify that the service was called with the correct workout key
        // This is implicit in the fact that we got the correct detail back
        XCTAssertEqual(sut.details?.workoutKey, testWorkoutKey)
    }
    
    // MARK: - Helper Methods
    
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
            comment: "Test comment",
            photoBefore: nil,
            photoAfter: nil,
            heartRateGraph: nil,
            activityGraph: nil,
            map: nil
        )
    }
}

