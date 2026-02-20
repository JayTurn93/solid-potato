//
//  ContentView.swift
//  BetterRest
//
//  Created by Jalysa Turner on 2/17/26.
//

import CoreML
import SwiftUI

struct ContentView: View {
    @State private var sleepAmount = 8.0
    @State private var wakeUp = defaultWakeUpTime
    @State private var coffeeAmount = 0
    @State private var alertTitle = ""
    @State private var alertMessage = ""
    @State private var alertPresent = false
    
    static var defaultWakeUpTime : Date {
        var components = DateComponents()
        components.hour = 7
        components.minute = 0
        return Calendar.current.date(from: components) ?? .now
    }
    
    
    var body: some View {
        NavigationStack {
            VStack {
                VStack {
                    Image(systemName: "clock")
                        .imageScale(.large)
                        .foregroundStyle(.tint)
                    Text("When do you want to wake up?")
                    DatePicker("Enter a date", selection: $wakeUp, in:Date.now...).labelsHidden()
                }
                VStack (alignment: .leading, spacing: 0) {
                    Text("Sleep Goal")
                        .font(.headline)
                    Stepper("\(sleepAmount.formatted()) hours of sleep", value: $sleepAmount, in: 4...12, step: 0.25)
                }
                VStack (alignment: .leading, spacing: 0) {
                    Text("Coffee Cosumption")
                        .font(.headline)
                    Stepper(coffeeAmount == 1 ? "1 cup" : ("\(coffeeAmount) cups"), value: $coffeeAmount, in: 0...12)
                }
            }
            .padding()
            .navigationTitle("BetterRest")
            .toolbar {
                Button("Calculate", action: calculatedBedTime)
            }
            .alert(alertTitle, isPresented: $alertPresent) {
                Button("OK") { }
            } message: {
                    Text(alertMessage)
                }
        }
    }
    func calculatedBedTime() {
        do{
            let config = MLModelConfiguration()
            let model = try SleepCalculator(configuration: config)
            
            let components = Calendar.current.dateComponents([.hour, .minute], from: wakeUp)
            let hour = (components.hour ?? 0) * 60 * 60
            let minute = (components.minute ?? 0) * 60
            let prediction = try model.prediction(wake: Double(hour + minute), estimatedSleep: sleepAmount, coffee: Double(coffeeAmount))
            let sleepTime = wakeUp - prediction.actualSleep
            alertTitle = "You should go to bed at"
            alertMessage = sleepTime.formatted(date: .omitted, time: .shortened)
        } catch {
            alertTitle = "Error"
            alertMessage = "There was an problem."
        }
        alertPresent = true
    }
}

#Preview {
    ContentView()
}
