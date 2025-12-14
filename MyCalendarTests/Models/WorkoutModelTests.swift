//
//  WorkoutModelTests.swift
//  MyCalendarTests
//
//  Created by Jack Novikov on 15.12.25.
//

import XCTest
@testable import MyCalendar

final class WorkoutModelTests: XCTestCase {
    
    // MARK: - Initialization Tests
    
    func testWorkoutModelInitialization() {
        let workout = WorkoutModel(
            workoutKey: "test-key",
            workoutActivityType: "Walking/Running",
            workoutStartDate: "2025-12-15 10:00:00"
        )
        
        XCTAssertEqual(workout.workoutKey, "test-key")
        XCTAssertEqual(workout.id, "test-key")
        XCTAssertEqual(workout.workoutActivityType, "Walking/Running")
    }
    
    // MARK: - Date Parsing Tests
    
    func testStartDateParsing() {
        let workout = WorkoutModel(
            workoutKey: "test-key",
            workoutActivityType: "Walking/Running",
            workoutStartDate: "2025-12-15 10:30:00"
        )
        
        XCTAssertNotNil(workout.startDate)
        
        if let date = workout.startDate {
            let calendar = Calendar.current
            XCTAssertEqual(calendar.component(.year, from: date), 2025)
            XCTAssertEqual(calendar.component(.month, from: date), 12)
            XCTAssertEqual(calendar.component(.day, from: date), 15)
            XCTAssertEqual(calendar.component(.hour, from: date), 10)
            XCTAssertEqual(calendar.component(.minute, from: date), 30)
        }
    }
    
    func testStartDateParsingInvalidFormat() {
        let workout = WorkoutModel(
            workoutKey: "test-key",
            workoutActivityType: "Walking/Running",
            workoutStartDate: "invalid-date"
        )
        
        XCTAssertNil(workout.startDate)
    }
    
    // MARK: - Activity Type Tests
    
    func testActivityTypeMapping() {
        let workout = WorkoutModel(
            workoutKey: "test-key",
            workoutActivityType: "Walking/Running",
            workoutStartDate: "2025-12-15 10:00:00"
        )
        
        XCTAssertEqual(workout.activityType, .walkingRunning)
    }
    
    func testActivityTypeUnknown() {
        let workout = WorkoutModel(
            workoutKey: "test-key",
            workoutActivityType: "UnknownType",
            workoutStartDate: "2025-12-15 10:00:00"
        )
        
        XCTAssertEqual(workout.activityType, .unknown)
    }
    
    // MARK: - ActivityType Enum Tests
    
    func testActivityTypeDisplayNames() {
        XCTAssertEqual(ActivityType.walkingRunning.displayName, "Ходьба/Бег")
        XCTAssertEqual(ActivityType.yoga.displayName, "Йога")
        XCTAssertEqual(ActivityType.water.displayName, "Вода")
        XCTAssertEqual(ActivityType.cycling.displayName, "Велоспорт")
        XCTAssertEqual(ActivityType.strength.displayName, "Силовая тренировка")
        XCTAssertEqual(ActivityType.unknown.displayName, "Другая тренировка")
    }
    
    func testActivityTypeIconNames() {
        XCTAssertEqual(ActivityType.walkingRunning.iconName, "figure.walk")
        XCTAssertEqual(ActivityType.yoga.iconName, "figure.mind.and.body")
        XCTAssertEqual(ActivityType.water.iconName, "drop.fill")
        XCTAssertEqual(ActivityType.cycling.iconName, "bicycle")
        XCTAssertEqual(ActivityType.strength.iconName, "figure.strengthtraining.traditional")
        XCTAssertEqual(ActivityType.unknown.iconName, "questionmark.circle")
    }
    
    // MARK: - Codable Tests
    
    func testWorkoutModelCodable() throws {
        let workout = WorkoutModel(
            workoutKey: "test-key",
            workoutActivityType: "Walking/Running",
            workoutStartDate: "2025-12-15 10:00:00"
        )
        
        let encoder = JSONEncoder()
        let data = try encoder.encode(workout)
        
        let decoder = JSONDecoder()
        let decoded = try decoder.decode(WorkoutModel.self, from: data)
        
        XCTAssertEqual(decoded.workoutKey, workout.workoutKey)
        XCTAssertEqual(decoded.workoutActivityType, workout.workoutActivityType)
        XCTAssertEqual(decoded.workoutStartDate, workout.workoutStartDate)
    }
    
    // MARK: - Hashable Tests
    
    func testWorkoutModelHashable() {
        let workout1 = WorkoutModel(
            workoutKey: "test-key",
            workoutActivityType: "Walking/Running",
            workoutStartDate: "2025-12-15 10:00:00"
        )
        
        let workout2 = WorkoutModel(
            workoutKey: "test-key",
            workoutActivityType: "Walking/Running",
            workoutStartDate: "2025-12-15 10:00:00"
        )
        
        let workout3 = WorkoutModel(
            workoutKey: "different-key",
            workoutActivityType: "Walking/Running",
            workoutStartDate: "2025-12-15 10:00:00"
        )
        
        // Test equality
        XCTAssertEqual(workout1, workout2)
        XCTAssertNotEqual(workout1, workout3)
        
        // Test hashable
        var hasher1 = Hasher()
        var hasher2 = Hasher()
        workout1.hash(into: &hasher1)
        workout2.hash(into: &hasher2)
        XCTAssertEqual(hasher1.finalize(), hasher2.finalize())
    }
}

