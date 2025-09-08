//
//  DescriptionFeed.swift
//  NewsEvent
//
//  Created by User on 28/08/2025.
//

import Foundation
import SwiftSoup

final class DescriptionFeed {
    static let shared = DescriptionFeed()
    
    private let cache: FeedCaching
    
    init(cache: FeedCaching = FeedCache.shared) {
        self.cache = cache
    }
    
    func fetchDescriptionFromBBCNews(
            from url: URL,
            article: NewsArticle? = nil,
            maxCacheAge: TimeInterval = 15 * 60
    ) async throws -> String? {
        
        if let cachedDescription = try getCachedDescription(for: url, maxCacheAge: maxCacheAge) {
            return cachedDescription
        }
        
        let (data, _) = try await URLSession.shared.data(from: url)
        guard let html = String(data: data, encoding: .utf8) else { return nil }
        let doc = try SwiftSoup.parse(html)
        
        if let mainContent = try? doc.select("main").first() {
            let textBlocks = try mainContent.select("div[data-component=text-block]")
            var allText = ""
            
            for block in textBlocks {
                let paragraphs = try block.select("p")
                for paragraph in paragraphs {
                    if let text = try? paragraph.text(), !text.isEmpty {
                        allText += text + "\n\n"
                    }
                }
            }
            
            if let article = article {
                try saveDescriptionToCache(
                    allText,
                    article: article,
                    for: url
                )
            }
            
            return try fetchDescription(
                allText: allText,
                article: article,
                stringUrl: url.absoluteString
            )
        }
        
        return nil
    }
    
    func fetchDescriptionFromPolygon(
            from url: URL,
            article: NewsArticle,
            maxCacheAge: TimeInterval = 15 * 60
    ) async throws -> String? {
        var allText = ""
        
        if let cachedDescription = try getCachedDescription(for: url, maxCacheAge: maxCacheAge) {
            return cachedDescription
        }
        
        let (data, _) = try await URLSession.shared.data(from: url)
        guard let html = String(data: data, encoding: .utf8) else { return nil }
        let doc = try SwiftSoup.parse(html)
        
        if let articleBody = try? doc.select("section[id=article-body]").first() {
            let paragraphs = try articleBody.select("p")
            for paragraph in paragraphs {
                if let text = try? paragraph.text(), !text.isEmpty {
                    allText += text + "\n\n"
                }
            }
        }
        
        try saveDescriptionToCache(allText, article: article, for: url)
        
        return try fetchDescription(
            allText: allText,
            article: article,
            stringUrl: url.absoluteString
        )
    }
    
    private func getCachedDescription(for url: URL, maxCacheAge: TimeInterval) throws -> String? {
        let stringUrl = url.absoluteString
        
        do {
            let cachedArticles = try cache.loadSaved()
            
            return cachedArticles
                .first { $0.link == url.absoluteString }?
                .detailsDescription?
                .trimmingCharacters(in: .whitespacesAndNewlines)
                .isEmpty == false
            ? cachedArticles.first { $0.link == url.absoluteString }?.detailsDescription
            : nil
            
        } catch {
            return nil
        }
    }
    
    private func saveDescriptionToCache(
            _ description: String,
            article: NewsArticle,
            for url: URL
    ) throws {
        let trimmedDescription = description.trimmingCharacters(in: .whitespacesAndNewlines)
        
        guard !trimmedDescription.isEmpty else { return }
        
        do {
            try cache.updateArticleWithDescription(
                article: article,
                description: trimmedDescription
            )
        } catch {
            print("Failed to save description to cache: \(error.localizedDescription)")
        }
    }
    
    private func fetchDescription(
            allText: String,
            article: NewsArticle?,
            stringUrl: String
    ) throws -> String {
        let trimmedDescription = allText.trimmingCharacters(in: .whitespacesAndNewlines)
        
        if let article = article {
            do {
                try cache.updateArticleWithDescription(
                    article: article,
                    description: trimmedDescription
                )
            } catch {
                print("Failed to update article description: \(error.localizedDescription)")
            }
        }
        
        return trimmedDescription
    }
}
