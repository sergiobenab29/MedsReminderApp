//
//  MedicineListView.swift
//  MedsReminder
//
//  Created by Sergio Benavides Bendezú on 7/19/25.
//

import SwiftUI

struct MedicineListView: View {
    @EnvironmentObject var medicineStore: MedicineStore
    @State private var showingMedicineDetailSheet = false
    @State private var selectedMedicineForDetails: Medicine?
    @State private var searchText = ""

    var filteredMedicines: [Medicine] {
        if searchText.isEmpty {
            return medicineStore.medicines
        } else {
            return medicineStore.medicines.filter { medicine in
                medicine.name.localizedCaseInsensitiveContains(searchText) ||
                (medicine.dose?.localizedCaseInsensitiveContains(searchText) ?? false)
            }
        }
    }

    var body: some View {
        NavigationView {
            ZStack {
                Color("lightBlue")
                    .edgesIgnoringSafeArea(.all)
                
                VStack {
                    Text("All Medicines")
                        .font(.largeTitle)
                        .fontWeight(.bold)
                        .padding(.bottom, 10)
                    
                    TextField("Search medicines...", text: $searchText)
                        .padding(7)
                        .padding(.horizontal, 25)
                        .background(Color(.systemGray6))
                        .cornerRadius(8)
                        .overlay(
                            HStack {
                                Image(systemName: "magnifyingglass")
                                    .foregroundColor(.gray)
                                    .frame(minWidth: 0, maxWidth: .infinity, alignment: .leading)
                                    .padding(.leading, 8)
                         
                                if !searchText.isEmpty {
                                    Button(action: {
                                        self.searchText = ""
                                    }) {
                                        Image(systemName: "xmark.circle.fill")
                                            .foregroundColor(.gray)
                                            .padding(.trailing, 8)
                                    }
                                }
                            }
                        )
                        .padding(.horizontal)
                        .padding(.bottom, 10)

                    ScrollView {
                        VStack(spacing: 15) {
                            if filteredMedicines.isEmpty {
                                Text(searchText.isEmpty ? "No medicines added yet." : "No matching medicines found.")
                                    .foregroundColor(.gray)
                                    .padding(.top, 50)
                            } else {
                                ForEach(filteredMedicines) { medicine in
                                    MedicineListItemView(medicine: medicine)
                                        .onTapGesture {
                                            selectedMedicineForDetails = medicine
                                            showingMedicineDetailSheet = true
                                        }
                                }
                            }
                        }
                        .padding(.horizontal)
                    }
                }
            }
            .navigationTitle("")
            .navigationBarHidden(true)
            .sheet(item: $selectedMedicineForDetails) { medicine in
                MedicineDetailView(medicine: medicine, selectedDate: Date())
                    .environmentObject(medicineStore)
            }
        }
    }
}

struct MedicineListItemView: View {
    let medicine: Medicine
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 5) {
                Text(medicine.name)
                    .font(.headline)
                    .fontWeight(.bold)
                
                if let dose = medicine.dose {
                    Text("Dose: \(dose)")
                        .font(.subheadline)
                        .foregroundColor(.gray)
                }
                
                if medicine.isStockTrackingEnabled {
                    Text("Stock: \(medicine.currentStock?.description ?? "N/A")")
                        .font(.subheadline)
                        .foregroundColor(.gray)
                    if let threshold = medicine.lowStockThreshold,
                       let currentStock = medicine.currentStock,
                       currentStock <= threshold {
                        Text("Low Stock!")
                            .font(.caption)
                            .foregroundColor(.red)
                    }
                } else {
                    Text("Stock tracking disabled")
                        .font(.subheadline)
                        .foregroundColor(.gray)
                }
            }
            Spacer()
            Image(systemName: "chevron.right")
                .foregroundColor(.gray)
        }
        .padding()
        .background(Color.white)
        .cornerRadius(10)
    }
}

struct MedicineListView_Previews: PreviewProvider {
    static var previews: some View {
        let mockStore = MedicineStore()
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())

        let mockMedicine1 = Medicine(
            name: "Paracetamol",
            dose: "500mg",
            isStockTrackingEnabled: true,
            currentStock: 20,
            dailyDosageAmount: 2,
            scheduledTimes: [
                calendar.date(bySettingHour: 9, minute: 0, second: 0, of: today)!,
                calendar.date(bySettingHour: 18, minute: 0, second: 0, of: today)!
            ],
            lowStockThreshold: 5,
            selectedDaysOfWeek: [.monday, .wednesday, .friday]
        )
        let mockMedicine2 = Medicine(
            name: "Vitamin D",
            dose: "1000IU",
            isStockTrackingEnabled: false,
            currentStock: nil,
            dailyDosageAmount: 1,
            scheduledTimes: [
                calendar.date(bySettingHour: 10, minute: 0, second: 0, of: today)!
            ],
            lowStockThreshold: nil,
            selectedDaysOfWeek: DayOfWeek.allCases
        )
        let mockMedicine3 = Medicine(
            name: "Insulin",
            dose: "10 units",
            isStockTrackingEnabled: true,
            currentStock: 3,
            dailyDosageAmount: 3,
            scheduledTimes: [
                calendar.date(bySettingHour: 7, minute: 0, second: 0, of: today)!,
                calendar.date(bySettingHour: 12, minute: 0, second: 0, of: today)!,
                calendar.date(bySettingHour: 19, minute: 0, second: 0, of: today)!
            ],
            lowStockThreshold: 10,
            selectedDaysOfWeek: DayOfWeek.allCases
        )

        mockStore.addMedicine(mockMedicine1)
        mockStore.addMedicine(mockMedicine2)
        mockStore.addMedicine(mockMedicine3)
        
        return MedicineListView()
            .environmentObject(mockStore)
    }
}
