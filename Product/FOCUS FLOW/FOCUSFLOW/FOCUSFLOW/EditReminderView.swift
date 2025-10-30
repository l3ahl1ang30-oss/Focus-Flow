//
//  EditReminderView.swift
//  FOCUSFLOW
//
//  Created by Leah Liang on 24/1/2568 BE.
//
import SwiftUI

struct EditReminderView: View {
    @State var reminder: Reminder
    @Environment(\.presentationMode) var presentationMode
    var onSave: (Reminder) -> Void
    var onDelete: (Int) -> Void

    var body: some View {
        NavigationView {
            Form {
                // title section
                Section(header: Text("Title")) {
                    TextField("Enter title", text: $reminder.title)
                }

                // notified date section
                Section(header: Text("Notified Date")) {
                    DatePicker(
                        "Select Notified Time",
                        selection: Binding(
                            get: { reminder.alertTime ?? Date() }, // Default to current date if `alertTime` is nil
                            set: { reminder.alertTime = $0 }
                        ),
                        displayedComponents: [.hourAndMinute]
                    )
                }

                // delete button section
                Section {
                    Button(action: {
                        onDelete(reminder.id) // call ondelete
                        presentationMode.wrappedValue.dismiss()
                    }) {
                        Text("Delete Reminder")
                            .foregroundColor(.red)
                    }
                }
            }
            .navigationTitle("Edit Reminder")
            .navigationBarItems(
                leading: Button("Cancel") {
                    presentationMode.wrappedValue.dismiss()
                },
                trailing: Button("Save") {
                    onSave(reminder) // call onsave
                    presentationMode.wrappedValue.dismiss()
                }
            )
        }
    }
}

