//
//  ContentView.swift
//  MedsReminder
//
//  Created by Sergio Benavides Bendezú on 7/19/25.
//

import SwiftUI

struct ContentView: View {
    var body: some View {
        TabView {
            HomeView()
                .tabItem {
                    Label("Home", systemImage: "house.fill")
                }
            
            MedicineListView()
                .tabItem {
                    Label("Meds", systemImage: "pills.fill")
                }
            
            CalendarView()
                .tabItem {
                    Label("Calendar", systemImage: "calendar")
                }
        }
    }
}

#Preview {
    ContentView()
}
