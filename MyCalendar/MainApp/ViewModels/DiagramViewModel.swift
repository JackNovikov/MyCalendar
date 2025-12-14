//
//  DiagramViewModel.swift
//  MyCalendar
//
//  Created by Jack Novikov on 15.12.25.
//

import Foundation
import Combine

class DiagramViewModel: ObservableObject {
    let workoutKey: String
    
    @Published var diagramData: DiagramDataModel?
    @Published var isLoading: Bool = true
    @Published var error: String?
    
    private let workoutService: WorkoutServiceProtocol
    
    init(workoutKey: String, workoutService: WorkoutServiceProtocol = WorkoutService()) {
        self.workoutKey = workoutKey
        self.workoutService = workoutService
    }
    
    func loadDiagramData() async {
        isLoading = true
        error = nil

        do {
            diagramData = try await workoutService.fetchDiagramData(workoutId: workoutKey,
                                                                     email: Constants.email)
        } catch {
            self.error = error.localizedDescription
        }

        isLoading = false
    }
}


