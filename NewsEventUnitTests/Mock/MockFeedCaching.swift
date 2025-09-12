//
//  MockFeedCaching.swift
//  NewsEvent
//
//  Created by Anna Baidakova on 11/09/2025.
//

import Foundation
@testable import NewsEvent

class MockFeedCaching: FeedCaching {
    var articlesByKey: [String: [NewsArticle]] = [:]
    var savedArticles: [NewsArticle] = []
    var etags: [String: String] = [:]
    var lastModifieds: [String: String] = [:]
    
    var shouldThrowError = false
    var cacheExpiredError = false
    
    func load(for key: String, maxAge: TimeInterval) throws -> [NewsArticle] {
        if shouldThrowError { throw CacheError.fileNotFound }
        if cacheExpiredError { throw CacheError.cacheExpired }
        
        return articlesByKey[key] ?? []
    }
    
    func save(_ articles: [NewsArticle], for key: String) throws {
        if shouldThrowError { throw CacheError.fileWriteFailed }
        articlesByKey[key] = articles
    }
    
    func eTag(for key: String) -> String? {
        return etags[key]
    }
    
    func setETag(_ etag: String?, for key: String) {
        etags[key] = etag
    }
    
    func lastModified(for key: String) -> String? {
        return lastModifieds[key]
    }
    
    func setLastModified(_ lastModified: String?, for key: String) {
        lastModifieds[key] = lastModified
    }
    
    func loadSaved() throws -> [NewsArticle] {
        if shouldThrowError { throw CacheError.fileNotFound }
        return savedArticles
    }
    
    func saveSavedNews(_ articles: [NewsArticle]) throws {
        if shouldThrowError { throw CacheError.fileWriteFailed }
        self.savedArticles = articles
    }
    
    func deleteSaved(id: String) throws {
        savedArticles.removeAll { $0.id == id }
    }
    
    func updateArticleWithDescription(article: NewsArticle, description: String) throws {
        if let index = savedArticles.firstIndex(where: { $0.id == article.id }) {
            var updatedArticle = savedArticles[index]
            updatedArticle.detailsDescription = description
            savedArticles[index] = updatedArticle
        } else {
            var newArticle = article
            newArticle.detailsDescription = description
            savedArticles.append(newArticle)
        }
    }
}
