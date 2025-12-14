//
//  WorkoutDetailViewModel.swift
//  MyCalendar
//
//  Created by Jack Novikov on 14.12.25.
//

import Foundation
import Combine

class WorkoutDetailViewModel: ObservableObject {
    let workoutKey: String
    
    @Published var details: WorkoutDetailsModel?
    @Published var isLoading: Bool = true
    @Published var error: String?
    
    private let workoutService: WorkoutServiceProtocol
    
    init(workoutKey: String, workoutService: WorkoutServiceProtocol = WorkoutService()) {
        self.workoutKey = workoutKey
        self.workoutService = workoutService
    }
    
    func loadWorkoutDetail() async {
        isLoading = true
        error = nil

        do {
            details = try await workoutService.fetchWorkoutDetail(workoutId: workoutKey,
                                                                  email: "test@gmail.com")
        } catch {
            self.error = error.localizedDescription
        }

        isLoading = false
    }
}
