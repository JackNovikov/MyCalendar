//
//  WorkoutDetailsView.swift
//  MyCalendar
//
//  Created by Jack Novikov on 14.12.25.
//

import SwiftUI

struct WorkoutDetailView: View {
    @ObservedObject var viewModel: WorkoutDetailViewModel
    @EnvironmentObject var coordinator: AppCoordinator

    var body: some View {
        ZStack {
            ScrollView {
                VStack(spacing: 20) {
                    if let details = viewModel.details {
                        // Header with activity type and date
                        VStack(spacing: 8) {
                            HStack {
                                ZStack {
                                    Circle()
                                        .fill(details.activityType.color.opacity(0.2))
                                        .frame(width: 60, height: 60)

                                    Image(systemName: details.activityType.iconName)
                                        .font(.title)
                                        .foregroundColor(details.activityType.color)
                                }

                                VStack(alignment: .leading, spacing: 4) {
                                    Text(details.activityType.displayName)
                                        .font(.title2)
                                        .fontWeight(.bold)

                                    Text(details.formattedDate)
                                        .font(.subheadline)
                                        .foregroundColor(.secondary)
                                }

                                Spacer()
                            }
                        }
                        .padding()
                        .background(Color(.systemBackground))
                        .cornerRadius(12)
                        .shadow(color: Color.black.opacity(0.05), radius: 4, x: 0, y: 2)

                        // Statistics cards
                        VStack(spacing: 12) {
                            HStack(spacing: 12) {
                                statCard(icon: "stopwatch",
                                         title: "Длительность",
                                         value: details.formattedDuration)

                                statCard(icon: "ruler",
                                         title: "Расстояние",
                                         value: details.formattedDistance)
                            }

                            HStack(spacing: 12) {
                                statCard(icon: "thermometer",
                                         title: "Температура",
                                         value: details.formattedTemperature)
                                
                                statCard(icon: "humidity",
                                         title: "Влажность",
                                         value: details.formattedHumidity)
                            }
                        }

                        // Comment section
                        if let comment = details.comment, !comment.isEmpty {
                            VStack(alignment: .leading, spacing: 12) {
                                Text("Комментарий")
                                    .font(.headline)

                                Text(comment)
                                    .frame(maxWidth: .infinity)
                                    .font(.body)
                                    .foregroundColor(.secondary)
                                    .padding()
                                    .background(Color.gray.opacity(0.1))
                                    .cornerRadius(8)
                            }
                            .padding()
                            .background(Color(.systemBackground))
                            .cornerRadius(12)
                            .shadow(color: Color.black.opacity(0.05), radius: 4, x: 0, y: 2)
                        }

                        // Graph button
                        Button(action: {
                            coordinator.present(.workoutDiagram(workoutKey: viewModel.workoutKey))
                        }) {
                            HStack {
                                Image(systemName: "chart.line.uptrend.xyaxis")
                                    .font(.title3)
                                Text("Показать график")
                                    .font(.headline)
                                Spacer()
                                Image(systemName: "chevron.right")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                            .foregroundColor(.primary)
                            .padding()
                            .background(Color(.systemBackground))
                            .cornerRadius(12)
                            .shadow(color: Color.black.opacity(0.05), radius: 4, x: 0, y: 2)
                        }
                        .buttonStyle(PlainButtonStyle())

                        // Additional info
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Дополнительная информация")
                                .font(.headline)

                            HStack {
                                Text("Макс. слой:")
                                Spacer()
                                Text("\(details.maxLayer)")
                                    .foregroundColor(.secondary)
                            }

                            HStack {
                                Text("Макс. подслой:")
                                Spacer()
                                Text("\(details.maxSubLayer)")
                                    .foregroundColor(.secondary)
                            }
                        }
                        .padding()
                        .background(Color(.systemBackground))
                        .cornerRadius(12)
                        .shadow(color: Color.black.opacity(0.05), radius: 4, x: 0, y: 2)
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
                    }
                }
                .padding()
            }
            .navigationTitle("Детали тренировки")
            .navigationBarTitleDisplayMode(.inline)
            .frame(maxWidth: .infinity)
            .background(Color(.secondarySystemBackground))

            // Loading overlay
            if viewModel.isLoading {
                VStack(spacing: 20) {
                    ProgressView()
                        .scaleEffect(1.5)
                        .tint(Color.primary)

                    Text("Загрузка деталей тренировки...")
                        .foregroundColor(Color.primary)
                        .font(.headline)
                }
            }
        }
        .task {
            if viewModel.details == nil {
                await viewModel.loadWorkoutDetail()
            }
        }
    }

    @ViewBuilder
    func statCard(icon: String, title: String, value: String) -> some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(.blue)

            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)

            Text(value)
                .font(.title3)
                .fontWeight(.semibold)
                .foregroundColor(.primary)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.05), radius: 4, x: 0, y: 2)
    }
}

#Preview {
    WorkoutDetailView(viewModel: WorkoutDetailViewModel(workoutKey: "7823456789012345"))
}
