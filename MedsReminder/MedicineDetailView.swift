//
//  MedicineDetailView.swift
//  MedsReminder
//
//  Created by Sergio Benavides Bendezú on 7/20/25.
//

import SwiftUI

struct MedicineDetailView: View {
    @EnvironmentObject var medicineStore: MedicineStore
    @Environment(\.dismiss) var dismiss

    let medicine: Medicine
    let selectedDate: Date

    @State private var showingEditMedicineView = false
    @State private var showingDeleteConfirmation = false

    var body: some View {
        NavigationView {
            ZStack {
                Color("lightBlue")
                    .edgesIgnoringSafeArea(.all)

                VStack(spacing: 25) {
                    VStack(spacing: 10) {
                        Image(systemName: "pills.fill")
                            .font(.system(size: 60))
                            .foregroundColor(.gray)
                            .padding(20)
                            .background(Color.white)
                            .clipShape(RoundedRectangle(cornerRadius: 20))
                        
                        Text(medicine.name)
                            .font(.largeTitle)
                            .fontWeight(.bold)
                        
                        if let dose = medicine.dose, !dose.isEmpty {
                            Text("\(dose)")
                                .font(.title2)
                                .foregroundColor(.secondary)
                        }
                    }
                    
                    stockInfoCard
                    
                    daysAndTimesCard
                    
                    Spacer()
                    
                    Button(action: {
                        showingDeleteConfirmation = true
                    }) {
                        Text("Delete Medicine")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.red)
                            .foregroundColor(.white)
                            .cornerRadius(12)
                    }
                    .padding(.horizontal)
                }
                .padding(.top, 40)
            }
            .navigationTitle("Medicine Details")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button {
                        dismiss()
                    } label: {
                        HStack {
                            Image(systemName: "chevron.backward")
                            Text("Back")
                        }
                    }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Edit") {
                        showingEditMedicineView = true
                    }
                }
            }
        }
        .sheet(isPresented: $showingEditMedicineView) {
            AddMedicineView(medicineToEdit: medicine)
                .environmentObject(medicineStore)
        }
        .alert("Delete Medicine", isPresented: $showingDeleteConfirmation) {
            Button("Delete", role: .destructive) {
                medicineStore.deleteMedicine(id: medicine.id)
                dismiss()
            }
            Button("Cancel", role: .cancel) { }
        } message: {
            Text("Are you sure you want to delete \(medicine.name)?")
        }
    }
    
    private var stockInfoCard: some View {
        HStack(spacing: 15) {
            if medicine.isStockTrackingEnabled {
                let isLow = (medicine.currentStock ?? 0) <= (medicine.lowStockThreshold ?? 0)
                
                VStack(alignment: .leading, spacing: 5) {
                    Text("Current stock")
                        .font(.subheadline)
                        .foregroundColor(isLow ? .white : .black.opacity(0.8))
                    
                    HStack(spacing: 8) {
                        Image(systemName: "shippingbox")
                            .font(.title)
                            .foregroundColor(isLow ? .white : .yellow)
                        
                        Text("\(medicine.currentStock ?? 0)")
                            .font(.title)
                            .fontWeight(.bold)
                            .foregroundColor(isLow ? .white : .primary)
                    }
                    
                    if isLow {
                        Text("Refill soon!")
                            .font(.caption)
                            .foregroundColor(.white)
                    }
                }
                .padding()
                .frame(maxWidth: .infinity)
                .background(isLow ? Color.red.opacity(0.7) : Color.white)
                .cornerRadius(15)
                .shadow(color: .black.opacity(0.05), radius: 5, x: 0, y: 2)
                
                VStack(alignment: .leading, spacing: 5) {
                    Text("Stock reminder at")
                        .font(.subheadline)
                        .foregroundColor(.black.opacity(0.8))
                    
                    HStack(spacing: 8) {
                        Image(systemName: "megaphone")
                            .font(.title)
                            .foregroundColor(.blue)
                        
                        Text("\(medicine.lowStockThreshold ?? 0)")
                            .font(.title)
                            .fontWeight(.bold)
                    }
                }
                .padding()
                .frame(maxWidth: .infinity)
                .background(Color.white)
                .cornerRadius(15)
                .shadow(color: .black.opacity(0.05), radius: 5, x: 0, y: 2)
            } else {
                VStack(alignment: .leading, spacing: 5) {
                    Text("Current stock")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    
                    HStack(spacing: 8) {
                        Image(systemName: "shippingbox.fill")
                            .font(.title)
                            .foregroundColor(.gray)
                        
                        Text("Not enabled")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                }
                .padding()
                .frame(maxWidth: .infinity)
                .background(Color.white)
                .cornerRadius(15)
                .shadow(color: .black.opacity(0.05), radius: 5, x: 0, y: 2)
                
                VStack(alignment: .leading, spacing: 5) {
                    Text("Low stock reminder at")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    
                    HStack(spacing: 8) {
                        Image(systemName: "megaphone.fill")
                            .font(.title)
                            .foregroundColor(.gray)
                        
                        Text("Not enabled")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                }
                .padding()
                .frame(maxWidth: .infinity)
                .background(Color.white)
                .cornerRadius(15)
                .shadow(color: .black.opacity(0.05), radius: 5, x: 0, y: 2)
            }
        }
        .padding(.horizontal)
    }

    private var daysAndTimesCard: some View {
        VStack(alignment: .leading, spacing: 20) {
            HStack(spacing: 10) {
                Image(systemName: "calendar")
                    .foregroundColor(.black)
                Text("Days")
                    .font(.headline)
            }
            
            HStack(spacing: 10) {
                ForEach(medicine.selectedDaysOfWeek.sorted(), id: \.self) { day in
                    Text(day.shortName)
                        .font(.subheadline)
                        .padding(.vertical, 8)
                        .padding(.horizontal, 15)
                        .background(Color.blue.opacity(0.1))
                        .foregroundColor(.blue)
                        .clipShape(Capsule())
                        .overlay(
                            Capsule()
                                .stroke(Color.blue, lineWidth: 1)
                        )
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            
            HStack(spacing: 10) {
                Image(systemName: "clock")
                    .foregroundColor(.black)
                Text("Scheduled Times")
                    .font(.headline)
            }
            
            HStack(spacing: 10) {
                ForEach(medicine.scheduledTimes.sorted(), id: \.self) { time in
                    Text(time, style: .time)
                        .font(.subheadline)
                        .padding(.vertical, 8)
                        .padding(.horizontal, 15)
                        .background(Color.white)
                        .cornerRadius(10)
                        .shadow(color: .black.opacity(0.05), radius: 3, x: 0, y: 3)
                }
            }
        }
        .padding()
        .frame(maxWidth: .infinity)
        .background(Color.white.opacity(0.5))
        .cornerRadius(15)
        .padding(.horizontal)
    }
}

struct MedicineDetailView_Previews: PreviewProvider {
    static var previews: some View {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        
        let mockMedicine = Medicine(
            name: "Paracetamol",
            dose: "500mg",
            isStockTrackingEnabled: true,
            currentStock: 20,
            dailyDosageAmount: 2,
            scheduledTimes: [
                calendar.date(bySettingHour: 9, minute: 0, second: 0, of: today)!,
                Calendar.current.date(bySettingHour: 13, minute: 30, second: 0, of: today)!,
                Calendar.current.date(bySettingHour: 18, minute: 0, second: 0, of: today)!
            ],
            lowStockThreshold: 5,
            selectedDaysOfWeek: [.monday, .tuesday, .wednesday, .thursday, .friday]
        )
        
        let mockStore = MedicineStore()
        mockStore.addMedicine(mockMedicine)
        mockStore.recordDoseStatus(medicine: mockMedicine, scheduledTime: mockMedicine.scheduledTimes[0], on: today, status: .taken)
        
        return MedicineDetailView(medicine: mockMedicine, selectedDate: today)
            .environmentObject(mockStore)
    }
}
