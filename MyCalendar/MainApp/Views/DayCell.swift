//
//  DayCell.swift
//  MyCalendar
//
//  Created by Jack Novikov on 14.12.25.
//

import SwiftUI

struct DayCell: View {
    let date: Date
    @ObservedObject var viewModel: CalendarViewModel

    private let calendar = Calendar.current

    var isSelected: Bool {
        guard let selectedDate = viewModel.selectedDate else { return false }
        return calendar.isDate(selectedDate, inSameDayAs: date)
    }

    var isToday: Bool {
        viewModel.isToday(date)
    }

    var isCurrentMonth: Bool {
        calendar.isDate(date, equalTo: viewModel.currentMonth, toGranularity: .month)
    }

    var hasWorkouts: Bool {
        !viewModel.workoutsForDate(date).isEmpty
    }

    var isSelectedForWorkouts: Bool {
        guard let selectedWorkoutDate = viewModel.selectedDate else { return false }
        return calendar.isDate(date, inSameDayAs: selectedWorkoutDate)
    }

    var body: some View {
        ZStack {
            Text(dayString)
                .font(.system(size: 16))
                .fontWeight(isToday ? .bold : .regular)
                .foregroundColor(isCurrentMonth ? .primary : .secondary.opacity(0.3))

            // Indicator for workouts
            if hasWorkouts && isCurrentMonth {
                HStack(spacing: 2.0) {
                    ForEach(viewModel.workoutsForDate(date)) { workout in
                        Circle()
                            .fill(workout.activityType.color)
                            .frame(width: 4, height: 4)
                            .offset(y: 12)
                    }
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .aspectRatio(1, contentMode: .fit)
        .background(
            Circle()
                .fill(isSelected ? Color.blue.opacity(0.3) : Color.clear)
        )
        .overlay(
            Circle()
                .stroke(isToday ? Color.blue : Color.clear, lineWidth: 2)
        )
        .onTapGesture {
            if isCurrentMonth {
                viewModel.toggleDateSelection(date)
                viewModel.selectDate(date)
            }
        }
    }

    private var dayString: String {
        let day = calendar.component(.day, from: date)
        return "\(day)"
    }
}

#Preview {
    DayCell(date: Date(), viewModel: CalendarViewModel())
}
