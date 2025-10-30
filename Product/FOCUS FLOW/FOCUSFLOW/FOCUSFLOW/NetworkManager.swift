//
//  networkmanager.swift
//  FOCUSFLOW
//
//  Created by Leah Liang on 22/8/2567 BE.
//

import Foundation

// handle network requests
class NetworkManager: ObservableObject {
    // can be used throughout the app
    static let shared = NetworkManager()
    
    // base url for the backend server
    let baseURL = "http://127.0.0.1:5000"
    
    // only one instance of this class is created
    private init() {}
}


