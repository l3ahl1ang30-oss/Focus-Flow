//
//  createuserview.swift
//  FOCUSFLOW
//
//  Created by Leah Liang on 22/8/2567 BE.
//

import SwiftUI

struct CreateUserView: View {
    @Binding var isAuthenticated: Bool // tracks if user is logged in
    @Binding var userEmail: String? // stores the email after creating account
    @Binding var user_ID: Int?  // stores user ID

    @State private var username: String = ""
    @State private var email: String = ""
    @State private var password: String = ""
    @State private var errorMessage: String? = nil

    var body: some View {
        NavigationView {
            VStack {
                Text("Create Account")
                    .font(.largeTitle)
                    .padding(.bottom, 20)

                // username input
                TextField("Username", text: $username)
                    .padding()
                    .background(Color(.systemGray6))
                    .cornerRadius(8)
                    .padding(.bottom, 10)

                // email input
                TextField("Email", text: $email)
                    .padding()
                    .background(Color(.systemGray6))
                    .cornerRadius(8)
                    .padding(.bottom, 10)

                // password input
                SecureField("Password", text: $password)
                    .padding()
                    .background(Color(.systemGray6))
                    .cornerRadius(8)
                    .padding(.bottom, 20)

                // display any error messages
                if let errorMessage = errorMessage {
                    Text(errorMessage)
                        .foregroundColor(.red)
                        .padding(.bottom, 10)
                }

                // create account button
                Button(action: {
                    createUser(username: username, email: email, password: password)
                }) {
                    Text("Create Account")
                        .font(.headline)
                        .foregroundColor(.white)
                        .padding()
                        .frame(width: 200, height: 50)
                        .background(Color.blue)
                        .cornerRadius(10)
                }

                Spacer()

                // link to login view
                NavigationLink(destination: LoginView(isAuthenticated: $isAuthenticated, userEmail: $userEmail)) {
                    Text("Already have an account? Log in")
                        .foregroundColor(.blue)
                        .underline()
                }
                .padding(.top, 20)
            }
            .padding()
        }
    }

    // creating account
    func createUser(username: String, email: String, password: String) {
        guard let url = URL(string: "http://127.0.0.1:5000/create_user") else {
            print("Invalid URL")
            return
        }

        // prepare the request body
        let body: [String: Any] = ["Username": username, "Email": email, "Password": password]
        let finalBody = try? JSONSerialization.data(withJSONObject: body)

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = finalBody

        // send request
        URLSession.shared.dataTask(with: request) { data, response, error in
            if let error = error {
                DispatchQueue.main.async {
                    self.errorMessage = "Failed to create user: Please check all fields are filled"
                }
                return
            }

            // debugging
            if let data = data {
                print("Raw Response: \(String(data: data, encoding: .utf8) ?? "No response data")")

                do {
                    // Parse the response JSON
                    let jsonResponse = try JSONSerialization.jsonObject(with: data, options: []) as? [String: Any]
                    print("JSON Response: \(String(describing: jsonResponse))")  // Debugging

                    if let receivedUserID = jsonResponse?["user_ID"] as? Int {
                        DispatchQueue.main.async {
                            self.user_ID = receivedUserID
                            isAuthenticated = true
                            userEmail = email
                            UserDefaults.standard.set(receivedUserID, forKey: "user_ID")
                            print("Received user_ID: \(receivedUserID)")
                        }
                    } else {
                        DispatchQueue.main.async {
                            self.errorMessage = "Failed to create user: Please check all fields are filled"
                        }
                    }
                } catch {
                    DispatchQueue.main.async {
                        self.errorMessage = "Failed to create user: Please check all fields are filled"
                    }
                }
            } else {
                DispatchQueue.main.async {
                    self.errorMessage = "Failed to create user: Please check all fields are filled"
                }
            }
        }.resume()
    }

}

struct CreateUserView_Previews: PreviewProvider {
    static var previews: some View {
        CreateUserView(isAuthenticated: .constant(false), userEmail: .constant(nil), user_ID: .constant(nil))
    }
}
