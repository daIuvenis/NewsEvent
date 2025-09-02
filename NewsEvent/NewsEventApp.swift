//
//  NewsEventApp.swift
//  NewsEvent
//
//  Created by User on 18/08/2025.
//

import SwiftUI

@available(iOS 17.0, *)
@main
struct NewsEventApp: App {
    init() { configureURLCache() }
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}
