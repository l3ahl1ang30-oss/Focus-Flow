import SwiftUI

struct TimeBlock: Identifiable, Codable {
    let id: Int
    var title: String
    var description: String
    var startTime: String
    var endTime: String
    let date: Date

    enum CodingKeys: String, CodingKey {
        case id = "block_ID"
        case title = "Title"
        case description = "Description"
        case startTime = "StartTime"
        case endTime = "EndTime"
        case date = "Date"
    }

    static func formatTime(time: String) -> String {
        let timeComponents = time.split(separator: ":")
        return "\(timeComponents[0]):\(timeComponents[1])"
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)

        id = try container.decode(Int.self, forKey: .id)
        title = try container.decode(String.self, forKey: .title)
        description = try container.decode(String.self, forKey: .description)
        startTime = try container.decode(String.self, forKey: .startTime)
        endTime = try container.decode(String.self, forKey: .endTime)

        let dateString = try container.decode(String.self, forKey: .date)
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "EEE, dd MMM yyyy HH:mm:ss zzz"
        dateFormatter.locale = Locale(identifier: "en_US_POSIX")
        dateFormatter.timeZone = TimeZone(secondsFromGMT: 0)

        if let parsedDate = dateFormatter.date(from: dateString) {
            date = parsedDate
        } else {
            throw DecodingError.dataCorruptedError(forKey: .date, in: container, debugDescription: "Invalid date format.")
        }
    }
}

struct TimeBlockResponse: Codable {
    let timeBlocks: [TimeBlock]
}

struct TimeBlockView: View {
    @State private var selectedDate = Calendar(identifier: .gregorian).startOfDay(for: Date())
    @State private var currentWeekStart = Calendar(identifier: .gregorian).date(
        from: Calendar(identifier: .gregorian).dateComponents([.yearForWeekOfYear, .weekOfYear], from: Date())
    ) ?? Date()
    @State private var timeBlocks: [TimeBlock] = [] // Time blocks fetched from the server
    @State private var showCreateTimeBlockView = false
    @State private var showEditTimeBlockView = false
    @State private var timeBlockToEdit: TimeBlock? = nil


    var body: some View {
        VStack(spacing: -5) {

            ZStack {
                HStack(spacing: -40) {
                    ForEach(["s", "m", "t", "w", "t", "f", "s"], id: \.self) { day in
                        Text(day)
                            .font(.system(size: 18, weight: .bold))
                            .frame(maxWidth: .infinity)
                    }
                }
                .padding(.horizontal)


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


            VStack(spacing: -10) {
                HStack(spacing: 5) {
                    ForEach(0..<7, id: \.self) { dayOffset in
                        let currentDate = Calendar(identifier: .gregorian).date(byAdding: .day, value: dayOffset, to: currentWeekStart) ?? Date()
                        let normalizedDate = normalizeToMidnightUTC(currentDate)
                        VStack {
                            Text(getDayOfMonth(from: normalizedDate))
                                .font(.system(size: 22, weight: selectedDate == normalizedDate ? .bold : .regular))
                                .foregroundColor(.black)
                                .frame(width: 33, height: 33)
                                .background(selectedDate == normalizedDate ? Color("AccentColor") : Color.clear)
                                .cornerRadius(20)
                                .onTapGesture {
                                    selectedDate = normalizedDate
                                    fetchTimeBlocks()
                                }
                        }
                        .frame(maxWidth: .infinity)
                    }
                }
                .padding(.horizontal, 40)
            }


            Text(getFullFormattedDate(from: selectedDate))
                .font(.title2)
                .foregroundColor(.black)
                .padding()

            // display time blocks
            ScrollView {
                if timeBlocks.isEmpty {
                    Text("No time blocks available for this date.")
                        .foregroundColor(.gray)
                        .padding()
                } else {
                    VStack(spacing: 20) {
                        ForEach(timeBlocks) { block in
                            HStack(alignment: .center, spacing: 8) {

                                // time text
                                VStack(alignment: .leading, spacing: 5) {
                                    Text("\(TimeBlock.formatTime(time: block.startTime)) \n\n\n\(TimeBlock.formatTime(time: block.endTime))")
                                        .foregroundColor(.black)
                                        .font(.system(size: 14, weight: .bold))
                                }
                                .frame(width: 70, alignment: .leading) // Fixed width for time column

                                // purple square
                                VStack(alignment: .leading, spacing: 5) {
                                    Text(block.title)
                                        .font(.headline)
                                        .foregroundColor(.white)
                                        .fixedSize(horizontal: false, vertical: true)
                                        .multilineTextAlignment(.leading)

                                    if !block.description.isEmpty {
                                        Text(block.description)
                                            .font(.subheadline)
                                            .foregroundColor(.white)
                                            .fixedSize(horizontal: false, vertical: true)
                                            .multilineTextAlignment(.leading)
                                    }
                                }
                                .padding(20)
                                .background(Color("AccentColor"))
                                .cornerRadius(12)
                                .frame(maxWidth: .infinity, minHeight: 60, alignment: .leading)
                            }
                            .onTapGesture {
                                timeBlockToEdit = block
                                showEditTimeBlockView = true
                            }
                            .padding(.vertical, 8)
                            .background(Color("Grey").opacity(0.1))
                            .cornerRadius(10)
                            .frame(maxWidth: .infinity)
                        }
                    }
                    .padding(.horizontal)

                }
            }

            Spacer()
        }
        .onAppear {
            fetchTimeBlocks()
        }
        .sheet(isPresented: $showEditTimeBlockView) {
            if let timeBlockToEdit = timeBlockToEdit {
                EditTimeBlockView(
                    timeBlock: timeBlockToEdit,
                    onSave: { updatedTimeBlock in
                        if let index = timeBlocks.firstIndex(where: { $0.id == updatedTimeBlock.id }) {
                            timeBlocks[index] = updatedTimeBlock // update locally
                        }
                        updateTimeBlock(timeBlock: updatedTimeBlock) // save to backend
                        showEditTimeBlockView = false
                    },
                    onDelete: { timeBlockId in
                        timeBlocks.removeAll { $0.id == timeBlockId } // delete locally
                        deleteTimeBlock(timeBlockId: timeBlockId) // delete from backend
                        showEditTimeBlockView = false
                    }
                )
            }
        }

        .sheet(isPresented: $showCreateTimeBlockView) {
            CreateTimeBlockView()
        }
        .toolbar {
            ToolbarItem(placement: .principal) {
                Text("Time Blocks").font(.title)
            }
            ToolbarItem(placement: .navigationBarTrailing) {
                Button(action: { showCreateTimeBlockView.toggle() }) {
                    Image(systemName: "plus")
                        .foregroundColor(Color("AccentColor"))
                        .font(.system(size: 20))
                }
            }
        }
    }

    func fetchTimeBlocks() {
        let dateFormatter = DateFormatter()
        dateFormatter.calendar = Calendar(identifier: .gregorian)
        dateFormatter.dateFormat = "yyyy-MM-dd"
        dateFormatter.timeZone = TimeZone.current
        let formattedDate = dateFormatter.string(from: selectedDate)

        guard let userID = UserDefaults.standard.value(forKey: "user_ID") as? Int else {
            print("User ID not found.")
            return
        }

        guard let url = URL(string: "http://127.0.0.1:5000/list_timeblocks?date=\(formattedDate)&user_ID=\(userID)") else {
            print("Invalid URL.")
            return
        }

        URLSession.shared.dataTask(with: url) { data, response, error in
            if let error = error {
                print("Failed to fetch data: \(error.localizedDescription)")
                return
            }

            guard let data = data else {
                print("No data received.")
                return
            }

            do {
                let decodedResponse = try JSONDecoder().decode(TimeBlockResponse.self, from: data)
                DispatchQueue.main.async {
                    
                    self.timeBlocks = decodedResponse.timeBlocks.sorted {
                        $0.startTime < $1.startTime
                    }
                }
            } catch {
                print("Failed to decode time blocks: \(error)")
            }
        }.resume()
    }
    func updateTimeBlock(timeBlock: TimeBlock) {
        guard let url = URL(string: "http://127.0.0.1:5000/update_time_block") else {
            print("Invalid URL")
            return
        }

        let timeBlockData: [String: Any] = [
            "id": timeBlock.id,
            "title": timeBlock.title,
            "description": timeBlock.description,
            "start_time": timeBlock.startTime,
            "end_time": timeBlock.endTime,
            "date": formatDateForMySQL(timeBlock.date) // Ensure this field is included
        ]

        print("TimeBlock payload being sent: \(timeBlockData)")

        var request = URLRequest(url: url)
        request.httpMethod = "PUT"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try? JSONSerialization.data(withJSONObject: timeBlockData)

        URLSession.shared.dataTask(with: request) { data, response, error in
            if let error = error {
                print("Failed to update time block: \(error.localizedDescription)")
            } else {
                print("Time block updated successfully!")
            }
        }.resume()
    }
    func deleteTimeBlock(timeBlockId: Int) {
        guard let url = URL(string: "http://127.0.0.1:5000/delete_time_block") else {
            print("Invalid URL")
            return
        }

        let timeBlockData: [String: Any] = ["id": timeBlockId]

        var request = URLRequest(url: url)
        request.httpMethod = "DELETE"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try? JSONSerialization.data(withJSONObject: timeBlockData)

        URLSession.shared.dataTask(with: request) { data, response, error in
            if let error = error {
                print("Failed to delete time block: \(error.localizedDescription)")
            } else {
                print("Time block deleted successfully!")
            }
        }.resume()
    }


    func normalizeToMidnightUTC(_ date: Date) -> Date {
        let calendar = Calendar(identifier: .gregorian)
        var components = calendar.dateComponents([.year, .month, .day], from: date)
        components.hour = 0
        components.minute = 0
        components.second = 0
        return calendar.date(from: components)!
    }

    func getFullFormattedDate(from date: Date) -> String {
        let formatter = DateFormatter()
        formatter.calendar = Calendar(identifier: .gregorian)
        formatter.dateFormat = "EEEE, d MMMM yyyy"
        formatter.timeZone = TimeZone.current
        return formatter.string(from: date)
    }
    func formatDateForMySQL(_ date: Date) -> String {
        let dateFormatter = DateFormatter()
        dateFormatter.calendar = Calendar(identifier: .gregorian)
        dateFormatter.dateFormat = "yyyy-MM-dd" // MySQL-compatible format
        return dateFormatter.string(from: date)
    }



    func getDayOfMonth(from date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "d"
        return formatter.string(from: date)
    }

    func goToPreviousWeek() {
        currentWeekStart = Calendar.current.date(byAdding: .day, value: -7, to: currentWeekStart) ?? currentWeekStart
    }

    func goToNextWeek() {
        currentWeekStart = Calendar.current.date(byAdding: .day, value: 7, to: currentWeekStart) ?? currentWeekStart
    }
    
}

// MARK: - Preview
struct TimeBlockView_Previews: PreviewProvider {
    static var previews: some View {
        TimeBlockView()
    }
}
