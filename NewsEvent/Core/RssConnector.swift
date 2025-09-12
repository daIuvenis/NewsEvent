//
//  BBCRssConnector.swift
//  NewsEvent
//
//  Created by User on 21/08/2025.
//
import Foundation
import FeedKit

protocol RssConnecting {
    func fetchNews(for link: RssLink, maxCacheAge: TimeInterval) async throws -> [NewsArticle]
}

final class RssConnector: RssConnecting {
    static let shared = RssConnector()
    
    private let session: URLSession
    private let cache: FeedCaching
    
    init(session: URLSession? = nil, cache: FeedCaching = FeedCache.shared) {
        self.session = session ?? NetworkCacheManager.shared.makeSession()
        self.cache = cache
    }
    
    func fetchNews(
        for link: RssLink,
        maxCacheAge: TimeInterval = 15 * 60
    ) async throws -> [NewsArticle] {
        if let cachedArticles = try await getCachedArticlesIfValid(for: link, maxAge: maxCacheAge) {
            return cachedArticles
        }
        
        let (data, response) = try await fetchDataFromNetwork(for: link)
        
        if try await handleNotModifiedResponse(response, for: link) {
            return try await getStaleArticles(from: link)
        }
        
        let articles = try parseArticles(from: data, for: link)
        
        await cacheArticles(articles, for: link)
        
        return articles
    }
    
    private func getCachedArticlesIfValid(for link: RssLink, maxAge: TimeInterval) async throws -> [NewsArticle]? {
        do {
            return try cache.load(for: link.cacheKey, maxAge: maxAge)
        } catch CacheError.cacheExpired, CacheError.fileNotFound {
            return nil
        } catch {
            throw RssError.cacheError(error)
        }
    }

    private func getStaleArticles(from link: RssLink) async throws -> [NewsArticle] {
        do {
            return try cache.load(for: link.cacheKey, maxAge: .greatestFiniteMagnitude)
        } catch {
            throw RssError.cacheMiss
        }
    }

    private func cacheArticles(_ articles: [NewsArticle], for link: RssLink) async {
        do {
            try cache.save(articles, for: link.cacheKey)
        } catch {
            print("Failed to cache articles: \(error.localizedDescription)")
        }
    }

    private func fetchDataFromNetwork(for link: RssLink) async throws -> (Data, URLResponse) {
        var request = URLRequest(url: link.url)
        request.setValue("NewsEvent/1.0 (iOS; SwiftUI)", forHTTPHeaderField: "User-Agent")
        addCacheHeaders(to: &request, for: link.cacheKey)
        
        do {
            return try await session.data(for: request)
        } catch {
            throw RssError.networkError(error)
        }
    }

    private func handleNotModifiedResponse(_ response: URLResponse, for link: RssLink) async throws -> Bool {
        guard let httpResponse = response as? HTTPURLResponse else { return false }
        
        if httpResponse.statusCode == 304 {
            return true
        }
        
        updateCacheHeaders(from: response, for: link.cacheKey)
        return false
    }

    private func parseArticles(from data: Data, for link: RssLink) throws -> [NewsArticle] {
        do {
            return try parseRSSFeed(data: data, for: link)
        } catch {
            throw RssError.parsingError(error)
        }
    }
    
    private func addCacheHeaders(to request: inout URLRequest, for cacheKey: String) {
        if let etag = cache.eTag(for: cacheKey) {
            request.setValue(etag, forHTTPHeaderField: "If-None-Match")
        }
        
        if let lastModified = cache.lastModified(for: cacheKey) {
            request.setValue(lastModified, forHTTPHeaderField: "If-Modified-Since")
        }
    }
        
    private func updateCacheHeaders(from response: URLResponse, for cacheKey: String) {
        guard let httpResponse = response as? HTTPURLResponse else { return }
        
        if let etag = httpResponse.value(forHTTPHeaderField: "ETag") {
            cache.setETag(etag, for: cacheKey)
        }
        
        if let lastModified = httpResponse.value(forHTTPHeaderField: "Last-Modified") {
            cache.setLastModified(lastModified, for: cacheKey)
        }
    }
        
    private func handleNotModifiedResponse(for cacheKey: String) throws -> [NewsArticle] {
        guard let cachedArticles = try? cache.load(for: cacheKey, maxAge: .greatestFiniteMagnitude) else {
            throw RssError.cacheMiss
        }
        return cachedArticles
    }
    
    private func parseRSSFeed(data: Data, for link: RssLink) throws -> [NewsArticle] {
        let parser = FeedParser(data: data)
        let result = try parser.parse().get()
        
        guard let rssFeed = result.rssFeed else {
            throw RssError.invalidFeedFormat
        }
        
        return (rssFeed.items ?? [])
            .compactMap { item in
                createNewsArticle(from: item, rssFeed: rssFeed, link: link)
            }
            .sorted { $0.pubDate > $1.pubDate }
    }
        
    private func createNewsArticle(from item: RSSFeedItem, rssFeed: RSSFeed, link: RssLink) -> NewsArticle? {
        guard let title = item.title, let linkString = item.link else { return nil }
        
        return NewsArticle(
            guid: item.guid?.value ?? item.link,
            provider: rssFeed.title ?? link.providerName,
            title: title,
            link: linkString,
            description: item.description,
            detailsDescription: "",
            pubDate: item.pubDate ?? Date(),
            mediaThumbnail: extractImageURL(from: item)
        )
    }
    
    private func extractImageURL(from item: RSSFeedItem) -> String? {
        if let contents = item.media?.mediaContents, !contents.isEmpty {
            let best = contents.max {
                let l = ($0.attributes?.width ?? 0) * ($0.attributes?.height ?? 0)
                let r = ($1.attributes?.width ?? 0) * ($1.attributes?.height ?? 0)
                return l < r
            }
            if let u = best?.attributes?.url?.trimmingCharacters(in: .whitespacesAndNewlines),
               !u.isEmpty { return u }
        }
        
        if let thumbs = item.media?.mediaThumbnails, !thumbs.isEmpty {
            let best = thumbs.max { ($0.attributes?.width ?? "0") < ($1.attributes?.width ?? "0") }
            if let u = best?.attributes?.url?.trimmingCharacters(in: .whitespacesAndNewlines),
               !u.isEmpty { return u }
        }
        
        if let u = item.enclosure?.attributes?.url,
           !u.isEmpty { return u }
        
        return nil
    }
}



enum RssLink {
    case bbcNews
    case nytWorld
    case polygon
    
    var url: URL {
        switch self {
        case .bbcNews:
            return URL(string: "https://feeds.bbci.co.uk/news/rss.xml")!
        case .nytWorld:
            return URL(string: "https://rss.nytimes.com/services/xml/rss/nyt/World.xml")!
        case .polygon:
            return URL(string: "https://www.polygon.com/feed/")!
        }
    }
    
    var cacheKey: String {
        switch self {
        case .bbcNews: return "bbcNews"
        case .nytWorld: return "nytWorld"
        case .polygon: return "polygon"
        }
    }
    
    var providerName: String {
        switch self {
        case .bbcNews: return "BBC"
        case .nytWorld: return "NYT"
        case .polygon: return "POL"
        }
    }
}

enum RssError: Error, LocalizedError {
    case cacheMiss
    case invalidFeedFormat
    case networkError(Error)
    case cacheError(Error)
    case parsingError(Error)
    
    var errorDescription: String? {
        switch self {
        case .cacheMiss:
            return "Cache data is missing"
        case .invalidFeedFormat:
            return "Invalid RSS feed format"
        case .networkError(let error):
            return "Network error: \(error.localizedDescription)"
        case .cacheError(let error):
            return "Cache error: \(error.localizedDescription)"
        case .parsingError(let error):
            return "Parsing error: \(error.localizedDescription)"
        }
    }
}
