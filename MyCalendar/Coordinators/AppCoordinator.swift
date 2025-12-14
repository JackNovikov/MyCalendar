//
//  AppCoordinator.swift
//  MyCalendar
//
//  Created by Jack Novikov on 14.12.25.
//

import SwiftUI
import Combine

enum Screen: Hashable {
    case calendar
    case workoutDetails(workoutKey: String)
}

enum ModalScreen: Identifiable {
    case workoutDiagram
    
    var id: String {
        String(describing: self)
    }
}

protocol CoordinatorProtocol: ObservableObject {
    var path: NavigationPath { get set }
    var presentedModal: ModalScreen? { get set }
    
    func navigateTo(_ screen: Screen)
    func navigateBack()
    func navigateToRoot()
    
    func present(_ modal: ModalScreen)
    func dismissModal()
}

class AppCoordinator: CoordinatorProtocol {
    @Published var path: NavigationPath = NavigationPath()
    @Published var presentedModal: ModalScreen?
    
    private lazy var calendarViewModel: CalendarViewModel = {
        CalendarViewModel()
    }()
    
    // MARK: - push the View to NavigationStack
    
    func navigateTo(_ screen: Screen) {
        path.append(screen)
    }
    
    func navigateBack() {
        guard !path.isEmpty else { return }
        path.removeLast()
    }
    
    func navigateToRoot() {
        guard !path.isEmpty else { return }
        path.removeLast(path.count)
    }
    
    @ViewBuilder
    func buildView(_ screen: Screen) -> some View {
        switch screen {
        case .calendar:
            CalendarView(viewModel: calendarViewModel)
        case .workoutDetails(let workoutKey):
            WorkoutDetailView(viewModel: WorkoutDetailViewModel(workoutKey: workoutKey))
        }
    }
    
    
    // MARK: - present the View modally
    
    func present(_ modal: ModalScreen) {
        presentedModal = modal
    }
    
    func dismissModal() {
        presentedModal = nil
    }
    
    @ViewBuilder
    func showModal(_ modal: ModalScreen) -> some View {
        switch modal {
        case .workoutDiagram:
            // GraphView(workoutKey: workoutKey)
            Text("Diagram")
        }
    }
}
