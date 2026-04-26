//
//  ContentView.swift
//  havi2.0
//
//  Root view: shows the persona picker until a persona is chosen,
//  then transitions into the main TabView.
//

import SwiftUI

struct ContentView: View {
    @StateObject private var state = AppState()

    var body: some View {
        Group {
            if state.customer == nil {
                PersonaPickerView()
                    .transition(.opacity)
            } else {
                MainTabView()
                    .transition(.opacity.combined(with: .move(edge: .trailing)))
            }
        }
        .animation(.easeInOut(duration: 0.35), value: state.customer)
        .environmentObject(state)
    }
}

#Preview {
    ContentView()
}
