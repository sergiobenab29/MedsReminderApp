//
//  MedicineCardView.swift
//  MedsReminder
//
//  Created by Sergio Benavides Bendezú on 7/20/25.
//


import SwiftUI

enum MedicineCardStyle: CaseIterable, Identifiable {
    case homeView
    case detailView

    var id: Self { self }
}

struct MedicineCardView: View {
    @EnvironmentObject var medicineStore: MedicineStore
    let scheduledDose: ScheduledDose
    let intakeDate: Date
    let style: MedicineCardStyle
    
    @State private var currentDoseStatus: DoseStatus = .none

    var body: some View {
        HStack {
            Rectangle()
                .fill(indicatorColor)
                .frame(width: 8)
                .cornerRadius(4)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(scheduledDose.medicine.name)
                    .font(.headline)
                    .fontWeight(.semibold)
                    .foregroundColor(.primary)
                
                Text("Dose: \(scheduledDose.medicine.dose ?? "N/A")")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                
                if scheduledDose.medicine.isStockTrackingEnabled {
                    Text("Stock: \(stockDisplay)")
                        .font(.footnote)
                        .foregroundColor(stockColor)
                } else {
                    Text("Stock tracking disabled")
                        .font(.footnote)
                        .foregroundColor(.secondary)
                }
            }
            Spacer()
            
            VStack(alignment: .trailing, spacing: 5) {
                Text(scheduledDose.scheduledTime, style: .time)
                    .font(.title2)
                    .fontWeight(.bold)
                
                Text(currentDoseStatus.description)
                    .font(.caption)
                    .fontWeight(.semibold)
                    .foregroundColor(statusTextColor)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 3)
                    .background(statusBackgroundColor)
                    .cornerRadius(5)
                
                if style == .homeView {
                    HStack(spacing: 8) {
                        Button(action: {
                            toggleDoseStatus(.taken)
                        }) {
                            Text("Take")
                                .font(.caption)
                                .padding(.vertical, 8)
                                .padding(.horizontal, 12)
                                .background(currentDoseStatus == .taken ? .blue : .gray)
                                .foregroundColor(.white)
                                .cornerRadius(8)
                        }
                        .buttonStyle(PlainButtonStyle())

                        Button(action: {
                            toggleDoseStatus(.omitted)
                        }) {
                            Text("Omit")
                                .font(.caption)
                                .padding(.vertical, 8)
                                .padding(.horizontal, 12)
                                .background(currentDoseStatus == .omitted ? .blue : .gray)
                                .foregroundColor(.white)
                                .cornerRadius(8)
                        }
                        .buttonStyle(PlainButtonStyle())
                    }
                } else {
                    Menu {
                        Button("Taken") {
                            medicineStore.recordDoseStatus(medicine: scheduledDose.medicine, scheduledTime: scheduledDose.scheduledTime, on: intakeDate, status: .taken)
                        }
                        Button("Omitted") {
                            medicineStore.recordDoseStatus(medicine: scheduledDose.medicine, scheduledTime: scheduledDose.scheduledTime, on: intakeDate, status: .omitted)
                        }
                        Button("Missed") {
                            medicineStore.recordDoseStatus(medicine: scheduledDose.medicine, scheduledTime: scheduledDose.scheduledTime, on: intakeDate, status: .missed)
                        }
                        if currentDoseStatus != .none {
                            Button("Clear Status", role: .destructive) {
                                medicineStore.recordDoseStatus(medicine: scheduledDose.medicine, scheduledTime: scheduledDose.scheduledTime, on: intakeDate, status: .none)
                            }
                        }
                    } label: {
                        Text("Edit Status")
                            .font(.caption)
                            .padding(.vertical, 8)
                            .padding(.horizontal, 12)
                            .background(Color.blue)
                            .foregroundColor(.white)
                            .cornerRadius(8)
                    }
                    .buttonStyle(PlainButtonStyle())
                }
            }
        }
        .padding()
        .background(cardBackgroundColor)
        .cornerRadius(10)
        .shadow(radius: 2)
        .onAppear {
            self.currentDoseStatus = medicineStore.getDoseStatus(for: scheduledDose.medicine, at: scheduledDose.scheduledTime, on: intakeDate)
        }
        .onChange(of: medicineStore.intakeLogs) { _, _ in
            self.currentDoseStatus = medicineStore.getDoseStatus(for: scheduledDose.medicine, at: scheduledDose.scheduledTime, on: intakeDate)
        }
    }

    private func toggleDoseStatus(_ status: DoseStatus) {
        let oldStatus = currentDoseStatus
        let newStatus: DoseStatus
            
        if oldStatus == status {
            newStatus = .none
        } else {
            newStatus = status
        }
            
        medicineStore.recordDoseStatus(medicine: scheduledDose.medicine, scheduledTime: scheduledDose.scheduledTime, on: intakeDate, status: newStatus)
    }

    private var stockDisplay: String {
        guard let currentStock = scheduledDose.medicine.currentStock else { return "N/A" }
        if let threshold = scheduledDose.medicine.lowStockThreshold, currentStock <= threshold {
            return "\(currentStock) Need Refill Soon!"
        }
        return "\(currentStock)"
    }

    private var stockColor: Color {
        guard let currentStock = scheduledDose.medicine.currentStock else { return .secondary }
        if let threshold = scheduledDose.medicine.lowStockThreshold, currentStock <= threshold {
            return .red
        }
        return .secondary
    }
    
    private var indicatorColor: Color {
        let calendar = Calendar.current
        let scheduledDateTime = calendar.date(bySettingHour: calendar.component(.hour, from: scheduledDose.scheduledTime), minute: calendar.component(.minute, from: scheduledDose.scheduledTime), second: 0, of: intakeDate)!

        if scheduledDateTime <= Date() {
            switch currentDoseStatus {
            case .taken: return .green
            case .omitted: return .gray
            case .missed: return .red
            case .none:
                return medicineStore.getDoseStatus(for: scheduledDose.medicine, at: scheduledDose.scheduledTime, on: intakeDate) == .missed ? .red : .clear
            }
        } else {
            return .clear
        }
    }

    private var cardBackgroundColor: Color {
        let calendar = Calendar.current
        let scheduledDateTime = calendar.date(bySettingHour: calendar.component(.hour, from: scheduledDose.scheduledTime), minute: calendar.component(.minute, from: scheduledDose.scheduledTime), second: 0, of: intakeDate)!

        if scheduledDateTime <= Date() {
            switch currentDoseStatus {
            case .taken: return Color.green.opacity(0.1)
            case .omitted: return Color.gray.opacity(0.1)
            case .missed: return Color.red.opacity(0.1)
            case .none:
                return medicineStore.getDoseStatus(for: scheduledDose.medicine, at: scheduledDose.scheduledTime, on: intakeDate) == .missed ? Color.red.opacity(0.1) : .white
            }
        } else {
            return .white
        }
    }

    private var statusTextColor: Color {
        switch currentDoseStatus {
        case .taken, .omitted, .missed: return .white
        case .none:
            let calendar = Calendar.current
            let scheduledDateTime = calendar.date(bySettingHour: calendar.component(.hour, from: scheduledDose.scheduledTime), minute: calendar.component(.minute, from: scheduledDose.scheduledTime), second: 0, of: intakeDate)!
            return (scheduledDateTime < Date() && medicineStore.getDoseStatus(for: scheduledDose.medicine, at: scheduledDose.scheduledTime, on: intakeDate) == .missed) ? .white : .primary
        }
    }

    private var statusBackgroundColor: Color {
        switch currentDoseStatus {
        case .taken: return .green
        case .omitted: return .gray
        case .missed: return .red
        case .none:
            let calendar = Calendar.current
            let scheduledDateTime = calendar.date(bySettingHour: calendar.component(.hour, from: scheduledDose.scheduledTime), minute: calendar.component(.minute, from: scheduledDose.scheduledTime), second: 0, of: intakeDate)!
            return (scheduledDateTime < Date() && medicineStore.getDoseStatus(for: scheduledDose.medicine, at: scheduledDose.scheduledTime, on: intakeDate) == .missed) ? .red : .clear
        }
    }
}

struct MedicineCardView_Previews: PreviewProvider {
    static var previews: some View {
        let mockMedicine = Medicine(
            name: "Paracetamol",
            dose: "500mg",
            isStockTrackingEnabled: true,
            currentStock: 20,
            dailyDosageAmount: 2,
            scheduledTimes: [
                Calendar.current.date(bySettingHour: 9 , minute: 0 , second: 0, of: Date())!,
                Calendar.current.date(bySettingHour: 18, minute: 0, second: 0, of: Date())!
            ],
            lowStockThreshold: 5,
            selectedDaysOfWeek: DayOfWeek.allCases
        )
            
        let mockScheduledDose = ScheduledDose(medicine: mockMedicine, scheduledTime: Calendar.current.date(bySettingHour: 9, minute: 0, second: 0, of: Date())!)
            
        let mockMedicine2 = Medicine(
            name: "Ibuprofen",
            dose: "200mg",
            isStockTrackingEnabled: false,
            currentStock: 1,
            dailyDosageAmount: 1,
            scheduledTimes: [
                Calendar.current.date(bySettingHour: 8 , minute: 0 , second: 0, of: Date())!,
                Calendar.current.date(bySettingHour: 18, minute: 0, second: 0, of: Date())!
            ],
            lowStockThreshold: 5,
            selectedDaysOfWeek: DayOfWeek.allCases
        )
        let mockScheduledDose2 = ScheduledDose(medicine: mockMedicine2, scheduledTime: Calendar.current.date(bySettingHour: 8, minute: 0, second: 0, of: Date())!)

        VStack(spacing: 15) {
            MedicineCardView(scheduledDose: mockScheduledDose, intakeDate: Date(), style: .homeView)
                .environmentObject(MedicineStore())
                .previewLayout(.sizeThatFits)
                .padding()
                
            MedicineCardView(scheduledDose: mockScheduledDose2, intakeDate: Date(), style: .detailView)
                .environmentObject(MedicineStore())
                .previewLayout(.sizeThatFits)
                .padding()
        }
    }
}
