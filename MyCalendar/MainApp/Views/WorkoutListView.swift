//
//  WorkoutListView.swift
//  MyCalendar
//
//  Created by Jack Novikov on 14.12.25.
//

import SwiftUI

struct WorkoutListView: View {
    @ObservedObject var viewModel: CalendarViewModel
    
    @EnvironmentObject var coordinator: AppCoordinator
    
    let selectedDate: Date?

    var workoutsForSelectedDate: [WorkoutModel] {
        guard let selectedDate = selectedDate else { return [] }
        return viewModel.workoutsForDate(selectedDate)
    }

    var body: some View {
        VStack(spacing: 16) {
            if viewModel.isLoading {
                VStack(spacing: 12) {
                    ProgressView()
                        .scaleEffect(1.5)
                        .tint(.gray)
                    Text("Загрузка тренировок...")
                        .font(.headline)
                        .foregroundColor(.secondary)
                }
            } else if let error = viewModel.error {
                VStack(spacing: 12) {
                    Image(systemName: "exclamationmark.triangle")
                        .font(.largeTitle)
                        .foregroundColor(.orange)
                    Text("Ошибка загрузки")
                        .font(.headline)
                        .foregroundColor(Color.primary)
                    Text(error)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                }
                .padding()
            } else if workoutsForSelectedDate.isEmpty {
                ScrollView {
                    VStack(spacing: 12) {
                        activityTypesLegend()
                        
                        Spacer()
                        
                        Image(systemName: "calendar.badge.exclamationmark")
                            .font(.largeTitle)
                            .foregroundColor(.secondary)
                        Text("Тренировок в этот день нет")
                            .font(.headline)
                            .foregroundColor(.secondary)
                        Text("Выберите другую дату")
                            .font(.subheadline)
                            .foregroundColor(.secondary.opacity(0.7))
                        
                        Spacer()
                    }
                    .padding()
                }
            } else {
                ScrollView {
                    VStack(spacing: 12) {
                        ForEach(workoutsForSelectedDate) { workout in
                            Button(action: {
                                coordinator.navigateTo(.workoutDetails(workoutKey: workout.workoutKey))
                            }) {
                                WorkoutCardView(workout: workout)
                            }
                            .buttonStyle(PlainButtonStyle())
                        }
                    }
                    .padding(.horizontal)
                    .padding(.top, 12.0)
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(.secondarySystemBackground))
    }

    @ViewBuilder
    private func activityTypesLegend() -> some View {
        LazyVGrid(columns: [
            GridItem(.flexible()),
            GridItem(.flexible())
        ], spacing: 16) {
            ForEach(ActivityType.allCases, id: \.self) { activityType in
                HStack(spacing: 8) {
                    Circle()
                        .fill(activityType.color)
                        .frame(width: 12, height: 12)
                    
                    Text(" - ")
                        .foregroundColor(.secondary)
                    
                    Text(activityType.displayName)
                        .font(.subheadline)
                        .foregroundColor(.primary)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.vertical, 8)
                .padding(.horizontal, 12)
                .background(Color(.systemBackground))
                .cornerRadius(8)
            }
        }
        .padding(.horizontal)
    }
}
