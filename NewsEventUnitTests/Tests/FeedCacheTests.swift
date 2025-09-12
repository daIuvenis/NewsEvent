//
//  FeedCacheTests.swift
//  NewsEventUnitTests
//
//  Created by Anna Baidakova on 12/09/2025.
//

import Testing
import Foundation
@testable import NewsEvent

struct FeedCacheTests {
    
    @Test("Save and load saved Articles")
    func saveAndLoadSavedArticles() throws {
        let tempDirectoryURL = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at: tempDirectoryURL, withIntermediateDirectories: true)
        
        defer {
            try? FileManager.default.removeItem(at: tempDirectoryURL)
        }
        
        let sut = FeedCache()
        let articles = [NewsArticle.mockBBCArticle(), NewsArticle.mockPolygonArticle()]
        
        try sut.saveSavedNews(articles)
        let loadedArticles = try sut.loadSaved()
        
        #expect(loadedArticles.count == 2)
        #expect(loadedArticles.first?.id == "test-bbc")
        #expect(loadedArticles.last?.id == "test-polygon")
    }
    
    @Test("Update description for existing article")
    func updateDescriptionForExistingArticle() throws {
        let sut = FeedCache()
        let article = NewsArticle.mockBBCArticle()
        try sut.saveSavedNews([article])
        let newDescription = "New description"
        
        try sut.updateArticleWithDescription(article: article, description: newDescription)
        let loadedArticles = try sut.loadSaved()
        
        #expect(loadedArticles.count == 1)
        #expect(loadedArticles.first?.detailsDescription == newDescription)
    }
    
    @Test("Delete saved article")
    func deleteSavedArticle() throws {
        let sut = FeedCache()
        let articles = [NewsArticle.mockBBCArticle(), NewsArticle.mockPolygonArticle()]
        try sut.saveSavedNews(articles)
        
        try sut.deleteSaved(id: "test-bbc")
        let remainingArticles = try sut.loadSaved()
        
        #expect(remainingArticles.count == 1)
        #expect(remainingArticles.first?.id == "test-polygon")
    }
}
