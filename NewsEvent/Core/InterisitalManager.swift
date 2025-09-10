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
    private let minimumTimeBetweenAds: TimeInterval = 0.8
    
    private var interstitial: InterstitialAd?
    private var handledSessions = Set<UUID>()
    private var lastShowTime: Date?
    private let counterKey = "news_detail_open_count"
    
    override init() {
        super.init()
        preloadAd()
    }
}

extension InterstitialManager {
    
    func handleAdDisplay(for sessionID: UUID) {
        guard registerSession(sessionID) else { return }
        guard canShowAdNow() else { return }
        
        let sessionCount = incrementSessionCounter()
        
        if shouldShowAd(after: sessionCount) {
            showAdIfAvailable()
        } else {
            preloadAd()
        }
    }
}

private extension InterstitialManager {
    
    func registerSession(_ sessionID: UUID) -> Bool {
        guard !isSessionHandled(sessionID) else { return false }
        markSessionAsHandled(sessionID)
        return true
    }

    func isSessionHandled(_ sessionID: UUID) -> Bool {
        handledSessions.contains(sessionID)
    }

    func markSessionAsHandled(_ sessionID: UUID) {
        handledSessions.insert(sessionID)
    }
}

private extension InterstitialManager {
    
    func canShowAdNow() -> Bool {
        guard let lastShowTime = lastShowTime else { return true }
        return Date().timeIntervalSince(lastShowTime) >= minimumTimeBetweenAds
    }
}

private extension InterstitialManager {
    
    func incrementSessionCounter() -> Int {
        let newCount = getSessionCount() + 1
        saveSessionCount(newCount)
        return newCount
    }
    
    func getSessionCount() -> Int {
        UserDefaults.standard.integer(forKey: counterKey)
    }
    
    func saveSessionCount(_ count: Int) {
        UserDefaults.standard.set(count, forKey: counterKey)
    }
}

private extension InterstitialManager {
    
    func shouldShowAd(after sessionCount: Int) -> Bool {
        sessionCount.isMultiple(of: frequency)
    }
    
    func preloadAd() {
        InterstitialAd.load(with: adUnitID, request: Request()) { [weak self] ad, error in
            if let error = error {
                print("Failed to load ad: \(error.localizedDescription)")
                return
            }
            
            self?.interstitial = ad
            self?.interstitial?.fullScreenContentDelegate = self
        }
    }
    
    func showAdIfAvailable() {
        guard let ad = interstitial,
              let rootViewController = UIViewController.topMost else {
            preloadAd()
            return
        }
        
        ad.present(from: rootViewController)
        interstitial = nil
        lastShowTime = Date()
    }
}

extension InterstitialManager {
    
    func adDidDismissFullScreenContent(_ ad: FullScreenPresentingAd) {
        preloadAd()
    }
}
