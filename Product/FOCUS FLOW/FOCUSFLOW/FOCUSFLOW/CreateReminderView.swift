//
//  CreateReminderView.swift
//  FOCUSFLOW
//
//  Created by Leah Liang on 20/12/2567 BE.
//

import SwiftUI

struct CreateReminderView: View {
    // state variables for reminder details
    @State private var user_ID: Int = 0 // stores user id
    @State private var title: String = "" // reminder title
    @State private var description: String = "" // reminder description
    @State private var reminderDate = Date() // date
    @State private var notifiedDate = Date() // notification time
    @State private var errorMessage: String? = nil // error message to display if any
    
    var body: some View {
        VStack {
            // form for reminder input
            Form {
                Section(header: Text("Reminder Details")) {
                    // title input
                    TextField("Reminder Title", text: $title)
                        .padding()
                    
                    // description input
                    TextField("Reminder Description", text: $description)
                        .padding()
                    
                    // date picker for reminder date
                    DatePicker("Reminder Date", selection: $reminderDate, displayedComponents: .date)
                        .environment(\.calendar, Calendar(identifier: .gregorian)) // Use Gregorian calendar
                        .padding()
                    
                    // date picker for notification time
                    DatePicker("Notification Time", selection: $notifiedDate, displayedComponents: .hourAndMinute)
                        .padding()
                }
                
                // display error message if any
                if let errorMessage = errorMessage {
                    Text(errorMessage)
                        .foregroundColor(.red)
                        .padding()
                }
            }
            
            // submit button
            Button(action: {
                createReminder() // call function to create the reminder
            }) {
                Text("Create Reminder")
                    .foregroundColor(.white)
                    .padding()
                    .background(Color.blue)
                    .cornerRadius(10)
            }
            
            Spacer()
        }
        .padding()
        .navigationTitle("Create Reminder")
        .background(Color("Grey").edgesIgnoringSafeArea(.all))
        .onAppear {
            // load user id
            if let storedUserID = UserDefaults.standard.value(forKey: "user_ID") as? Int {
                self.user_ID = storedUserID
                print("Loaded user_ID: \(self.user_ID)")
            } else {
                self.errorMessage = "User ID not found. Please log in."
                print("User ID not found in UserDefaults.")
            }
        }
    }
    
    // format date to mysql format
    func formatDateForMySQL(_ date: Date) -> String {
        let dateFormatter = DateFormatter()
        dateFormatter.calendar = Calendar(identifier: .gregorian)
        dateFormatter.dateFormat = "yyyy-MM-dd HH:mm:ss"
        dateFormatter.timeZone = TimeZone(identifier: "Asia/Kuala_Lumpur")
        return dateFormatter.string(from: date)
    }
    
    // create reminder function
    func createReminder() {
        print("createReminder() called")
        
        // make sure the api url is correct
        guard let url = URL(string: "http://127.0.0.1:5000/create_reminder") else {
            print("invalid url")
            return
        }
        
        // prepare the data to be sent
        let reminderData: [String: Any] = [
            "user_ID": user_ID, // id of the user creating the reminder
            "Title": title, // reminder title
            "Description": description, // reminder description
            "Date": formatDateForMySQL(reminderDate), // the date of the reminder
            "NotifiedDate": formatDateForMySQL(notifiedDate) // when the user should be notified
        ]
        
        // convert the dictionary to json
        guard let jsonData = try? JSONSerialization.data(withJSONObject: reminderData) else {
            print("failed to encode reminder data")
            return
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = jsonData
        
        print("sending reminder creation request...")
        
        // send the network request
        URLSession.shared.dataTask(with: request) { data, response, error in
            if let error = error {
                DispatchQueue.main.async {
                    self.errorMessage = "failed to create reminder: please ensure you have a title"
                }
                return
            }
            
            if let httpResponse = response as? HTTPURLResponse {
                DispatchQueue.main.async {
                    if httpResponse.statusCode == 201 {
                        self.errorMessage = nil
                        print("reminder created successfully!")
                    } else {
                        self.errorMessage = "failed to create reminder: please ensure you have a title"
                    }
                }
            }
            
            // print the response data for debugging
            if let data = data {
                let responseData = String(data: data, encoding: .utf8)
                print("response data: \(responseData ?? "no response data")")
            }
        }.resume()
    }
}

struct CreateReminderView_Previews: PreviewProvider {
    static var previews: some View {
        CreateReminderView()
    }
}
