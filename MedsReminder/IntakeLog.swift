//
//  IntakeLog.swift
//  MedsReminder
//
//  Created by Sergio Benavides Bendezú on 7/20/25.
//

import Foundation

struct IntakeLog: Identifiable, Codable, Equatable { 
    let id: UUID
    let medicineID: UUID
    let scheduledTime: Date
    var actualInteractionTime: Date?
    var status: DoseStatus
    let intakeDate: Date

    init(id: UUID = UUID(), medicineID: UUID, scheduledTime: Date, actualInteractionTime: Date?, status: DoseStatus, intakeDate: Date) {
        self.id = id
        self.medicineID = medicineID
        self.scheduledTime = scheduledTime
        self.actualInteractionTime = actualInteractionTime
        self.status = status
        self.intakeDate = intakeDate
    }
}
