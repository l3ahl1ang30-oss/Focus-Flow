//
//  EditTimeBlockView.swift
//  FOCUSFLOW
//
//  Created by Leah Liang on 25/1/2568 BE.
//

import SwiftUI

struct EditTimeBlockView: View {
    @State var timeBlock: TimeBlock
    @Environment(\.presentationMode) var presentationMode
    var onSave: (TimeBlock) -> Void
    var onDelete: (Int) -> Void

    var body: some View {
        NavigationView {
            Form {
                // title section
                Section(header: Text("Title")) {
                    TextField("Enter Title", text: $timeBlock.title)
                }

                // description section
                Section(header: Text("Description")) {
                    TextField("Enter Description", text: $timeBlock.description)
                }

                // start time section
                Section(header: Text("Start Time")) {
                    DatePicker(
                        "Select Start Time",
                        selection: Binding(
                            get: {
                                // convert starttime
                                let formatter = DateFormatter()
                                formatter.dateFormat = "HH:mm"
                                return formatter.date(from: timeBlock.startTime) ?? Date()
                            },
                            set: {
                                // convert date back
                                let formatter = DateFormatter()
                                formatter.dateFormat = "HH:mm"
                                timeBlock.startTime = formatter.string(from: $0)
                            }
                        ),
                        displayedComponents: .hourAndMinute
                    )
                }

                // end time section
                Section(header: Text("End Time")) {
                    DatePicker(
                        "Select End Time",
                        selection: Binding(
                            get: {
                                let formatter = DateFormatter()
                                formatter.dateFormat = "HH:mm"
                                return formatter.date(from: timeBlock.endTime) ?? Date()
                            },
                            set: {
                                let formatter = DateFormatter()
                                formatter.dateFormat = "HH:mm"
                                timeBlock.endTime = formatter.string(from: $0)
                            }
                        ),
                        displayedComponents: .hourAndMinute
                    )
                }

                // delete button section
                Section {
                    Button(action: {
                        onDelete(timeBlock.id) // Call onDelete callback
                        presentationMode.wrappedValue.dismiss()
                    }) {
                        Text("Delete Time Block")
                            .foregroundColor(.red)
                    }
                }
            }
            .navigationTitle("Edit Time Block")
            .navigationBarItems(
                leading: Button("Cancel") {
                    presentationMode.wrappedValue.dismiss()
                },
                trailing: Button("Save") {
                    onSave(timeBlock) // call onsave callback
                    presentationMode.wrappedValue.dismiss()
                }
            )
        }
    }
}

