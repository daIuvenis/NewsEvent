//
//  NewsEventApp.swift
//  NewsEvent
//
//  Created by User on 18/08/2025.
//

import SwiftUI
import GoogleMobileAds

@available(iOS 17.0, *)
@main
struct NewsEventApp: App {
    init() {
        configureURLCache()
        MobileAds.shared.start(completionHandler: nil)
    }
    
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}
