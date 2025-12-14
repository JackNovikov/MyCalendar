//
//  CalendarView.swift
//  MyCalendar
//
//  Created by Jack Novikov on 14.12.25.
//

import SwiftUI

struct CalendarView: View {
    @ObservedObject var viewModel: CalendarViewModel
    
    @State var counter = 0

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
        }
        .navigationTitle("Твои тренировки за месяц")
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    CalendarView(viewModel: CalendarViewModel())
}
