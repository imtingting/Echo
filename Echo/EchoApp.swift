//
//  EchoApp.swift
//  Echo
//
//  Created by Tingting Huang on 2026/7/3.
//

import SwiftUI
import SwiftData

@main
struct EchoApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(for: [Vocabulary.self, SavedJournal.self])
    }
}
