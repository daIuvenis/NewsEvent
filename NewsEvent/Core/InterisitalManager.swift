//
//  InterisitalManager.swift
//  NewsEvent
//
//  Created by Anna Baidakova on 04/09/2025.
//

import Foundation
import GoogleMobileAds
import UIKit

final class InterstitialManager: NSObject, FullScreenContentDelegate {
    static let shared = InterstitialManager()
    
    private let adUnitID = "ca-app-pub-9023042309368018/9642059758"
    private let frequency = 2
    
    private var interstitial: InterstitialAd?
    private var handledSessions = Set<UUID>()
    private var lastShowTime: Date?
    private let counterKey = "news_detail_open_count"
    
    override init() {
        super.init()
        preload()
    }
    
    func registerOpenAndMaybeShow(sessionID: UUID) {
        guard !handledSessions.contains(sessionID) else { return }
        handledSessions.insert(sessionID)
        
        if let t = lastShowTime, Date().timeIntervalSince(t) < 0.8 {
            return
        }
        
        var count = UserDefaults.standard.integer(forKey: counterKey)
        count += 1
        UserDefaults.standard.set(count, forKey: counterKey)
        
        if count.isMultiple(of: frequency) {
            showAdIfAvailable()
        } else {
            preload()
        }
    }
    
    private func preload() {
        InterstitialAd.load(with: adUnitID, request: Request()) { [weak self] ad, error in
            if let error = error {
                print("Failed to load ad: \(error.localizedDescription)")
            }
            self?.interstitial = ad
            self?.interstitial?.fullScreenContentDelegate = self
        }
    }
    
    private func showAdIfAvailable() {
        guard let ad = interstitial,
              let root = Self.topViewController() else {
            preload()
            return
        }
        ad.present(from: root)
        interstitial = nil
    }
    
    func adDidDismissFullScreenContent(_ ad: FullScreenPresentingAd) {
        preload()
    }
    
    private static func topViewController() -> UIViewController? {
        let scenes = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }
        let window = scenes
            .first(where: { $0.activationState == .foregroundActive })?
            .windows.first(where: { $0.isKeyWindow })
        var top = window?.rootViewController
        while let presented = top?.presentedViewController { top = presented }
        return top
    }
}
