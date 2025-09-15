//
//  CalendarView.swift
//  MedsReminder
//
//  Created by Sergio Benavides Bendezú on 7/19/25.
//

import SwiftUI

struct CalendarView: View {
    @EnvironmentObject var medicineStore: MedicineStore
    @State private var selectedDate: Date = Date()
    @State private var currentMonth: Date = Date()
    @State private var showingMedicineListForDay = false

    private let calendar = Calendar.current
    private let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMMM yyyy"
        return formatter
    }()

    var body: some View {
        ZStack {
            Color("lightBlue")
                .edgesIgnoringSafeArea(.all)

            VStack {
                calendarHeader
                dayLabels
                calendarGrid
                
                Spacer()
                
                VStack(alignment: .leading, spacing: 10) {
                    Text("Medicines for \(selectedDate, formatter: dateFormatterForSelectedDay):")
                        .font(.headline)
                        .padding(.horizontal)
                    
                    ScrollView {
                        VStack(spacing: 10) {
                            let scheduledDoses = medicineStore.getScheduledDoses(for: selectedDate)
                            
                            if scheduledDoses.isEmpty {
                                Text("No medicines scheduled for this day.")
                                    .foregroundColor(.gray)
                                    .padding(.top, 20)
                            } else {
                                ForEach(scheduledDoses) { scheduledDose in
                                    MedicineCardView(scheduledDose: scheduledDose, intakeDate: selectedDate, style: .detailView)
                                }
                            }
                        }
                        .padding(.horizontal)
                    }
                }
                .padding(.top, 20)
            }
        }
        .navigationTitle("")
        .navigationBarHidden(true)
    }

    private var calendarHeader: some View {
        HStack {
            Button(action: {
                changeMonth(by: -1)
            }) {
                Image(systemName: "chevron.left")
                    .font(.title2)
                    .foregroundColor(.primary)
            }
            Spacer()
            Text(dateFormatter.string(from: currentMonth))
                .font(.title2)
                .fontWeight(.bold)
            Spacer()
            Button(action: {
                changeMonth(by: 1)
            }) {
                Image(systemName: "chevron.right")
                    .font(.title2)
                    .foregroundColor(.primary)
            }
        }
        .padding()
    }

    private var dayLabels: some View {
        HStack {
            ForEach(calendar.shortWeekdaySymbols, id: \.self) { weekday in
                Text(weekday)
                    .font(.caption)
                    .fontWeight(.bold)
                    .frame(maxWidth: .infinity)
            }
        }
        .padding(.horizontal)
    }

    private var calendarGrid: some View {
        LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 7), spacing: 10) {
            ForEach(fetchDates()) { dateItem in
                DayCellView(dateItem: dateItem, selectedDate: $selectedDate)
                    .environmentObject(medicineStore)
                    .onTapGesture {
                        selectedDate = dateItem.date
                    }
            }
        }
        .padding(.horizontal)
    }

    private func fetchDates() -> [DateItem] {
        var dateItems: [DateItem] = []
        let components = calendar.dateComponents([.year, .month], from: currentMonth)
        
        guard let startOfMonth = calendar.date(from: components) else { return [] }
        
        let firstWeekday = calendar.component(.weekday, from: startOfMonth)
        
        let offset = (firstWeekday - calendar.firstWeekday + 7) % 7
        
        guard let startOfGrid = calendar.date(byAdding: .day, value: -offset, to: startOfMonth) else { return [] }
        
        for i in 0..<42 {
            guard let date = calendar.date(byAdding: .day, value: i, to: startOfGrid) else { continue }
            let isCurrentMonth = calendar.isDate(date, equalTo: currentMonth, toGranularity: .month)
            dateItems.append(DateItem(date: date, isCurrentMonth: isCurrentMonth))
        }
        return dateItems
    }

    private func changeMonth(by months: Int) {
        if let newMonth = calendar.date(byAdding: .month, value: months, to: currentMonth) {
            currentMonth = newMonth
        }
    }
    
    private var dateFormatterForSelectedDay: DateFormatter {
        let formatter = DateFormatter()
        formatter.dateStyle = .long
        formatter.timeStyle = .none
        return formatter
    }
}

struct DayCellView: View {
    @EnvironmentObject var medicineStore: MedicineStore
    let dateItem: DateItem
    @Binding var selectedDate: Date
    
    var isToday: Bool {
        Calendar.current.isDateInToday(dateItem.date)
    }
    
    var isSelected: Bool {
        Calendar.current.isDate(dateItem.date, inSameDayAs: selectedDate)
    }
    
    var areAllScheduledDosesCompleted: Bool {
        let scheduledDoses = medicineStore.getScheduledDoses(for: dateItem.date)
        guard !scheduledDoses.isEmpty else { return false }

        for scheduledDose in scheduledDoses {
            let status = medicineStore.getDoseStatus(for: scheduledDose.medicine, at: scheduledDose.scheduledTime, on: dateItem.date)
            if status != .taken && status != .omitted {
                return false
            }
        }
        return true
    }

    var hasMissedDoses: Bool {
        let scheduledDoses = medicineStore.getScheduledDoses(for: dateItem.date)
        guard !scheduledDoses.isEmpty else { return false }

        if dateItem.date > Date() { return false }

        for scheduledDose in scheduledDoses {
            let scheduledDateTime = Calendar.current.date(bySettingHour: Calendar.current.component(.hour, from: scheduledDose.scheduledTime), minute: Calendar.current.component(.minute, from: scheduledDose.scheduledTime), second: 0, of: dateItem.date)!
            
            if scheduledDateTime < Date() && medicineStore.getDoseStatus(for: scheduledDose.medicine, at: scheduledDose.scheduledTime, on: dateItem.date) == .none {
                return true
            }
            if medicineStore.getDoseStatus(for: scheduledDose.medicine, at: scheduledDose.scheduledTime, on: dateItem.date) == .missed {
                return true
            }
        }
        return false
    }

    var cellFillColor: Color {
        if !dateItem.isCurrentMonth {
            return Color.gray.opacity(0.1)
        } else {
            let hasMedicines = !medicineStore.getScheduledDoses(for: dateItem.date).isEmpty

            if hasMedicines {
                if areAllScheduledDosesCompleted {
                    return .green
                } else if hasMissedDoses {
                    return .red
                } else {
                    return .white
                }
            } else {
                return Color.gray.opacity(0.2)
            }
        }
    }

    var textColor: Color {
        if isSelected {
            return .primary
        } else if !dateItem.isCurrentMonth {
            return .gray
        } else {
            if isToday {
                return .blue
            } else {
                return .primary
            }
        }
    }
    
    var textFontWeight: Font.Weight {
        if isToday {
            return .bold
        } else {
            return .medium
        }
    }

    var body: some View {
        VStack {
            Text(dateItem.date.formatted(.dateTime.day()))
                .font(.headline)
                .fontWeight(textFontWeight)
        }
        .frame(width: 40, height: 40)
        .background(
            RoundedRectangle(cornerRadius: 10)
                .fill(cellFillColor)
                .strokeBorder(isSelected ? .blue : .clear, lineWidth: isSelected ? 2 : 0)
        )
        .foregroundColor(textColor)
        .opacity(dateItem.isCurrentMonth ? 1.0 : 0.6)
    }
}

struct DateItem: Identifiable {
    let id = UUID()
    let date: Date
    let isCurrentMonth: Bool
}

struct CalendarView_Previews: PreviewProvider {
    static var previews: some View {
        CalendarView()
            .environmentObject(MedicineStore())
    }
}
