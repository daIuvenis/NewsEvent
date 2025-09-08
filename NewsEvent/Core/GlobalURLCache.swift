//
//  GlobalURLCache.swift
//  NewsEvent
//
//  Created by User on 25/08/2025.
//

import Foundation

final class NetworkCacheManager {
    static let shared = NetworkCacheManager()
    
    private init() {
        configureURLCache()
    }
    
    func configureURLCache() {
        URLCache.shared = URLCache(
            memoryCapacity: 50 * 1024 * 1024,
            diskCapacity: 200 * 1024 * 1024,
            diskPath: "URLCache"
        )
    }
    
    func makeSession() -> URLSession {
        let configuration = URLSessionConfiguration.default
        configuration.requestCachePolicy = .returnCacheDataElseLoad
        configuration.urlCache = URLCache.shared
        configuration.httpMaximumConnectionsPerHost = 4
        return URLSession(configuration: configuration)
    }
}
