//
//  ContentView.swift
//  Echo
//
//  Created by Tingting Huang on 2026/7/3.
//

import SwiftUI

struct ContentView: View {
    @State private var recordPath: [AppRoute] = []

    var body: some View {
        TabView {
            NavigationStack(path: $recordPath) {
                HomeView { script in
                    recordPath.append(.script(script))
                }
                .navigationDestination(for: AppRoute.self) { route in
                    switch route {
                    case .script(let script):
                        ScriptView(script: script)
                    }
                }
            }
            .tabItem {
                Label("记录", systemImage: "mic")
            }

            NavigationStack {
                JournalBookView()
            }
            .tabItem {
                Label("日记", systemImage: "book")
            }

            NavigationStack {
                StudyView()
            }
            .tabItem {
                Label("学习", systemImage: "brain.head.profile")
            }

            NavigationStack {
                PlaceholderTabView(
                    title: "我的",
                    systemImage: "person",
                    message: "学习统计和设置会放在这里。"
                )
            }
            .tabItem {
                Label("我的", systemImage: "person")
            }
        }
        .tint(.echoPurple)
    }
}

enum AppRoute: Hashable {
    case script(VlogScriptDraft)
}

struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
    }
}
