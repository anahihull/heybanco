//
//  MainTabView.swift
//  havi2.0
//
//  Tab navigation shown after a persona has been selected.
//

import SwiftUI

struct MainTabView: View {
    @EnvironmentObject var state: AppState

    var body: some View {
        TabView {
            HomeView()
                .tabItem { Label("Inicio", systemImage: "house.fill") }

            ChatView()
                .tabItem { Label("Havi", systemImage: "sparkles") }

            GoalsView()
                .tabItem { Label("Metas", systemImage: "target") }

            ProfileView()
                .tabItem { Label("Perfil", systemImage: "person.crop.circle.fill") }
        }
        .tint(state.segment.color)
    }
}

#Preview {
    let s = AppState()
    s.selectPersona(SampleData.personas[2])
    return MainTabView().environmentObject(s)
}
