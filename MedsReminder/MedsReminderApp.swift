//
//  MedsReminderApp.swift
//  MedsReminder
//
//  Created by Sergio Benavides Bendezú on 7/19/25.
//

import SwiftUI

@main
struct MedsReminderApp: App {
    @StateObject var medicineStore = MedicineStore()

    var body: some Scene {
        WindowGroup {
            NavigationView {
                ContentView()
                    .environmentObject(medicineStore)
            }
        }
    }
}
