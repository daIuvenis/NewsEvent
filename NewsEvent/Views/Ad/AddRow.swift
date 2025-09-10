//
//  AddRow.swift
//  NewsEvent
//
//  Created by Anna Baidakova on 04/09/2025.
//
import SwiftUI

struct AdRow: View {
    var body: some View {
        BannerAdView(adUnitID: AppConfig.bannerAdUnitID)
            .frame(height: 120)
            .padding(.vertical, 8)
    }
}


enum AppConfig {
    private static let adUnitIDs = Bundle.main.infoDictionary?["AdUnitIDs"] as? [String: String] ?? [:]
    
    static var bannerAdUnitID: String {
        adUnitIDs["BannerAdUnitID"] ?? ""
    }
    
    static var interstitialAdUnitID: String {
        adUnitIDs["InterstitialAdUnitID"] ?? ""
    }
}
