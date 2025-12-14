//
//  MyCalendarApp.swift
//  MyCalendar
//
//  Created by Jack Novikov on 13.12.25.
//

import SwiftUI

@main
struct MyCalendarApp: App {
    @StateObject private var coordinator = AppCoordinator()
    
    var body: some Scene {
        WindowGroup {
            NavigationStack(path: $coordinator.path) {
                coordinator.buildView(.calendar)
                    .navigationDestination(for: Screen.self) { screen in
                        coordinator.buildView(screen)
                    }
            }
            .sheet(item: $coordinator.presentedModal) { modal in
                coordinator.showModal(modal)
            }
            .environmentObject(coordinator)
        }
    }
}
