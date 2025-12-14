//
//  CalendarViewModelTests.swift
//  MyCalendarTests
//
//  Created by Jack Novikov on 15.12.25.
//

import XCTest
@testable import MyCalendar

@MainActor
final class CalendarViewModelTests: XCTestCase {
    var sut: CalendarViewModel!
    var mockService: MockWorkoutService!
    
    override func setUp() async throws {
        try await super.setUp()
        await MainActor.run {
            mockService = MockWorkoutService()
            sut = CalendarViewModel(workoutService: mockService)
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
        XCTAssertNil(sut.selectedDate)
        XCTAssertEqual(sut.workouts.count, 0)
        XCTAssertFalse(sut.isLoading)
        XCTAssertNil(sut.error)
    }
    
    // MARK: - Date Selection Tests
    
    func testSelectDate() {
        let date = Date()
        sut.selectDate(date)
        XCTAssertEqual(sut.selectedDate, date)
    }
    
    func testSelectNilDate() {
        let date = Date()
        sut.selectDate(date)
        sut.selectDate(nil)
        XCTAssertNil(sut.selectedDate)
    }
    
    // MARK: - Workout Filtering Tests
    
    func testWorkoutsForDate() {
        let calendar = Calendar.current
        let today = Date()
        let tomorrow = calendar.date(byAdding: .day, value: 1, to: today)!
        
        let workout1 = createWorkout(key: "1", date: today)
        let workout2 = createWorkout(key: "2", date: tomorrow)
        let workout3 = createWorkout(key: "3", date: today)
        
        sut.workouts = [workout1, workout2, workout3]
        
        let todayWorkouts = sut.workoutsForDate(today)
        XCTAssertEqual(todayWorkouts.count, 2)
        XCTAssertTrue(todayWorkouts.contains { $0.workoutKey == "1" })
        XCTAssertTrue(todayWorkouts.contains { $0.workoutKey == "3" })
        XCTAssertFalse(todayWorkouts.contains { $0.workoutKey == "2" })
    }
    
    func testWorkoutsForDateWithNoWorkouts() {
        let date = Date()
        let workouts = sut.workoutsForDate(date)
        XCTAssertEqual(workouts.count, 0)
    }
    
    // MARK: - Month Navigation Tests
    
    func testPreviousMonth() {
        let initialMonth = sut.currentMonth
        sut.previousMonth()
        
        let calendar = Calendar.current
        let expectedMonth = calendar.date(byAdding: .month, value: -1, to: initialMonth)
        XCTAssertEqual(calendar.component(.month, from: sut.currentMonth),
                      calendar.component(.month, from: expectedMonth!))
    }
    
    func testNextMonth() {
        let initialMonth = sut.currentMonth
        sut.nextMonth()
        
        let calendar = Calendar.current
        let expectedMonth = calendar.date(byAdding: .month, value: 1, to: initialMonth)
        XCTAssertEqual(calendar.component(.month, from: sut.currentMonth),
                      calendar.component(.month, from: expectedMonth!))
    }
    
    // MARK: - Data Loading Tests
    
    func testLoadWorkoutsSuccess() async {
        let workout1 = createWorkout(key: "1", date: Date())
        let workout2 = createWorkout(key: "2", date: Date())
        mockService.workoutsToReturn = [workout1, workout2]
        
        await sut.loadWorkouts()
        
        XCTAssertEqual(sut.workouts.count, 2)
        XCTAssertFalse(sut.isLoading)
        XCTAssertNil(sut.error)
        XCTAssertEqual(mockService.fetchWorkoutsCallCount, 1)
    }
    
    func testLoadWorkoutsFailure() async {
        let testError = NSError(domain: "TestError", code: 500, userInfo: nil)
        mockService.errorToThrow = testError
        
        await sut.loadWorkouts()
        
        XCTAssertEqual(sut.workouts.count, 0)
        XCTAssertFalse(sut.isLoading)
        XCTAssertNotNil(sut.error)
        XCTAssertEqual(mockService.fetchWorkoutsCallCount, 1)
    }
    
    func testLoadWorkoutsLoadingState() async {
        // This test verifies that loading state is properly managed
        // Since loadWorkouts is fast with mock, we just verify the final state
        mockService.workoutsToReturn = []
        
        XCTAssertFalse(sut.isLoading)
        await sut.loadWorkouts()
        XCTAssertFalse(sut.isLoading)
    }
    
    // MARK: - Date Calculations Tests
    
    func testDateForIndex() {
        let calendar = Calendar.current
        let components = calendar.dateComponents([.year, .month], from: sut.currentMonth)
        guard let startOfMonth = calendar.date(from: components) else {
            XCTFail("Failed to create start of month")
            return
        }
        
        let date = sut.dateForIndex(0)
        XCTAssertNotNil(date)
        
        // First date should be within the first week
        if let date = date {
            let daysDifference = calendar.dateComponents([.day], from: startOfMonth, to: date).day ?? 0
            XCTAssertTrue(abs(daysDifference) <= 7, "First date should be within first week")
        }
    }
    
    func testIsToday() {
        let today = Date()
        let tomorrow = Calendar.current.date(byAdding: .day, value: 1, to: today)!
        
        XCTAssertTrue(sut.isToday(today))
        XCTAssertFalse(sut.isToday(tomorrow))
    }
    
    func testDayString() {
        let date = Date()
        let day = Calendar.current.component(.day, from: date)
        let dayString = sut.dayString(for: date)
        
        XCTAssertEqual(dayString, "\(day)")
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
}

