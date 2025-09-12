//
//  MockRssConnector.swift
//  NewsEvent
//
//  Created by Anna Baidakova on 12/09/2025.
//

import Foundation
@testable import NewsEvent

class MockRssConnector: RssConnecting {
    var articlesToReturn: [NewsArticle] = []
    var shouldThrowError = false
    
    func fetchNews(for link: RssLink, maxCacheAge: TimeInterval) async throws -> [NewsArticle] {
        if shouldThrowError {
            throw RssError.networkError(URLError(.notConnectedToInternet))
        }
        return articlesToReturn
    }
}
