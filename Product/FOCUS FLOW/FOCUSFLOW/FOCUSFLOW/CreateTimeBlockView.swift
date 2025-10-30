//
//  CreateTimeBlockView.swift
//  FOCUSFLOW
//
//  Created by Leah Liang on 18/1/2568 BE.
//
import SwiftUI

struct CreateTimeBlockView: View {
    @State private var user_ID: Int = 0
    @State private var title: String = ""
    @State private var description: String = ""
    @State private var startTime: Date = Date()
    @State private var endTime: Date = Calendar.current.date(byAdding: .hour, value: 1, to: Date()) ?? Date()
    @State private var selectedDate: Date = Date() // new state for the selected date
    @Environment(\.presentationMode) var presentationMode
    @State private var errorMessage: String? = nil

    private let userID: Int? = UserDefaults.standard.integer(forKey: "user_ID")

    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Title")) {
                    TextField("Enter title", text: $title)
                }

                Section(header: Text("Description (Optional)")) {
                    TextField("Enter description", text: $description)
                }

                Section(header: Text("Date")) {
                    DatePicker("Select Date", selection: $selectedDate, displayedComponents: .date)
                        .datePickerStyle(GraphicalDatePickerStyle())
                        .environment(\.calendar, Calendar(identifier: .gregorian))
                }


                Section(header: Text("Start Time")) {
                    DatePicker("Start", selection: $startTime, displayedComponents: .hourAndMinute)
                        .datePickerStyle(WheelDatePickerStyle())
                }

                Section(header: Text("End Time")) {
                    DatePicker("End", selection: $endTime, displayedComponents: .hourAndMinute)
                        .datePickerStyle(WheelDatePickerStyle())
                }

                Button(action: createTimeBlock) {
                    HStack {
                        Spacer()
                        Text("Save Time Block")
                            .font(.headline)
                            .foregroundColor(.white)
                        Spacer()
                    }
                    .padding()
                    .background(Color.blue)
                    .cornerRadius(8)
                }
            }
            .navigationTitle("Create Time Block")
            .navigationBarItems(leading: Button("Cancel") {
                presentationMode.wrappedValue.dismiss()
            })
        }
    }

    // save the time block to the server
    func createTimeBlock() {
        // validate inputs
        guard !title.isEmpty else {
            print("Validation Failed: Title is empty")
            return
        }
        guard startTime < endTime else {
            print("Validation Failed: StartTime is not before EndTime")
            return
        }
        guard let userID = userID else {
            print("Validation Failed: User ID not found")
            return
        }

        let timeFormatter = DateFormatter()
        timeFormatter.dateFormat = "HH:mm:ss" // format for start and end time

        // Add date in Gregorian format
        let dateFormatter = DateFormatter()
        dateFormatter.calendar = Calendar(identifier: .gregorian)
        dateFormatter.dateFormat = "yyyy-MM-dd"

        let newBlock: [String: Any] = [
            "Title": title,
            "Description": description,
            "StartTime": timeFormatter.string(from: startTime),
            "EndTime": timeFormatter.string(from: endTime),
            "Date": dateFormatter.string(from: selectedDate), // use selected date
            "user_ID": userID
        ]

        // debugging
        print("Request Body: \(newBlock)")

        // send the data to the server
        guard let url = URL(string: "http://127.0.0.1:5000/create_timeblock") else {
            print("Invalid URL")
            return
        }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")

        do {
            let jsonData = try JSONSerialization.data(withJSONObject: newBlock)
            request.httpBody = jsonData

            // debugging
            print("Serialized JSON: \(String(data: jsonData, encoding: .utf8) ?? "Invalid JSON")")

            URLSession.shared.dataTask(with: request) { data, response, error in
                if let error = error {
                    print("Error saving time block: \(error.localizedDescription)")
                    
                    return
                }

                if let response = response as? HTTPURLResponse {
                    print("HTTP Status Code: \(response.statusCode)")
                }

                if let data = data, let responseString = String(data: data, encoding: .utf8) {
                    print("Response: \(responseString)")
                }

                DispatchQueue.main.async {
                    // Dismiss the view after saving
                    presentationMode.wrappedValue.dismiss()
                }
            }.resume()
        } catch {
            print("Failed to encode time block: \(error.localizedDescription)")
        }
    }
}

struct CreateTimeBlockView_Previews: PreviewProvider {
    static var previews: some View {
        CreateTimeBlockView()
    }
}
