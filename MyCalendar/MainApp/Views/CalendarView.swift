//
//  CalendarView.swift
//  MyCalendar
//
//  Created by Jack Novikov on 14.12.25.
//

import SwiftUI

struct CalendarView: View {
    @ObservedObject var viewModel: CalendarViewModel
    
    @State private var isInitialLoading = true

    var body: some View {
        VStack(spacing: 0) {
            // Calendar section (top half)
            VStack {
                CustomGridCalendarView(viewModel: viewModel)
            }
            .frame(maxHeight: .infinity)

            // Divider line
            Rectangle()
                .fill(Color.gray.opacity(0.3))
                .frame(height: 1)
                .padding(.horizontal)

            // Workouts section (bottom half)
            WorkoutListView(viewModel: viewModel, selectedDate: viewModel.selectedDate)
                .frame(maxHeight: .infinity)
        }
        .task {
            await loadInitialData()
        }
    }
    
    private func loadInitialData() async {
        isInitialLoading = true

        await viewModel.loadWorkouts()

        isInitialLoading = false
        // Set initial selected date to today if no workouts are selected
        if viewModel.selectedDate == nil {
            viewModel.selectDate(Date())
        }
    }
}

#Preview {
    CalendarView(viewModel: CalendarViewModel())
}
