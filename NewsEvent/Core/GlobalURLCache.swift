//
//  GlobalURLCache.swift
//  NewsEvent
//
//  Created by User on 25/08/2025.
//

import Foundation

func configureURLCache() {
    URLCache.shared = URLCache(
        memoryCapacity: 50 * 1024 * 1024,
        diskCapacity: 200 * 1024 * 1024,
        diskPath: "URLCache"
    )
}

func makeSession() -> URLSession {
    let cfg = URLSessionConfiguration.default
    cfg.requestCachePolicy = .returnCacheDataElseLoad
    cfg.urlCache = URLCache.shared
    cfg.httpMaximumConnectionsPerHost = 4
    return URLSession(configuration: cfg)
}
