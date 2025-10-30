//
//  CreateTaskView.swift
//  FOCUSFLOW
//
//  Created by Leah Liang on 2/10/2567 BE.
//

import SwiftUI

struct CreateTaskView: View {

    @State private var user_ID: Int = 0
    @State private var title: String = ""
    @State private var description: String = ""
    @State private var date = Date()  // defaulting to today
    @State private var isCompleted: Bool = false
    @State private var errorMessage: String? = nil

    var body: some View {
        VStack {
            // form to let the user fill out task details
            Form {
                Section(header: Text("Task Details")) {
                    
                    TextField("Task Title", text: $title)
                        .padding()

               
                    TextField("Task Description", text: $description)
                        .padding()

                    DatePicker("Task Date", selection: $date, displayedComponents: .date)
                        .environment(\.calendar, Calendar(identifier: .gregorian))  // make sure to use gregorian calendar
                        .padding()

                    // toggle switch for marking the task as completed
                    Toggle(isOn: $isCompleted) {
                        Text("Mark as Completed")
                    }
                }

            
                if let errorMessage = errorMessage {
                    Text(errorMessage)
                        .foregroundColor(.red)
                        .padding()
                }
            }

        
            Button(action: {
                createTask()  // call function to send the task to the server
            }) {
                Text("Create Task")
                    .foregroundColor(.white)
                    .padding()
                    .background(Color.blue)
                    .cornerRadius(10)
            }

            Spacer()
        }
        .padding()
        .navigationTitle("Create Task")
        .background(Color("Grey").edgesIgnoringSafeArea(.all))
        .onAppear {
            if let storedUserID = UserDefaults.standard.value(forKey: "user_ID") as? Int {
                self.user_ID = storedUserID
                print("Loaded user_ID: \(self.user_ID)")
            } else {
                self.errorMessage = "User ID not found. Please log in."
                print("User ID not found in UserDefaults.")
            }
        }
    }

    func formatDateForMySQL(_ date: Date) -> String {
        let dateFormatter = DateFormatter()
        dateFormatter.calendar = Calendar(identifier: .gregorian)
        dateFormatter.dateFormat = "yyyy-MM-dd"  // only include the date
        dateFormatter.timeZone = TimeZone(abbreviation: "UTC")
        return dateFormatter.string(from: date)
    }


    func createTask() {
        print("createTask() called")

        guard let url = URL(string: "http://127.0.0.1:5000/create_task") else {
            print("Invalid URL")
            return
        }

        let taskData: [String: Any] = [
            "user_ID": user_ID,
            "Title": title,
            "Description": description,
            "Date": formatDateForMySQL(date),
            "isCompleted": isCompleted
        ]

        guard let jsonData = try? JSONSerialization.data(withJSONObject: taskData) else {
            print("Failed to encode task data")
            return
        }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = jsonData

        print("Sending task creation request...")

        URLSession.shared.dataTask(with: request) { data, response, error in
            if let error = error {
                DispatchQueue.main.async {
                    self.errorMessage = "Failed to create task: Please ensure you have a title"
                }
                return
            }

            if let httpResponse = response as? HTTPURLResponse {
                DispatchQueue.main.async {
                    if httpResponse.statusCode == 201 {
                        self.errorMessage = nil
                        print("Task created successfully!")
                        print("Task payload being sent: \(taskData)")

                    } else {
                        self.errorMessage = "Failed to create task: Please ensure you have a title"
                    }
                }
            }

            if let data = data {
                let responseData = String(data: data, encoding: .utf8)
                print("Response data: \(responseData ?? "No response data")")
                print("Task payload being sent: \(taskData)")

            }
        }.resume()
    }

}

struct CreateTaskView_Previews: PreviewProvider {
    static var previews: some View {
        CreateTaskView()
    }
}
