//
//  WorkoutDetailsModelTests.swift
//  MyCalendarTests
//
//  Created by Jack Novikov on 15.12.25.
//

import XCTest
@testable import MyCalendar

final class WorkoutDetailsModelTests: XCTestCase {
    
    // MARK: - Initialization Tests
    
    func testWorkoutDetailsModelInitialization() {
        let detail = WorkoutDetailsModel(
            workoutKey: "test-key",
            workoutActivityType: "Walking/Running",
            workoutStartDate: "2025-12-15 10:00:00",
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
        
        XCTAssertEqual(detail.workoutKey, "test-key")
        XCTAssertEqual(detail.distance, "5000")
        XCTAssertEqual(detail.duration, "3600")
        XCTAssertEqual(detail.maxLayer, 2)
        XCTAssertEqual(detail.maxSubLayer, 3)
    }
    
    // MARK: - Distance Formatting Tests
    
    func testFormattedDistanceInMeters() {
        let detail = createDetail(distance: "500")
        XCTAssertEqual(detail.formattedDistance, "500 м")
    }
    
    func testFormattedDistanceInKilometers() {
        let detail = createDetail(distance: "5000")
        XCTAssertEqual(detail.formattedDistance, "5.0 км")
    }
    
    func testFormattedDistanceLargeValue() {
        let detail = createDetail(distance: "10000")
        XCTAssertEqual(detail.formattedDistance, "10.0 км")
    }
    
    // MARK: - Duration Formatting Tests
    
    func testFormattedDurationSecondsOnly() {
        let detail = createDetail(duration: "45")
        XCTAssertEqual(detail.formattedDuration, "0:45")
    }
    
    func testFormattedDurationMinutes() {
        let detail = createDetail(duration: "3665") // 1 hour 1 minute 5 seconds
        XCTAssertEqual(detail.formattedDuration, "1:01:05")
    }
    
    func testFormattedDurationHours() {
        let detail = createDetail(duration: "3600") // 1 hour
        XCTAssertEqual(detail.formattedDuration, "1:00:00")
    }
    
    // MARK: - Temperature Formatting Tests
    
    func testFormattedTemperature() {
        let detail = createDetail(avgTemp: "20.5")
        XCTAssertEqual(detail.formattedTemperature, "20.5°C")
    }
    
    func testFormattedTemperatureInvalid() {
        let detail = createDetail(avgTemp: "invalid")
        XCTAssertEqual(detail.formattedTemperature, "invalid")
    }
    
    // MARK: - Humidity Formatting Tests
    
    func testFormattedHumidity() {
        let detail = createDetail(avgHumidity: "65.7")
        XCTAssertEqual(detail.formattedHumidity, "66%")
    }
    
    func testFormattedHumidityInvalid() {
        let detail = createDetail(avgHumidity: "invalid")
        XCTAssertEqual(detail.formattedHumidity, "invalid")
    }
    
    // MARK: - Date Parsing Tests
    
    func testStartDateParsing() {
        let detail = createDetail(workoutStartDate: "2025-12-15 10:30:00")
        
        XCTAssertNotNil(detail.startDate)
        
        if let date = detail.startDate {
            let calendar = Calendar.current
            XCTAssertEqual(calendar.component(.year, from: date), 2025)
            XCTAssertEqual(calendar.component(.month, from: date), 12)
            XCTAssertEqual(calendar.component(.day, from: date), 15)
        }
    }
    
    // MARK: - Activity Type Tests
    
    func testActivityTypeMapping() {
        let detail = createDetail(workoutActivityType: "Yoga")
        XCTAssertEqual(detail.activityType, .yoga)
    }
    
    // MARK: - Codable Tests
    
    func testWorkoutDetailsModelCodable() throws {
        let detail = createDetail()
        
        let encoder = JSONEncoder()
        let data = try encoder.encode(detail)
        
        let decoder = JSONDecoder()
        let decoded = try decoder.decode(WorkoutDetailsModel.self, from: data)
        
        XCTAssertEqual(decoded.workoutKey, detail.workoutKey)
        XCTAssertEqual(decoded.distance, detail.distance)
        XCTAssertEqual(decoded.duration, detail.duration)
    }
    
    // MARK: - Helper Methods
    
    private func createDetail(
        workoutKey: String = "test-key",
        workoutActivityType: String = "Walking/Running",
        workoutStartDate: String = "2025-12-15 10:00:00",
        distance: String = "5000",
        duration: String = "3600",
        maxLayer: Int = 2,
        maxSubLayer: Int = 3,
        avgHumidity: String = "60",
        avgTemp: String = "20",
        comment: String? = nil
    ) -> WorkoutDetailsModel {
        return WorkoutDetailsModel(
            workoutKey: workoutKey,
            workoutActivityType: workoutActivityType,
            workoutStartDate: workoutStartDate,
            distance: distance,
            duration: duration,
            maxLayer: maxLayer,
            maxSubLayer: maxSubLayer,
            avgHumidity: avgHumidity,
            avgTemp: avgTemp,
            comment: comment,
            photoBefore: nil,
            photoAfter: nil,
            heartRateGraph: nil,
            activityGraph: nil,
            map: nil
        )
    }
}

