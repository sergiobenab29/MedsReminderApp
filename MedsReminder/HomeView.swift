//
//  HomeView.swift
//  MedsReminder
//
//  Created by Sergio Benavides Bendezú on 7/19/25.
//

import SwiftUI

struct HomeView: View {
    @EnvironmentObject var medicineStore: MedicineStore
    @State private var selectedDate: Date = Date()
    @State private var dynamicDateRange: [Date] = []
    @State private var showingAddMedicine = false
    @State private var selectedDose: ScheduledDose? = nil

    var body: some View {
        NavigationView {
            ZStack {
                Color("lightBlue")
                    .edgesIgnoringSafeArea(.all)
                
                VStack {
                    greetingHeader
                    medicinesLeftCard
                    currentDateHeader
                    dateScroller
                    medicineListScroll
                }

                floatingAddButton
            }
            .navigationTitle("")
            .navigationBarHidden(true)
            .onAppear {
                updateDateRange()
                selectedDate = Calendar.current.startOfDay(for: Date())
            }
            .onChange(of: Date().timeIntervalSinceReferenceDate) {
                updateDateRange()
            }
        }
    }

    private var greetingHeader: some View {
        Text("Hello!")
            .font(.largeTitle)
            .fontWeight(.bold)
            .padding(.top, 20)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.leading)
    }

    private var medicinesLeftCard: some View {
        HStack {
            Text("Medicines left for today:")
            Spacer()
            Text("\(medicineStore.getDosesLeftForToday(for: selectedDate))")
                .font(.title2)
                .fontWeight(.bold)
        }
        .padding()
        .background(Color.white)
        .cornerRadius(15)
        .shadow(color: Color.black.opacity(0.1), radius: 5, x: 0, y: 2)
        .padding(.horizontal)
    }

    private var currentDateHeader: some View {
        Text(headerDateText)
            .font(.title2)
            .fontWeight(.bold)
            .padding(.vertical, 8)
            .frame(maxWidth: .infinity, alignment: .center)
            .padding(.horizontal)
    }

    private var medicineListScroll: some View {
        ScrollView {
            VStack(spacing: 15) {
                let scheduledDoses = medicineStore.getScheduledDoses(for: selectedDate)
                if scheduledDoses.isEmpty {
                    ContentUnavailableView("No medicines scheduled", systemImage: "pills.fill")
                        .padding(.top, 50)
                } else {
                    ForEach(scheduledDoses) { scheduledDose in
                        Button(action: {
                            self.selectedDose = scheduledDose
                        }) {
                            MedicineCardView(scheduledDose: scheduledDose, intakeDate: selectedDate, style: .homeView)
                        }
                        .buttonStyle(PlainButtonStyle())
                    }
                }
            }
            .padding(.horizontal)
            .padding(.bottom, 80)
        }
        
        .sheet(item: $selectedDose) { selectedDose in
            MedicineDetailView(medicine: selectedDose.medicine, selectedDate: selectedDate)
                .environmentObject(medicineStore)
        }
        .refreshable { }
    }


    private var floatingAddButton: some View {
        VStack {
            Spacer()
            HStack {
                Spacer()
                Button(action: {
                    showingAddMedicine = true
                }) {
                    Image(systemName: "plus.circle.fill")
                        .resizable()
                        .frame(width: 60, height: 60)
                        .foregroundColor(.blue)
                        .shadow(radius: 5)
                }
                .padding(.trailing, 20)
                .padding(.bottom, 20)
                .sheet(isPresented: $showingAddMedicine) {
                    AddMedicineView()
                        .environmentObject(medicineStore)
                }
            }
        }
    }

    private var dateScroller: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 15) {
                ForEach(dynamicDateRange, id: \.self) { date in
                    dateCell(for: date)
                }
            }
            .padding(.horizontal)
        }
    }

    private func dateCell(for date: Date) -> some View {
        VStack {
            Text(date.formatted(.dateTime.weekday(.abbreviated)))
                .font(.caption)
                .foregroundColor(dateForegroundColor(for: date))
            Text(date.formatted(.dateTime.day()))
                .font(.title2)
                .fontWeight(.medium)
                .foregroundColor(dateForegroundColor(for: date))
        }
        .frame(width: 50, height: 70)
        .background(RoundedRectangle(cornerRadius:10)
            .fill(dateBackgroundColor(for: date))
        )
        .onTapGesture {
            selectedDate = date
        }
    }

    private var headerDateText: String {
        let calendar = Calendar.current
        if calendar.isDateInToday(selectedDate) {
            return "Today"
        } else {
            return selectedDate.formatted(.dateTime.weekday(.abbreviated).month(.abbreviated).day())
        }
    }

    private func updateDateRange() {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        
        var dates: [Date] = []
        
        guard let startDate = calendar.date(byAdding: .day, value: -4, to: today) else {
            dynamicDateRange = []
            return
        }
        
        for i in 0..<9 {
            if let date = calendar.date(byAdding: .day, value: i, to: startDate) {
                dates.append(date)
            }
        }
        dynamicDateRange = dates
    }

    private func isToday(_ date: Date) -> Bool {
        Calendar.current.isDate(date, inSameDayAs: Date())
    }

    private func isDateSelected(_ date: Date) -> Bool {
        Calendar.current.isDate(selectedDate, inSameDayAs: date)
    }

    private func dateBackgroundColor(for date: Date) -> Color {
        if isDateSelected(date) {
            return .blue
        } else if isToday(date) {
            return Color.blue.opacity(0.3)
        } else {
            return Color.gray.opacity(0.1)
        }
    }

    private func dateForegroundColor(for date: Date) -> Color {
        if isDateSelected(date) {
            return .white
        } else {
            return .primary
        }
    }

    private func hasScheduledMedicines(for date: Date) -> Bool {
        !medicineStore.getScheduledDoses(for: date).isEmpty
    }
}

struct HomeView_Previews: PreviewProvider {
    static var previews: some View {
        HomeView()
            .environmentObject(MedicineStore())
    }
}
