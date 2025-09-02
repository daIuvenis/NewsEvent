//
//  BBCRssConnector.swift
//  NewsEvent
//
//  Created by User on 21/08/2025.
//
import Foundation
import FeedKit

final class RssConnector {
    static let shared = RssConnector()
    private let session = makeSession()
    
    func fetchNews(
        for link: RssLink,
        maxCacheAge: TimeInterval = 15 * 60
    ) async throws -> [BBCNewsArticle] {
        if let cached = FeedCache.shared.load(for: link.cacheKey, maxAge: maxCacheAge) {
            return cached
        }
        
        var req = URLRequest(url: link.url)
        req.setValue("NewsEvent/1.0 (iOS; SwiftUI)", forHTTPHeaderField: "User-Agent")
        if let etag = FeedCache.shared.etag(for: link.cacheKey) {
            req.setValue(etag, forHTTPHeaderField: "If-None-Match")
        }
        if let lm = FeedCache.shared.lastModified(for: link.cacheKey) {
            req.setValue(lm, forHTTPHeaderField: "If-Modified-Since")
        }
        
        let (data, resp) = try await session.data(for: req)
        if let http = resp as? HTTPURLResponse, http.statusCode == 304 {
            if let stale = FeedCache.shared.load(for: link.cacheKey, maxAge: .greatestFiniteMagnitude) {
                return stale
            }
        }
        
        if let http = resp as? HTTPURLResponse {
            FeedCache.shared.setETag(http.value(forHTTPHeaderField: "ETag"), for: link.cacheKey)
            FeedCache.shared.setLastModified(http.value(forHTTPHeaderField: "Last-Modified"), for: link.cacheKey)
        }
        
        let parser = FeedParser(data: data)
        let feed = try parser.parse().get()
        guard let rss = feed.rssFeed else { return [] }
        
        let articles: [BBCNewsArticle] = (rss.items ?? [])
            .compactMap { item in
                guard let title = item.title, let linkStr = item.link else { return nil }
                let imageURL = self.extractImageURL(from: item)
                
                return BBCNewsArticle(
                    guid: item.link,
                    provider: rss.title ?? link.providerName,
                    title: title,
                    link: linkStr,
                    description: item.description,
                    detailsDescription: "",
                    pubDate: item.pubDate ?? Date(),
                    mediaThumbnail: imageURL
                )
            }
            .sorted { $0.pubDate > $1.pubDate }
        
        FeedCache.shared.save(articles, for: link.cacheKey)
        return articles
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
