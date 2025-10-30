//
//  taskview.swift
//  FOCUSFLOW
//
//  Created by Leah Liang on 22/8/2567 BE.
//
import SwiftUI
import Foundation

// this is the struct for a user task, basically just holds all the task info
struct UserTask: Identifiable, Codable {
    let id: Int // this never changes, it's the unique id for each task
    var title: String
    var description: String
    var isCompleted: Bool
    var date: Date
    
    enum CodingKeys: String, CodingKey {
        case id = "task_ID"
        case title = "Title"
        case description = "Description"
        case isCompleted = "isCompleted"
        case date = "Date"
    }

    // this decodes json data into a usertask object
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(Int.self, forKey: .id)
        title = try container.decode(String.self, forKey: .title)
        description = try container.decode(String.self, forKey: .description)
        
        // check if isCompleted is stored as a bool or int
        if let isCompletedValue = try? container.decode(Bool.self, forKey: .isCompleted) {
            isCompleted = isCompletedValue
        } else if let isCompletedInt = try? container.decode(Int.self, forKey: .isCompleted) {
            isCompleted = (isCompletedInt == 1)
        } else {
            isCompleted = false // if it's null or smth weird, just assume it's false
        }
        
        // parse data formatting
        let dateString = try container.decode(String.self, forKey: .date)
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "E, dd MMM yyyy HH:mm:ss zzz"
        dateFormatter.locale = Locale(identifier: "en_US_POSIX")
        
        if let decodedDate = dateFormatter.date(from: dateString) {
            date = decodedDate
        } else {
            throw DecodingError.dataCorruptedError(forKey: .date,
                                                   in: container,
                                                   debugDescription: "bro this date format is whack")
        }
    }

    // this encodes a usertask object back into json
    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(id, forKey: .id)
        try container.encode(title, forKey: .title)
        try container.encode(description, forKey: .description)
        try container.encode(isCompleted, forKey: .isCompleted)
        
        let customDateFormatter = DateFormatter()
        customDateFormatter.dateFormat = "yyyy-MM-dd"
        let dateString = customDateFormatter.string(from: date)
        try container.encode(dateString, forKey: .date)
    }
}

// this struct is just to handle decoding multiple tasks from the api
struct TaskResponse: Codable {
    let tasks: [UserTask]
}

// this is the main view that shows all the tasks and lets you interact with them
struct TaskView: View {
    @State private var selectedDate = Date()
    @State private var currentWeekStart = Calendar.current.date(from: Calendar.current.dateComponents([.yearForWeekOfYear, .weekOfYear], from: Date())) ?? Date()
    @State private var showCreateTaskView = false
    @State private var showEditTaskView = false
    @State private var selectedTask: UserTask? // tracks which task is being edited
    @State private var tasks: [UserTask] = []
    
    var body: some View {
        VStack(spacing: -5) {
            // this is the calendar header with buttons to move weeks
            ZStack {
                // shows the days of the week
                HStack(spacing: -40) {
                    ForEach(["s", "m", "t", "w", "t", "f", "s"], id: \.self) { day in
                        Text(day)
                            .font(.system(size: 18, weight: .bold))
                            .frame(maxWidth: .infinity)
                    }
                }
                .padding(.horizontal)
                
                // left and right buttons to switch between weeks
                HStack {
                    Button(action: { goToPreviousWeek() }) {
                        Image(systemName: "chevron.left.circle.fill")
                            .font(.system(size: 32))
                            .foregroundColor(Color("AccentColor2"))
                    }
                    Spacer()
                    Button(action: { goToNextWeek() }) {
                        Image(systemName: "chevron.right.circle.fill")
                            .font(.system(size: 32))
                            .foregroundColor(Color("AccentColor2"))
                    }
                }
                .offset(y: 20)
            }
            
            // this shows the days in the selected week and lets you pick one
            VStack(spacing: -10) {
                HStack(spacing: 5) {
                    ForEach(0..<7, id: \.self) { dayOffset in
                        let currentDate = Calendar.current.date(byAdding: .day, value: dayOffset, to: currentWeekStart) ?? Date()
                        VStack {
                            Text(getDayOfMonth(from: currentDate))
                                .font(.system(size: 22, weight: selectedDate == currentDate ? .bold : .regular))
                                .foregroundColor(selectedDate == currentDate ? .black : .black)
                                .frame(width: 33, height: 33)
                                .background(selectedDate == currentDate ? Color("AccentColor") : Color.clear)
                                .cornerRadius(20)
                                .onTapGesture {
                                    selectedDate = currentDate
                                    fetchTasks()
                                }
                        }
                        .frame(maxWidth: .infinity)
                    }
                }
                .padding(.horizontal, 40)
            }
            
            // shows the full date in a nice format
            Text(getFullFormattedDate(from: selectedDate))
                .font(.title2)
                .foregroundColor(.black)
                .padding()
            
            // scrollable list of tasks for the selected day
            ScrollView {
                VStack(spacing: 25) {
                    ForEach(tasks) { task in
                        HStack {
                            // checkbox to mark tasks as completed
                            Button(action: {
                                toggleTaskCompletion(task: task)
                            }) {
                                ZStack {
                                    RoundedRectangle(cornerRadius: 6)
                                        .stroke(lineWidth: 2)
                                        .foregroundColor(.gray)
                                    
                                    if task.isCompleted {
                                        RoundedRectangle(cornerRadius: 6)
                                            .fill(Color.gray)
                                    }
                                }
                                .frame(width: 24, height: 24)
                            }
                            .padding(.trailing, 8)
                            
                            Text(task.title)
                                .font(.headline)
                                .foregroundColor(task.isCompleted ? .gray : .black)
                                .strikethrough(task.isCompleted, color: .gray)
                            
                            Spacer()
                        }
                        .padding(.horizontal)
                        .onTapGesture {
                            selectedTask = task // sets the selected task for editing
                            showEditTaskView = true
                        }
                    }
                }
            }
            
            Spacer()
        }
        .onAppear {
            fetchTasks() // loads tasks when the view opens
        }
        .sheet(isPresented: $showCreateTaskView) {
            CreateTaskView()
        }
        .sheet(isPresented: $showEditTaskView) {
            if let taskToEdit = selectedTask {
                EditTaskView(
                    task: taskToEdit,
                    onSave: { updatedTask in
                        if let index = tasks.firstIndex(where: { $0.id == updatedTask.id }) {
                            tasks[index] = updatedTask
                        }
                        updateTaskDetails(task: updatedTask)
                        showEditTaskView = false
                    },
                    onDelete: { taskId in
                        tasks.removeAll { $0.id == taskId }
                        deleteTask(taskId: taskId)
                        showEditTaskView = false
                    }
                )
            }
        }
        .toolbar {
            ToolbarItem(placement: .principal) {
                Text("Tasks").font(.title)
            }
        }
    }
    
    // fetch tasks for the selected date from the backend
    func fetchTasks() {
        let dateFormatter = DateFormatter()
        dateFormatter.calendar = Calendar(identifier: .gregorian)
        dateFormatter.dateFormat = "yyyy-MM-dd"
        let dateString = dateFormatter.string(from: selectedDate)
        
        // get the user's id from local storage
        guard let userID = UserDefaults.standard.value(forKey: "user_ID") as? Int else {
            print("user id not found in userdefaults")
            return
        }
        
        // create the url for the api request
        guard let url = URL(string: "http://127.0.0.1:5000/list_tasks?date=\(dateString)&user_ID=\(userID)") else {
            print("invalid url")
            return
        }
        
        print("fetching tasks from: \(url)")
        
        // make the network request
        URLSession.shared.dataTask(with: url) { data, response, error in
            if let error = error {
                print("error fetching tasks: \(error.localizedDescription)")
                return
            }
            
            if let response = response as? HTTPURLResponse {
                print("http status code: \(response.statusCode)")
            }
            
            if let data = data {
                do {
                    // decode the response into a list of tasks
                    let decodedResponse = try JSONDecoder().decode(TaskResponse.self, from: data)
                    DispatchQueue.main.async {
                        self.tasks = decodedResponse.tasks
                        print("decoded tasks: \(self.tasks)")
                    }
                } catch {
                    print("failed to decode tasks: \(error.localizedDescription)")
                    if let rawJSON = String(data: data, encoding: .utf8) {
                        print("raw json response: \(rawJSON)")
                    } else {
                        print("unable to convert data to string")
                    }
                }
            }
        }.resume()
    }
    
    // toggle whether a task is completed
    func toggleTaskCompletion(task: UserTask) {
        guard let index = tasks.firstIndex(where: { $0.id == task.id }) else { return }
        
        // update locally
        let updatedIsCompleted = !tasks[index].isCompleted
        tasks[index].isCompleted = updatedIsCompleted
        
        // create the url for the api request
        guard let url = URL(string: "http://127.0.0.1:5000/update_task_status") else {
            print("invalid url")
            return
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "PUT"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        let payload: [String: Any] = [
            "task_ID": task.id,
            "IsCompleted": updatedIsCompleted
        ]
        
        do {
            let jsonData = try JSONSerialization.data(withJSONObject: payload, options: [])
            print("payload being sent: \(String(data: jsonData, encoding: .utf8) ?? "invalid json")")
            request.httpBody = jsonData
        } catch {
            print("failed to encode payload:", error)
        }
        
        // send the update request
        URLSession.shared.dataTask(with: request) { data, response, error in
            if let error = error {
                print("error updating task status: \(error.localizedDescription)")
                return
            }
            
            if let response = response as? HTTPURLResponse {
                if response.statusCode == 200 {
                    print("task status updated successfully on the backend")
                } else {
                    print("failed to update task status: \(response.statusCode)")
                }
            }
            
            if let data = data, let responseString = String(data: data, encoding: .utf8) {
                print("response: \(responseString)")
            }
        }.resume()
    }
    
    // update task details when a user edits them
    func updateTaskDetails(task: UserTask) {
        guard let url = URL(string: "http://127.0.0.1:5000/update_task_details") else {
            print("invalid url")
            return
        }
        
        let taskData: [String: Any] = [
            "task_ID": task.id,
            "Title": task.title,
            "Description": task.description,
            "Date": formatDateForMySQL(task.date) // format date to "yyyy-MM-dd"
        ]
        
        guard let jsonData = try? JSONSerialization.data(withJSONObject: taskData) else {
            print("failed to encode task data")
            return
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "PUT"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = jsonData
        
        URLSession.shared.dataTask(with: request) { data, response, error in
            if let error = error {
                print("error updating task: \(error.localizedDescription)")
                return
            }
            
            if let httpResponse = response as? HTTPURLResponse {
                if httpResponse.statusCode == 200 {
                    print("task updated successfully")
                } else {
                    print("failed to update task. status code: \(httpResponse.statusCode)")
                }
            }
            
            if let data = data {
                let responseString = String(data: data, encoding: .utf8)
                print("response: \(responseString ?? "no response data")")
            }
        }.resume()
    }
    
    // delete a task from the database
    func deleteTask(taskId: Int) {
        
        // remove the task locally
        tasks.removeAll { $0.id == taskId }
        
        // create the url for the delete request
        guard let url = URL(string: "http://127.0.0.1:5000/delete_task?task_ID=\(taskId)") else {
            print("invalid url")
            return
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "DELETE"
        
        // send the delete request
        URLSession.shared.dataTask(with: request) { data, response, error in
            if let error = error {
                print("error deleting task: \(error.localizedDescription)")
                return
            }
            
            if let response = response as? HTTPURLResponse {
                if response.statusCode == 200 {
                    print("task deleted successfully from the backend")
                } else {
                    print("failed to delete task: \(response.statusCode)")
                }
            }
            
            if let data = data, let responseString = String(data: data, encoding: .utf8) {
                print("response: \(responseString)")
            }
        }.resume()
    }
    
    // move to the previous week in the calendar
    func goToPreviousWeek() {
        currentWeekStart = Calendar.current.date(byAdding: .day, value: -7, to: currentWeekStart) ?? currentWeekStart
        fetchTasks()
    }
    
    // move to the next week in the calendar
    func goToNextWeek() {
        currentWeekStart = Calendar.current.date(byAdding: .day, value: 7, to: currentWeekStart) ?? currentWeekStart
        fetchTasks()
    }
    
    // get the day of the month from a date
    func getDayOfMonth(from date: Date) -> String {
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "d"
        return dateFormatter.string(from: date)
    }
    
    // format a date as a full readable string
    func getFullFormattedDate(from date: Date) -> String {
        let dateFormatter = DateFormatter()
        dateFormatter.calendar = Calendar(identifier: .gregorian)
        dateFormatter.dateFormat = "EEEE, d MMMM yyyy"
        return dateFormatter.string(from: date)
    }
    
    // format a date to match mysql's storage format
    func formatDateForMySQL(_ date: Date) -> String {
        let dateFormatter = DateFormatter()
        dateFormatter.calendar = Calendar(identifier: .gregorian)
        dateFormatter.dateFormat = "yyyy-MM-dd"
        return dateFormatter.string(from: date)
    }
    
}
struct TaskView_Previews: PreviewProvider {
    static var previews: some View {
        TaskView()
    }
}
