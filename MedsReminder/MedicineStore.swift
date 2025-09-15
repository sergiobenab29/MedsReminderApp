//
//  MedicineStore.swift
//  MedsReminder
//
//  Created by Sergio Benavides Bendezú on 7/19/25.
//

import Foundation
import Combine

class MedicineStore: ObservableObject {
    @Published var medicines: [Medicine]
    @Published var intakeLogs: [IntakeLog]

    private static let userDefaultsMedicinesKey = "medicines"
    private static let userDefaultsIntakeLogsKey = "intakeLogs"

    init() {
        self.medicines = MedicineStore.loadMedicines()
        self.intakeLogs = MedicineStore.loadIntakeLogs()
    }

    func addMedicine(_ medicine: Medicine) {
        medicines.append(medicine)
        saveMedicines()
    }

    func updateMedicine(_ updatedMedicine: Medicine) {
        if let index = medicines.firstIndex(where: { $0.id == updatedMedicine.id }) {
            medicines[index] = updatedMedicine
            saveMedicines()
        }
    }

    func deleteMedicine(id: UUID) {
        medicines.removeAll(where: { $0.id == id })
        intakeLogs.removeAll(where: { $0.medicineID == id })
        saveMedicines()
        saveIntakeLogs()
    }

    func decreaseStock(for medicineID: UUID) {
        if let index = medicines.firstIndex(where: { $0.id == medicineID }) {
            if medicines[index].isStockTrackingEnabled,
               let currentStock = medicines[index].currentStock,
               currentStock > 0 {
                medicines[index].currentStock = currentStock - 1
                saveMedicines()
            }
        }
    }
    
    func increaseStock(for medicineID: UUID) {
        if let index = medicines.firstIndex(where: { $0.id == medicineID }) {
            if medicines[index].isStockTrackingEnabled,
               let currentStock = medicines[index].currentStock {
                medicines[index].currentStock = currentStock + 1
                saveMedicines()
            }
        }
    }

    func recordDoseStatus(medicine: Medicine, scheduledTime: Date, on intakeDate: Date, status: DoseStatus) {
        let calendar = Calendar.current
        let todayStartOfDay = calendar.startOfDay(for: intakeDate)
            
        var oldStatus: DoseStatus = .none
        var existingLogIndex: Int?
            
        if let index = intakeLogs.firstIndex(where: {
            $0.medicineID == medicine.id &&
            calendar.isDate($0.scheduledTime, equalTo: scheduledTime, toGranularity: .minute) &&
            calendar.isDate($0.intakeDate, inSameDayAs: todayStartOfDay)
        }) {
            existingLogIndex = index
            oldStatus = intakeLogs[index].status
        }

        if let index = existingLogIndex {
            if status == .none {
                intakeLogs.remove(at: index)
            } else {
                intakeLogs[index].status = status
                intakeLogs[index].actualInteractionTime = Date()
            }
        } else if status != .none {
            let newLog = IntakeLog(medicineID: medicine.id, scheduledTime: scheduledTime, actualInteractionTime: Date(), status: status, intakeDate: intakeDate)
            intakeLogs.append(newLog)
        }

        if medicine.isStockTrackingEnabled {
            if status == .taken && oldStatus != .taken {
                decreaseStock(for: medicine.id)
            } else if status != .taken && oldStatus == .taken {
                increaseStock(for: medicine.id)
            }
        }
            
        saveIntakeLogs()
    }
    
    func removeDoseStatus(for medicine: Medicine, at scheduledTime: Date, on date: Date) {
        let calendar = Calendar.current
        let queryDateStartOfDay = calendar.startOfDay(for: date)

        intakeLogs.removeAll { log in
            log.medicineID == medicine.id &&
            calendar.isDate(log.scheduledTime, equalTo: scheduledTime, toGranularity: .minute) &&
            calendar.isDate(log.intakeDate, inSameDayAs: queryDateStartOfDay)
        }
        saveIntakeLogs()
    }
    
    func getDoseStatus(for medicine: Medicine, at scheduledTime: Date, on date: Date) -> DoseStatus {
        let calendar = Calendar.current
        let queryDateStartOfDay = calendar.startOfDay(for: date)
            
        if let log = intakeLogs.first(where: {
            $0.medicineID == medicine.id &&
            calendar.isDate($0.scheduledTime, equalTo: scheduledTime, toGranularity: .minute) &&
            calendar.isDate($0.intakeDate, inSameDayAs: queryDateStartOfDay)
        }) {
            return log.status
        }
            
        let scheduledDateTime = calendar.date(bySettingHour: calendar.component(.hour, from: scheduledTime), minute: calendar.component(.minute, from: scheduledTime), second: 0, of: date)!

        if scheduledDateTime < Date() {
            return .missed
        }
            
        return .none
    }

    func getDosesLeftForToday(for date: Date) -> Int {
        let calendar = Calendar.current
            
        var remainingCount = 0
            
        for medicine in medicines {
            if medicine.selectedDaysOfWeek.contains(where: { $0.rawValue == calendar.component(.weekday, from: date) }) {
                for scheduledTime in medicine.scheduledTimes {
                    let doseStatus = getDoseStatus(for: medicine, at: scheduledTime, on: date)
                    if doseStatus == .none {
                        let scheduledDateTime = calendar.date(bySettingHour: calendar.component(.hour, from: scheduledTime), minute: calendar.component(.minute, from: scheduledTime), second: 0, of: date)!
                        if scheduledDateTime >= Date() {
                            remainingCount += 1
                        }
                    }
                }
            }
        }
        return remainingCount
    }
    
    func getScheduledDoses(for date: Date) -> [ScheduledDose] {
        let calendar = Calendar.current
        let currentWeekdayRawValue = calendar.component(.weekday, from: date)
        let startOfDayForDate = calendar.startOfDay(for: date)
            
        var doses: [ScheduledDose] = []
            
        for medicine in medicines {
            guard medicine.creationDate <= startOfDayForDate else {
                continue
            }

            if medicine.selectedDaysOfWeek.contains(where: { $0.rawValue == currentWeekdayRawValue }) {
                for time in medicine.scheduledTimes.sorted() {
                    doses.append(ScheduledDose(medicine: medicine, scheduledTime: time))
                }
            }
        }
        return doses.sorted { $0.scheduledTime < $1.scheduledTime }
    }
    
    func getDailyIntakeStatus(for date: Date) -> DoseStatus {
        let calendar = Calendar.current
            
        let scheduledDoses = getScheduledDoses(for: date)
            
        guard !scheduledDoses.isEmpty else {
            return .none
        }
            
        var allTaken = true
        var anyMissed = false
        var anyPending = false
            
        for scheduledDose in scheduledDoses {
            let status = getDoseStatus(for: scheduledDose.medicine, at: scheduledDose.scheduledTime, on: date)
            
            if status == .missed {
                anyMissed = true
                allTaken = false
            } else if status == .none {
                let scheduledDateTime = calendar.date(bySettingHour: calendar.component(.hour, from: scheduledDose.scheduledTime), minute: calendar.component(.minute, from: scheduledDose.scheduledTime), second: 0, of: date)!
                        
                if scheduledDateTime < Date() && calendar.isDate(date, inSameDayAs: Date()) {
                    anyMissed = true
                    allTaken = false
                } else if scheduledDateTime < Date() && !calendar.isDate(date, inSameDayAs: Date()) {
                    anyMissed = true
                    allTaken = false
                } else {
                    anyPending = true
                }
            } else if status == .omitted {
                allTaken = false
            }
        }
            
        if anyMissed {
            return .missed
        } else if allTaken && !anyPending {
            return .taken
        } else {
            return .none
        }
    }
    
    private func saveMedicines() {
        if let encoded = try? JSONEncoder().encode(medicines) {
            UserDefaults.standard.set(encoded, forKey: MedicineStore.userDefaultsMedicinesKey)
        }
    }

    private static func loadMedicines() -> [Medicine] {
        if let savedMedicinesData = UserDefaults.standard.data(forKey: MedicineStore.userDefaultsMedicinesKey) {
            if let decodedMedicines = try? JSONDecoder().decode([Medicine].self, from: savedMedicinesData) {
                return decodedMedicines
            }
        }
        return []
    }
    
    private func saveIntakeLogs() {
        if let encoded = try? JSONEncoder().encode(intakeLogs) {
            UserDefaults.standard.set(encoded, forKey: MedicineStore.userDefaultsIntakeLogsKey)
        }
    }
    
    private static func loadIntakeLogs() -> [IntakeLog] {
        if let savedLogsData = UserDefaults.standard.data(forKey: MedicineStore.userDefaultsIntakeLogsKey) {
            if let decodedLogs = try? JSONDecoder().decode([IntakeLog].self, from: savedLogsData) {
                return decodedLogs
            }
        }
        return []
    }
}
