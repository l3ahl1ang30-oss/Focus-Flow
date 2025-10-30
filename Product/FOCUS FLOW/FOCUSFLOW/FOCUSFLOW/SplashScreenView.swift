//
//  splashscreenview.swift
//  FOCUSFLOW
//
//  Created by Leah Liang on 22/8/2567 BE.
//
import SwiftUI

struct SplashScreenView: View {
    var body: some View {
        VStack {
            Spacer()  // pushes content towards the center
            
      
            Image("logo")
                .resizable()  // makes the image resizable
                .scaledToFit()  // image keeps its ratio
                .frame(width: 150, height: 150)
            
            Text("focus flow")
                .font(.title)
                .fontWeight(.bold)
                .padding(.top, -25)
            
            Spacer()
        }
        .background(Color.white)
        .edgesIgnoringSafeArea(.all)
    }
}


struct SplashScreenView_Previews: PreviewProvider {
    static var previews: some View {
        SplashScreenView()
    }
}
