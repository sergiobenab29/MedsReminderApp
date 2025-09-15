//
//  Medicines.swift
//  MedsReminder
//
//  Created by Sergio Benavides Bendezú on 7/19/25.
//
import Foundation
import SwiftUI

enum DayOfWeek: Int, CaseIterable, Codable, Identifiable, Comparable {
    case sunday = 1
    case monday = 2
    case tuesday = 3
    case wednesday = 4
    case thursday = 5
    case friday = 6
    case saturday = 7
    
    var id: Int { self.rawValue }
    
    var shortName: String {
        switch self {
        case .sunday: return "Sun"
        case .monday: return "Mon"
        case .tuesday: return "Tue"
        case .wednesday: return "Wed"
        case .thursday: return "Thu"
        case .friday: return "Fri"
        case .saturday: return "Sat"
        }
    }
    
    var calendarWeekdayValue: Int {
        return self.rawValue
    }
    
    static func < (lhs: DayOfWeek, rhs: DayOfWeek) -> Bool {
        lhs.rawValue < rhs.rawValue
    }
}

enum DoseStatus: String, Codable, CaseIterable, Identifiable, CustomStringConvertible {
    case none
    case taken
    case omitted
    case missed

    var id: String { self.rawValue }

    var displayName: String {
        switch self {
        case .none: return "Pending"
        case .taken: return "Taken"
        case .omitted: return "Omitted"
        case .missed: return "Missed"
        }
    }
    
    var description: String {
        displayName
    }
    
    var color: Color {
        switch self {
        case .none: return Color.gray.opacity(0.2)
        case .taken: return Color.blue
        case .omitted: return Color.blue
        case .missed: return Color.gray
        }
    }
    
    var foregroundColor: Color {
        switch self {
        case .none: return .primary
        case .taken, .omitted: return .white
        case .missed: return .primary
        }
    }
}

struct Medicine: Identifiable, Codable, Equatable {
    let id: UUID
    var name: String
    var dose: String?
    var isStockTrackingEnabled: Bool
    var currentStock: Int?
    var dailyDosageAmount: Int
    var scheduledTimes: [Date]
    var lastRecordedIntakeDate: Date?
    var lowStockThreshold: Int?
    
    var selectedDaysOfWeek: [DayOfWeek]
    var creationDate: Date

    init(id: UUID = UUID(),
         name: String,
         dose: String?,
         isStockTrackingEnabled: Bool,
         currentStock: Int?,
         dailyDosageAmount: Int,
         scheduledTimes: [Date],
         lastRecordedIntakeDate: Date? = nil,
         lowStockThreshold: Int?,
         selectedDaysOfWeek: [DayOfWeek],
         creationDate: Date = Date()
    ) {
        self.id = id
        self.name = name
        self.dose = dose
        self.isStockTrackingEnabled = isStockTrackingEnabled
        self.currentStock = currentStock
        self.dailyDosageAmount = dailyDosageAmount
        self.scheduledTimes = scheduledTimes
        self.lastRecordedIntakeDate = lastRecordedIntakeDate
        self.lowStockThreshold = lowStockThreshold
        self.selectedDaysOfWeek = selectedDaysOfWeek
        self.creationDate = creationDate
    }
    
    func doseAmountAsDouble(for doseString: String) -> Double? {
        let numbers = doseString.components(separatedBy: CharacterSet.decimalDigits.inverted)
                                .compactMap { Double($0) }
        return numbers.first
    }
}

struct ScheduledDose: Identifiable, Equatable {
    let id = UUID()
    let medicine: Medicine
    let scheduledTime: Date
    
    static func == (lhs: ScheduledDose, rhs: ScheduledDose) -> Bool {
        lhs.id == rhs.id
    }
}


