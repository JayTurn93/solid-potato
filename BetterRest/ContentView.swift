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
            ZStack {
                LinearGradient(gradient: Gradient(colors: [Color.blue, Color.purple]), startPoint: .top, endPoint: .center)
                    .ignoresSafeArea()
                VStack {
                    Section ("When do you want to wake up?"){
                        Image(systemName: "clock")
                            .imageScale(.large)
                            .foregroundStyle(.tint)
                        DatePicker("Enter a date", selection: $wakeUp, in:Date.now...).labelsHidden()
                    }
                    .font(.headline)
                    VStack (alignment: .leading, spacing: 0) {
                        Text("Sleep Goal")
                            .font(.headline)
                        Stepper("\(sleepAmount.formatted()) hours of sleep", value: $sleepAmount, in: 4...12, step: 0.25)
                    }
                    .padding()
                    VStack ( spacing: 0) {
                        Text("Coffee Cosumption")
                            .font(.headline)
                        Picker("cups", selection: $coffeeAmount) {
                            ForEach(0..<13) {
                                Text("\($0) cups")
                            }
                        }
                    }
                    Section("Bedtime Reccomendation:") {
                        Text(calculatedBedTime())
                    }
                    .navigationTitle("BetterRest")
                    
                }
            }
        }
    }
    func calculatedBedTime() -> String {
        do{
            let config = MLModelConfiguration()
            let model = try SleepCalculator(configuration: config)
            
            let components = Calendar.current.dateComponents([.hour, .minute], from: wakeUp)
            let hour = (components.hour ?? 0) * 60 * 60
            let minute = (components.minute ?? 0) * 60
            let prediction = try model.prediction(wake: Double(hour + minute), estimatedSleep: sleepAmount, coffee: Double(coffeeAmount))
            let sleepTime = wakeUp - prediction.actualSleep
            
            return sleepTime.formatted(date: .omitted, time: .shortened)
        } catch {
            return "Error"
        }
    }
}

#Preview {
    ContentView()
}
