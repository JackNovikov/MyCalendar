//
//  DiagramViewModelTests.swift
//  MyCalendarTests
//
//  Created by Jack Novikov on 15.12.25.
//

import XCTest
@testable import MyCalendar

@MainActor
final class DiagramViewModelTests: XCTestCase {
    var sut: DiagramViewModel!
    var mockService: MockWorkoutService!
    let testWorkoutKey = "test-workout-key"
    
    override func setUp() async throws {
        try await super.setUp()
        await MainActor.run {
            mockService = MockWorkoutService()
            sut = DiagramViewModel(workoutKey: testWorkoutKey, workoutService: mockService)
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
        XCTAssertNil(sut.diagramData)
        XCTAssertTrue(sut.isLoading)
        XCTAssertNil(sut.error)
    }
    
    // MARK: - Data Loading Tests
    
    func testLoadDiagramDataSuccess() async {
        let diagramData = createDiagramData()
        mockService.diagramDataToReturn = diagramData
        
        await sut.loadDiagramData()
        
        XCTAssertNotNil(sut.diagramData)
        XCTAssertEqual(sut.diagramData?.data.count, 2)
        XCTAssertFalse(sut.isLoading)
        XCTAssertNil(sut.error)
        XCTAssertEqual(mockService.fetchDiagramDataCallCount, 1)
    }
    
    func testLoadDiagramDataFailure() async {
        let testError = NSError(domain: "TestError", code: 500, userInfo: [NSLocalizedDescriptionKey: "Server error"])
        mockService.errorToThrow = testError
        
        await sut.loadDiagramData()
        
        XCTAssertNil(sut.diagramData)
        XCTAssertFalse(sut.isLoading)
        XCTAssertNotNil(sut.error)
        XCTAssertEqual(mockService.fetchDiagramDataCallCount, 1)
    }
    
    func testLoadDiagramDataWithNilResponse() async {
        mockService.diagramDataToReturn = nil
        
        await sut.loadDiagramData()
        
        XCTAssertNil(sut.diagramData)
        XCTAssertFalse(sut.isLoading)
        XCTAssertNil(sut.error)
        XCTAssertEqual(mockService.fetchDiagramDataCallCount, 1)
    }
    
    // MARK: - Helper Methods
    
    private func createDiagramData() -> DiagramDataModel {
        let formatter = DateFormatter.ruTimestamp
        let point1 = DiagramDataPoint(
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
        
        let point2 = DiagramDataPoint(
            timeNumeric: 5,
            heartRate: 140,
            speedKmh: 12.0,
            distanceMeters: 2000,
            steps: 3000,
            elevation: 55.0,
            latitude: 55.7568,
            longitude: 37.6183,
            temperatureCelsius: 21.0,
            currentLayer: 1,
            currentSubLayer: 2,
            currentTimestamp: formatter.string(from: Date())
        )
        
        return DiagramDataModel(
            description: "Test diagram",
            data: [point1, point2],
            states: ["state1", "state2"]
        )
    }
}

