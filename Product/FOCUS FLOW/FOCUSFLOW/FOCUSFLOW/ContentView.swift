//
//  ContentView.swift
//  FOCUSFLOW
//
//  Created by Leah Liang on 22/8/2567 BE.
//

import SwiftUI

struct ContentView: View {
    var body: some View {
        NavigationView {
            VStack {
                // link to the tasks page
                NavigationLink(destination: TaskView()) {
                    Text("tasks")
                        .font(.title)
                        .foregroundColor(.black)
                }

                // link to the reminders page
                NavigationLink(destination: ReminderView()) {
                    Text("reminders")
                        .font(.title)
                        .foregroundColor(.black)
                }
                .padding()

                // link to the time block page
                NavigationLink(destination: TimeBlockView()) {
                    Text("time block")
                        .font(.title)
                        .foregroundColor(.black)
                }
            }
        }
    }
}

struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()  
    }
}
