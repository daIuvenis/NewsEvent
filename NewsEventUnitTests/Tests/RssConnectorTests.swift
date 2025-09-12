//
//  RssConnectorTests.swift
//  NewsEvent
//
//  Created by Anna Baidakova on 12/09/2025.
//

import Testing
import Foundation
@testable
import NewsEvent

struct RssConnectorTests {
    @Test("Load news from cache")
    func fetchNewsFromValidCache() async throws {
        let mockCache = MockFeedCaching()
        let sut = RssConnector(session: makeMockSession(), cache: mockCache)
        let link = RssLink.bbcNews
        
        let cachedArticles = [NewsArticle.mockBBCArticle()]
        mockCache.articlesByKey[link.cacheKey] = cachedArticles
        
        let articles = try await sut.fetchNews(for: link)
        
        #expect(articles.count == 1)
        #expect(articles.first?.id == "test-bbc")
    }
    
    @Test("Fetch news from network when cache expired")
    func fetchNewsFromNetworkWhenCacheExpired() async throws {
        let mockCache = MockFeedCaching()
        let sut = RssConnector(session: makeMockSession(), cache: mockCache)
        let link = RssLink.bbcNews
        
        mockCache.cacheExpiredError = true
        let rssData = mockRSSFeedData().data(using: .utf8)!
        MockURLProtocol.mockResponses[link.url] = (rssData, HTTPURLResponse(url: link.url, statusCode: 200, httpVersion: "HTTP/1.1", headerFields: nil), nil)
        
        let articles = try await sut.fetchNews(for: link)
        
        #expect(articles.count == 1)
        #expect(articles.first?.title == "Test Title 1")
        #expect(mockCache.articlesByKey[link.cacheKey] != nil)
    }
    
    @Test("Load from old cache when we get 304 response")
    func fetchNewsFromStaleCacheOn304Response() async throws {
        let mockCache = MockFeedCaching()
        let sut = RssConnector(session: makeMockSession(), cache: mockCache)
        let link = RssLink.bbcNews
        
        mockCache.cacheExpiredError = true
        let staleArticles = [NewsArticle.mockBBCArticle()]
        mockCache.articlesByKey[link.cacheKey] = staleArticles
        MockURLProtocol.mockResponses[link.url] = (nil, HTTPURLResponse(url: link.url, statusCode: 304, httpVersion: "HTTP/1.1", headerFields: nil), nil)
        
        let articles = try await sut.fetchNews(for: link)
        
        #expect(articles.count == 1)
        #expect(articles.first?.id == "1")
    }
    
    
    //TODO: Mock helper
    private func makeMockSession() -> URLSession {
        let configuration = URLSessionConfiguration.ephemeral
        configuration.protocolClasses = [MockURLProtocol.self]
        return URLSession(configuration: configuration)
    }
    
    func mockRSSFeedData() -> String {
        return """
        <?xml version="1.0" encoding="UTF-8"?>
        <rss version="2.0">
        <channel>
            <title>Test Feed</title>
            <item>
                <title>Test Title 1</title>
                <link>https://mock.news/1</link>
                <guid>1</guid>
                <pubDate>Fri, 12 Sep 2025 08:00:00 GMT</pubDate>
                <description>Test Description 1</description>
            </item>
        </channel>
        </rss>
        """
        
    }
}
