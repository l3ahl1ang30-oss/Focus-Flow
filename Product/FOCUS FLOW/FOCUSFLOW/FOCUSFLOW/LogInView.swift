//
//  LogInView.swift
//  FOCUSFLOW
//
//  Created by Leah Liang on 14/9/2567 BE.
//

import SwiftUI

struct LoginView: View {
    // track if the user is logged in and their email.
    @Binding var isAuthenticated: Bool
    @Binding var userEmail: String?

    // track what the user types in the email and password fields.
    @State private var email: String = ""
    @State private var password: String = ""
    // display error or success messages to the user.
    @State private var loginMessage: String = ""

    var body: some View {
        VStack(spacing: 20) {
            // input field for the user's email
            TextField("Email", text: $email)
                .padding()
                .background(Color(.systemGray6))
                .cornerRadius(10)
                .autocapitalization(.none)
                .keyboardType(.emailAddress)

            // input field for the user's password, hidden for security
            SecureField("Password", text: $password)
                .padding()
                .background(Color(.systemGray6))
                .cornerRadius(10)

            // button to attempt login with the provided email and password
            Button(action: {
                loginUser(email: email, password: password) // calls the login function
            }) {
                Text("Login")
                    .foregroundColor(.white)
                    .padding()
                    .frame(maxWidth: .infinity)
                    .background(Color.blue)
                    .cornerRadius(10)
            }

            // displays any login error or success message
            Text(loginMessage)
                .foregroundColor(.red)
        }
        .padding()
    }


    func loginUser(email: String, password: String) {

        guard let url = URL(string: "http://127.0.0.1:5000/login") else { return }


        var request = URLRequest(url: url)
        request.httpMethod = "POST" // post request
        request.setValue("application/json", forHTTPHeaderField: "Content-Type") // sets content type to json

        let body: [String: String] = ["Email": email, "Password": password]
        request.httpBody = try? JSONSerialization.data(withJSONObject: body)

        URLSession.shared.dataTask(with: request) { data, response, error in

            if let error = error {
                DispatchQueue.main.async {
                    self.loginMessage = "Error: \(error.localizedDescription)"
                }
                return
            }

            guard let httpResponse = response as? HTTPURLResponse else {
                DispatchQueue.main.async {
                    self.loginMessage = "No response received"
                }
                return
            }

            // if the server responds with 200, mark the user as logged in
            if httpResponse.statusCode == 200 {
                DispatchQueue.main.async {
                    self.isAuthenticated = true // user is now logged in
                    self.userEmail = email // store the user's email
                }
            } else {

                DispatchQueue.main.async {
                    self.loginMessage = "Invalid credentials"
                }
            }
        }.resume()
    }
}

struct LoginView_Previews: PreviewProvider {
    static var previews: some View {

        LoginView(isAuthenticated: .constant(false), userEmail: .constant(nil))
    }
}

