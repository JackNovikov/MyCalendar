//
//  WorkoutCardView.swift
//  MyCalendar
//
//  Created by Jack Novikov on 14.12.25.
//

import SwiftUI

struct WorkoutCardView: View {
    let workout: WorkoutModel

    var body: some View {
        HStack(spacing: 16) {
            // Activity Icon
            ZStack {
                Circle()
                    .fill(workout.activityType.color.opacity(0.2))
                    .frame(width: 50, height: 50)

                Image(systemName: workout.activityType.iconName)
                    .font(.title2)
                    .foregroundColor(workout.activityType.color)
            }

            VStack(alignment: .leading, spacing: 4) {
                Text(workout.activityType.displayName)
                    .font(.headline)
                    .foregroundColor(.primary)

                Text(workout.formattedDate)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }

            Spacer()

            Image(systemName: "chevron.right")
                .foregroundColor(.secondary)
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.05), radius: 4, x: 0, y: 2)
    }
}
