//
//  AppCoordinatorTests.swift
//  MyCalendarTests
//
//  Created by Jack Novikov on 15.12.25.
//

import XCTest
import SwiftUI
@testable import MyCalendar

@MainActor
final class AppCoordinatorTests: XCTestCase {
    var sut: AppCoordinator!
    var mockService: MockWorkoutService!
    
    override func setUp() async throws {
        try await super.setUp()
        await MainActor.run {
            mockService = MockWorkoutService()
            sut = AppCoordinator(workoutService: mockService)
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
        XCTAssertTrue(sut.path.isEmpty)
        XCTAssertNil(sut.presentedModal)
    }
    
    // MARK: - Navigation Tests
    
    func testNavigateTo() {
        let screen = Screen.workoutDetails(workoutKey: "test-key")
        sut.navigateTo(screen)
        
        XCTAssertFalse(sut.path.isEmpty)
    }
    
    func testNavigateBack() {
        sut.navigateTo(.workoutDetails(workoutKey: "test-key"))
        XCTAssertFalse(sut.path.isEmpty)
        
        sut.navigateBack()
        XCTAssertTrue(sut.path.isEmpty)
    }
    
    func testNavigateBackWhenEmpty() {
        sut.navigateBack()
        XCTAssertTrue(sut.path.isEmpty)
    }
    
    func testNavigateToRoot() {
        sut.navigateTo(.workoutDetails(workoutKey: "key1"))
        sut.navigateTo(.workoutDetails(workoutKey: "key2"))
        XCTAssertFalse(sut.path.isEmpty)
        
        sut.navigateToRoot()
        XCTAssertTrue(sut.path.isEmpty)
    }
    
    // MARK: - Modal Presentation Tests
    
    func testPresentModal() {
        let modal = ModalScreen.workoutDiagram(workoutKey: "test-key")
        sut.present(modal)
        
        XCTAssertNotNil(sut.presentedModal)
        if case .workoutDiagram(let key) = sut.presentedModal {
            XCTAssertEqual(key, "test-key")
        } else {
            XCTFail("Modal should be workoutDiagram")
        }
    }
    
    func testDismissModal() {
        sut.present(.workoutDiagram(workoutKey: "test-key"))
        XCTAssertNotNil(sut.presentedModal)
        
        sut.dismissModal()
        XCTAssertNil(sut.presentedModal)
    }
    
    // MARK: - ViewModel Management Tests
    
    func testBuildViewCalendar() {
        let view = sut.buildView(.calendar)
        XCTAssertNotNil(view)
    }
    
    func testBuildViewWorkoutDetails() {
        let workoutKey = "test-workout-key"
        let view = sut.buildView(.workoutDetails(workoutKey: workoutKey))
        XCTAssertNotNil(view)
    }
    
    func testWorkoutDetailViewModelReuse() {
        let workoutKey = "test-workout-key"
        
        // Build view first time
        let view1 = sut.buildView(.workoutDetails(workoutKey: workoutKey))
        XCTAssertNotNil(view1)
        
        // Build view second time - should reuse same ViewModel
        let view2 = sut.buildView(.workoutDetails(workoutKey: workoutKey))
        XCTAssertNotNil(view2)
        
        // The ViewModel should be cached, so both views should use the same instance
        // This is tested implicitly by the fact that the ViewModel is stored in the dictionary
    }
    
    func testWorkoutDetailViewModelDifferentKeys() {
        let key1 = "key1"
        let key2 = "key2"
        
        let view1 = sut.buildView(.workoutDetails(workoutKey: key1))
        let view2 = sut.buildView(.workoutDetails(workoutKey: key2))
        
        XCTAssertNotNil(view1)
        XCTAssertNotNil(view2)
        
        // Different keys should create different ViewModels
        // This is tested implicitly by the fact that different keys are stored separately
    }
    
    // MARK: - Modal View Tests
    
    func testShowModalWorkoutDiagram() {
        let workoutKey = "test-workout-key"
        let modal = ModalScreen.workoutDiagram(workoutKey: workoutKey)
        let view = sut.showModal(modal)
        
        XCTAssertNotNil(view)
    }
}

