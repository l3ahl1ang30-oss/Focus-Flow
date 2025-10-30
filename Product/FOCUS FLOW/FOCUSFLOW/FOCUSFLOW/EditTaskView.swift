import SwiftUI

struct EditTaskView: View {
    @State var task: UserTask //task being edited
    @Environment(\.presentationMode) var presentationMode // dismissing view
    var onSave: (UserTask) -> Void //saving task
    var onDelete: (Int) -> Void // deleting task

    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Title")) {
                    TextField("Enter title", text: $task.title)
                }

                Section(header: Text("Description")) {
                    TextField("Enter description", text: $task.description)
                }

                Section {
                    Toggle("Completed", isOn: $task.isCompleted)
                }

                Section {
                    Button(action: {
                        onDelete(task.id) // Delete task
                        presentationMode.wrappedValue.dismiss()
                    }) {
                        Text("Delete Task")
                            .foregroundColor(.red)
                    }
                }
            }
            .navigationTitle("Edit Task")
            .navigationBarItems(
                leading: Button("Cancel") {
                    presentationMode.wrappedValue.dismiss()
                },
                trailing: Button("Save") {
                    onSave(task) // Save changes
                    presentationMode.wrappedValue.dismiss()
                }
            )
        }
    }
}
