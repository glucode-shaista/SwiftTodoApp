//
//  ContentView.swift
//  ToDoWeather
//
//  Created by Shaista Naran Kara on 2025/08/25.
//

import SwiftUI

struct ContentView: View {
    var body: some View {
        VStack {
            Image(systemName: "globe")
                .imageScale(.large)
                .foregroundStyle(.tint)
            Text(String(localized: "hello_world"))
        }
        .padding()
    }
}

#Preview {
    ContentView()
}
