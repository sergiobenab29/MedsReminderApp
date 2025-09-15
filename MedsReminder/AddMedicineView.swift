//
//  AddMedicineView.swift
//  MedsReminder
//
//  Created by Sergio Benavides Bendezú on 7/20/25.
//

import SwiftUI

struct AddMedicineView: View {
    @EnvironmentObject var medicineStore: MedicineStore
    @Environment(\.dismiss) var dismiss

    @State private var name: String = ""
    @State private var dose: String = ""
    @State private var isStockTrackingEnabled: Bool = false
    @State private var currentStock: String = ""
    @State private var dailyDosageAmount: String = ""
    @State private var selectedScheduledTimes: [Date] = [Date()]
    @State private var lowStockThreshold: String = ""
    @State private var selectedDaysOfWeek: [DayOfWeek] = DayOfWeek.allCases

    var medicineToEdit: Medicine?

    init(medicineToEdit: Medicine? = nil) {
        self.medicineToEdit = medicineToEdit
        _name = State(initialValue: medicineToEdit?.name ?? "")
        _dose = State(initialValue: medicineToEdit?.dose ?? "")
        _isStockTrackingEnabled = State(initialValue: medicineToEdit?.isStockTrackingEnabled ?? false)
        
        _currentStock = State(initialValue: medicineToEdit?.currentStock.map(String.init) ?? "")
        
        _dailyDosageAmount = State(initialValue: medicineToEdit != nil ? String(medicineToEdit!.dailyDosageAmount) : "")
        
        _lowStockThreshold = State(initialValue: medicineToEdit?.lowStockThreshold.map(String.init) ?? "")

        _selectedScheduledTimes = State(initialValue: medicineToEdit?.scheduledTimes ?? [Date()])
        _selectedDaysOfWeek = State(initialValue: medicineToEdit?.selectedDaysOfWeek ?? DayOfWeek.allCases)
    }

    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Medicine Details")) {
                    TextField("Medicine Name", text: $name)
                    TextField("Dose (e.g., 500mg, 1 tablet)", text: $dose)
                }

                Section(header: Text("Dosage & Schedule")) {
                    TextField("Daily Dosage Amount (1 tablet, 1 drop)", text: $dailyDosageAmount)
                        .keyboardType(.numberPad)
                       
                        .onChange(of: dailyDosageAmount) { oldValue, newAmount in
                            let parsedAmount = Int(newAmount) ?? 0
                            if parsedAmount > selectedScheduledTimes.count {
                                for _ in 0..<(parsedAmount - selectedScheduledTimes.count) {
                                    selectedScheduledTimes.append(Date())
                                }
                            } else if parsedAmount < selectedScheduledTimes.count {
                                selectedScheduledTimes.removeLast(selectedScheduledTimes.count - parsedAmount)
                            }
                            if parsedAmount > 0 && selectedScheduledTimes.isEmpty {
                                selectedScheduledTimes.append(Date())
                            } else if parsedAmount == 0 && !selectedScheduledTimes.isEmpty {
                                selectedScheduledTimes.removeAll()
                            }
                        }

                    ForEach(selectedScheduledTimes.indices, id: \.self) { index in
                        HStack {
                            DatePicker("Scheduled Time \(index + 1)", selection: $selectedScheduledTimes[index], displayedComponents: .hourAndMinute)
                            if selectedScheduledTimes.count > (Int(dailyDosageAmount) ?? 0) && selectedScheduledTimes.count > 1 {
                                Button(role: .destructive) {
                                    selectedScheduledTimes.remove(at: index)
                                } label: {
                                    Image(systemName: "minus.circle.fill")
                                        .foregroundColor(.red)
                                }
                            }
                        }
                    }
                    
                    if (Int(dailyDosageAmount) ?? 0) > 0 {
                         Button("Add Another Time") {
                             selectedScheduledTimes.append(Date())
                         }
                         .disabled(selectedScheduledTimes.count >= 6)
                    }
                   
                }

                Section(header: Text("Stock Tracking")) {
                    Toggle("Enable Stock Tracking", isOn: $isStockTrackingEnabled)
                    
                    if isStockTrackingEnabled {
                        TextField("Current Stock", text: $currentStock)
                            .keyboardType(.numberPad)
                        TextField("Remind me when stock drops below", text: $lowStockThreshold)
                            .keyboardType(.numberPad)
                    } else {
                        Text("Enable stock tracking to manage current stock and set thresholds.")
                            .font(.footnote)
                            .foregroundColor(.gray)
                    }
                }

                Section(header: Text("Days of Week")) {
                    FlowLayout(alignment: .leading, spacing: 10) {
                        ForEach(DayOfWeek.allCases.sorted(), id: \.self) { day in
                            Toggle(day.shortName, isOn: Binding(
                                get: { selectedDaysOfWeek.contains(day) },
                                set: { isOn in
                                    if isOn {
                                        selectedDaysOfWeek.append(day)
                                    } else {
                                        selectedDaysOfWeek.removeAll(where: { $0 == day })
                                    }
                                }
                            ))
                            .toggleStyle(.button)
                            .buttonStyle(.bordered)
                            .tint(selectedDaysOfWeek.contains(day) ? .blue : .gray)
                        }
                    }
                }
            }
            .navigationTitle(medicineToEdit == nil ? "Add New Medicine" : "Edit Medicine")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        saveMedicine()
                        dismiss()
                    }
                    .disabled(!isFormValid)
                }
            }
        }
    }

    var isFormValid: Bool {
        !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
        (Int(dailyDosageAmount) ?? 0) > 0 &&
        (selectedScheduledTimes.count == (Int(dailyDosageAmount) ?? 0)) &&
        (selectedScheduledTimes.count > 0) &&
        (!isStockTrackingEnabled || (Int(currentStock) != nil && Int(lowStockThreshold) != nil)) &&
        !selectedDaysOfWeek.isEmpty
    }

    private func saveMedicine() {
        let newOrUpdatedMedicine = Medicine(
            id: medicineToEdit?.id ?? UUID(),
            name: name,
            dose: dose.isEmpty ? nil : dose,
            isStockTrackingEnabled: isStockTrackingEnabled,
            currentStock: Int(currentStock),
            dailyDosageAmount: Int(dailyDosageAmount) ?? 1,
            // REMOVE this line: dosesTakenToday: medicineToEdit?.dosesTakenToday ?? 0,
            scheduledTimes: selectedScheduledTimes.sorted(),
            lastRecordedIntakeDate: medicineToEdit?.lastRecordedIntakeDate,
            lowStockThreshold: Int(lowStockThreshold),
            selectedDaysOfWeek: selectedDaysOfWeek
        )

        if medicineToEdit != nil {
            medicineStore.updateMedicine(newOrUpdatedMedicine)
        } else {
            medicineStore.addMedicine(newOrUpdatedMedicine)
        }
    }
}

struct FlowLayout: Layout {
    var alignment: Alignment = .leading
    var spacing: CGFloat = 10

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let containerWidth = proposal.width ?? 0
        let sizes = subviews.map { $0.sizeThatFits(.infinity) }

        var currentRowWidth: CGFloat = 0
        var totalHeight: CGFloat = 0
        var currentRowHeight: CGFloat = 0

        for size in sizes {
            if currentRowWidth + size.width + (currentRowWidth > 0 ? spacing : 0) <= containerWidth {
                currentRowWidth += (currentRowWidth > 0 ? spacing : 0) + size.width
                currentRowHeight = max(currentRowHeight, size.height)
            } else {
                totalHeight += currentRowHeight + spacing
                currentRowWidth = size.width
                currentRowHeight = size.height
            }
        }
        totalHeight += currentRowHeight

        return CGSize(width: containerWidth, height: totalHeight)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let containerWidth = bounds.width
        var currentRowX: CGFloat = bounds.minX
        var currentRowY: CGFloat = bounds.minY
        var currentRowHeight: CGFloat = 0
        var currentRowSubviews: [LayoutSubviews.Element] = []

        for subview in subviews {
            let subviewSize = subview.sizeThatFits(.infinity)

            if currentRowX + subviewSize.width + (currentRowX > bounds.minX ? spacing : 0) <= bounds.maxX {
                currentRowX += (currentRowX > bounds.minX ? spacing : 0) + subviewSize.width
                currentRowHeight = max(currentRowHeight, subviewSize.height)
                currentRowSubviews.append(subview)
            } else {
                placeRow(currentRowSubviews, currentRowY: currentRowY, currentRowHeight: currentRowHeight, containerWidth: containerWidth, boundsMinX: bounds.minX)
                currentRowX = bounds.minX + subviewSize.width
                currentRowY += currentRowHeight + spacing
                currentRowHeight = subviewSize.height
                currentRowSubviews = [subview]
            }
        }
        placeRow(currentRowSubviews, currentRowY: currentRowY, currentRowHeight: currentRowHeight, containerWidth: containerWidth, boundsMinX: bounds.minX)
    }

    private func placeRow(_ rowSubviews: [LayoutSubviews.Element], currentRowY: CGFloat, currentRowHeight: CGFloat, containerWidth: CGFloat, boundsMinX: CGFloat) {
        var xOffset: CGFloat = 0
        let totalWidthInRow = rowSubviews.reduce(0) { $0 + $1.sizeThatFits(.infinity).width } +
                                 CGFloat(max(0, rowSubviews.count - 1)) * spacing

        switch alignment {
        case .leading:
            xOffset = 0
        case .center:
            xOffset = (containerWidth - totalWidthInRow) / 2
        case .trailing:
            xOffset = containerWidth - totalWidthInRow
        default:
            xOffset = 0
        }

        var currentX = boundsMinX + xOffset
        for subview in rowSubviews {
            let subviewSize = subview.sizeThatFits(.infinity)
            let yOffset = (currentRowHeight - subviewSize.height) / 2
            subview.place(at: CGPoint(x: currentX, y: currentRowY + yOffset), proposal: .infinity)
            currentX += subviewSize.width + spacing
        }
    }
}

struct AddMedicineView_Previews: PreviewProvider {
    static var previews: some View {
        AddMedicineView()
            .environmentObject(MedicineStore())
    }
}
