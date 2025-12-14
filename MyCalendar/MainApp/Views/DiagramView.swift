//
//  DiagramView.swift
//  MyCalendar
//
//  Created by Jack Novikov on 15.12.25.
//

import SwiftUI
import Charts

struct DiagramView: View {
    @ObservedObject var viewModel: DiagramViewModel
    @EnvironmentObject var coordinator: AppCoordinator
    
    var body: some View {
        NavigationView {
            ZStack {
                if viewModel.isLoading {
                    VStack(spacing: 20) {
                        ProgressView()
                            .scaleEffect(1.5)
                            .tint(Color.primary)
                        
                        Text("Загрузка данных графика...")
                            .foregroundColor(Color.primary)
                            .font(.headline)
                    }
                } else if let error = viewModel.error {
                    VStack(spacing: 12) {
                        Image(systemName: "exclamationmark.triangle")
                            .font(.largeTitle)
                            .foregroundColor(.orange)
                        Text("Ошибка загрузки")
                            .font(.headline)
                        Text(error)
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                    }
                    .padding()
                } else if let diagramData = viewModel.diagramData {
                    ScrollView {
                        VStack(spacing: 24) {
                            // Heart Rate Chart
                            chartCard(title: "Пульс (уд/мин)") {
                                Chart(diagramData.data) { point in
                                    LineMark(
                                        x: .value("Время", point.timeNumeric),
                                        y: .value("Пульс", point.heartRate)
                                    )
                                    .foregroundStyle(.red)
                                    .interpolationMethod(.catmullRom)
                                    
                                    AreaMark(
                                        x: .value("Время", point.timeNumeric),
                                        y: .value("Пульс", point.heartRate)
                                    )
                                    .foregroundStyle(
                                        LinearGradient(
                                            colors: [.red.opacity(0.3), .red.opacity(0.0)],
                                            startPoint: .top,
                                            endPoint: .bottom
                                        )
                                    )
                                    .interpolationMethod(.catmullRom)
                                }
                                .frame(height: 200)
                            }
                            
                            // Speed Chart
                            chartCard(title: "Скорость (км/ч)") {
                                Chart(diagramData.data) { point in
                                    LineMark(
                                        x: .value("Время", point.timeNumeric),
                                        y: .value("Скорость", point.speedKmh)
                                    )
                                    .foregroundStyle(.blue)
                                    .interpolationMethod(.catmullRom)
                                    
                                    AreaMark(
                                        x: .value("Время", point.timeNumeric),
                                        y: .value("Скорость", point.speedKmh)
                                    )
                                    .foregroundStyle(
                                        LinearGradient(
                                            colors: [.blue.opacity(0.3), .blue.opacity(0.0)],
                                            startPoint: .top,
                                            endPoint: .bottom
                                        )
                                    )
                                    .interpolationMethod(.catmullRom)
                                }
                                .frame(height: 200)
                            }
                            
                            // Elevation Chart
                            chartCard(title: "Высота (м)") {
                                Chart(diagramData.data) { point in
                                    LineMark(
                                        x: .value("Время", point.timeNumeric),
                                        y: .value("Высота", point.elevation)
                                    )
                                    .foregroundStyle(.green)
                                    .interpolationMethod(.catmullRom)
                                    
                                    AreaMark(
                                        x: .value("Время", point.timeNumeric),
                                        y: .value("Высота", point.elevation)
                                    )
                                    .foregroundStyle(
                                        LinearGradient(
                                            colors: [.green.opacity(0.3), .green.opacity(0.0)],
                                            startPoint: .top,
                                            endPoint: .bottom
                                        )
                                    )
                                    .interpolationMethod(.catmullRom)
                                }
                                .frame(height: 200)
                            }
                            
                            // Temperature Chart
                            chartCard(title: "Температура (°C)") {
                                Chart(diagramData.data) { point in
                                    LineMark(
                                        x: .value("Время", point.timeNumeric),
                                        y: .value("Температура", point.temperatureCelsius)
                                    )
                                    .foregroundStyle(.orange)
                                    .interpolationMethod(.catmullRom)
                                    
                                    AreaMark(
                                        x: .value("Время", point.timeNumeric),
                                        y: .value("Температура", point.temperatureCelsius)
                                    )
                                    .foregroundStyle(
                                        LinearGradient(
                                            colors: [.orange.opacity(0.3), .orange.opacity(0.0)],
                                            startPoint: .top,
                                            endPoint: .bottom
                                        )
                                    )
                                    .interpolationMethod(.catmullRom)
                                }
                                .frame(height: 200)
                            }
                        }
                        .padding()
                    }
                    .background(Color(.secondarySystemBackground))
                } else {
                    VStack(spacing: 12) {
                        Image(systemName: "chart.line.uptrend.xyaxis")
                            .font(.largeTitle)
                            .foregroundColor(.secondary)
                        Text("Нет данных для отображения")
                            .font(.headline)
                            .foregroundColor(.secondary)
                    }
                    .padding()
                }
            }
            .navigationTitle("График тренировки")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Закрыть") {
                        coordinator.dismissModal()
                    }
                }
            }
        }
        .task {
            await viewModel.loadDiagramData()
        }
    }
    
    @ViewBuilder
    private func chartCard<Content: View>(title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title)
                .font(.headline)
                .foregroundColor(.primary)
            
            content()
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.05), radius: 4, x: 0, y: 2)
    }
}

#Preview {
    DiagramView(viewModel: DiagramViewModel(workoutKey: "7823456789012345"))
        .environmentObject(AppCoordinator())
}


