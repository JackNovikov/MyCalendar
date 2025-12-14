//
//  CalendarViewModel.swift
//  MyCalendar
//
//  Created by Jack Novikov on 14.12.25.
//

import Foundation
import Combine

class CalendarViewModel: ObservableObject {
    @Published var selectedDate: Date? = nil
    @Published var currentMonth: Date = Date()
    @Published var workouts: [WorkoutModel] = []
    @Published var isLoading: Bool = false
    @Published var error: String? = nil

    private let calendar = Calendar.current
    private let workoutService: WorkoutServiceProtocol

    init(workoutService: WorkoutServiceProtocol = WorkoutService()) {
        self.workoutService = workoutService
    }

    
    // MARK: - Single Date Selection Logic
    
    func selectDate(_ date: Date?) {
        selectedDate = date
    }
    

    // MARK: - Workout Methods
    
    func workoutsForDate(_ date: Date) -> [WorkoutModel] {
        workouts.filter { workout in
            guard let workoutDate = workout.startDate else { return false }
            return calendar.isDate(workoutDate, inSameDayAs: date)
        }
    }


    // MARK: - Custom Grid Logic

    var monthYearString: String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "ru_RU")
        formatter.dateFormat = "LLLL yyyy"
        return formatter.string(from: currentMonth).capitalized
    }

    var weekdaySymbols: [String] {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "ru_RU")
        guard let symbols = formatter.shortWeekdaySymbols else {
            return ["Пн", "Вт", "Ср", "Чт", "Пт", "Сб", "Вс"]
        }
        // Rearrange to start with Monday
        return Array(symbols[1..<symbols.count] + [symbols[0]])
    }

    func previousMonth() {
        if let newDate = calendar.date(byAdding: .month, value: -1, to: currentMonth) {
            currentMonth = newDate
        }
    }

    func nextMonth() {
        if let newDate = calendar.date(byAdding: .month, value: 1, to: currentMonth) {
            currentMonth = newDate
        }
    }
    
    
    // MARK: - CustomGridCalendarView calculations
    
    func dateForIndex(_ index: Int) -> Date? {
        let components = calendar.dateComponents([.year, .month],
                                                 from: currentMonth)
        guard let startOfMonth = calendar.date(from: components),
              let startOfGrid = calendar.date(byAdding: .day,
                                              value: -startOfMonthWeekdayOffset(),
                                              to: startOfMonth) else {
            return nil
        }

        return calendar.date(byAdding: .day, value: index, to: startOfGrid)
    }

    private func startOfMonthWeekdayOffset() -> Int {
        let components = calendar.dateComponents([.year, .month],
                                                 from: currentMonth)
        guard let startOfMonth = calendar.date(from: components) else { return 0 }

        let weekday = calendar.component(.weekday,
                                         from: startOfMonth)
        // Convert to Monday-first (1=Monday, 7=Sunday)
        let mondayFirstWeekday = (weekday + 5) % 7
        return mondayFirstWeekday
    }

    
    // MARK: - Data Loading
    
    func loadWorkouts() async {
        isLoading = true
        error = nil

        do {
            workouts = try await workoutService.fetchWorkouts(email: Constants.email,
                                                              lastDate: Constants.lastDate)
        } catch {
            self.error = error.localizedDescription
        }

        isLoading = false
    }


    func isToday(_ date: Date) -> Bool {
        return calendar.isDateInToday(date)
    }

    func dayString(for date: Date) -> String {
        let day = calendar.component(.day, from: date)
        return "\(day)"
    }
}
