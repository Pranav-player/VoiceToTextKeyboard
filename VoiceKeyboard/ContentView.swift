//
//  ContentView.swift
//  VoiceKeyboard
//
//  Created by Pranav Bhatia on 06/01/26.
//

import SwiftUI


struct ContentView: View {
    var body: some View {
        VStack(spacing: 20) {
            Text("Voice Keyboard Demo")
                .font(.title)
            
            
            
            TextField("Type here using Voice Keyboard", text: .constant(""))
                .textFieldStyle(RoundedBorderTextFieldStyle())
                .padding()
        }
        .padding()
    }
}

struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
    }
}
