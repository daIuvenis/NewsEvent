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
    
    func fetchDescriptionFromBBCNews(
        from url: URL,
        article: BBCNewsArticle? = nil,
        maxCacheAge: TimeInterval = 15 * 60
    ) async throws -> String? {
        
        if let cachedDescription = getCachedDescription(for: url, maxCacheAge: maxCacheAge) {
            print("cache")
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
            saveDescriptionToCache(
                allText,
                article: article!,
                for: url
            )
            return returnDescription(
                allText: allText,
                article: article!,
                stringUrl: url.absoluteString
            )
            
        }
        
        return nil
    }
    
    func fetchDescriptionFromPolygon(
        from url: URL,
        article: BBCNewsArticle,
        maxCacheAge: TimeInterval = 15 * 60
    ) async throws -> String? {
        var allText = ""
        
        if let cachedDescription = getCachedDescription(for: url, maxCacheAge: maxCacheAge) {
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
        saveDescriptionToCache(allText, article: article, for: url)
        
        return returnDescription(
            allText: allText,
            article: article,
            stringUrl: url.absoluteString
        )
    }
    
    private func getCachedDescription(for url: URL, maxCacheAge: TimeInterval) -> String? {
        let stringUrl = url.absoluteString
        
        guard let cachedArticles = FeedCache.shared.load(for: stringUrl, maxAge: maxCacheAge) else {
            return nil
        }
        print("for url \(stringUrl)")

        return cachedArticles
            .first { $0.link == url.absoluteString }?
            .detailsDescription?
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .isEmpty == false
        ? cachedArticles.first?.detailsDescription
        : nil
        
    }
    
    private func saveDescriptionToCache(
        _ description: String,
        article: BBCNewsArticle,
        for url: URL
    ) {
        let trimmedDescription = description.trimmingCharacters(in: .whitespacesAndNewlines)
        
        guard !trimmedDescription.isEmpty else { return }
        FeedCache.shared.updateArticleWithDescription(
            article: article,
            description: trimmedDescription
        )
    }
    
    private func returnDescription(
        allText: String,
        article: BBCNewsArticle,
        stringUrl: String
    ) -> String {
        let trimmedDescription = allText.trimmingCharacters(in: .whitespacesAndNewlines)
        
        FeedCache.shared.updateArticleWithDescription(article: article, description: trimmedDescription)
        return trimmedDescription
    }
}
