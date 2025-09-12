//
//  NewsViewModelTests.swift
//  NewsEvent
//
//  Created by Anna Baidakova on 12/09/2025.
//

import Testing
@testable
import NewsEvent

@MainActor
struct NewsViewModelTests {
    
    @Test("Fetch News online")
    func loadNewsOnline() async {
        let mockCache = MockFeedCaching()
        let mockConnector = MockRssConnector()
        let mockNetworkMonitor = MockNetworkMonitor()
        let sut = NewsViewModel(cache: mockCache, rssConnector: mockConnector, networkMonitor: mockNetworkMonitor)
        
        mockNetworkMonitor.isConnected = true
        let networkArticles = [NewsArticle.mockPolygonArticle(), NewsArticle.mockBBCArticle()]
        mockConnector.articlesToReturn = networkArticles
        
        await sut.loadNews()
        
        #expect(sut.isLoading == false)
        #expect(sut.errorMessage == nil)
        #expect(sut.articles.count == 2)
        #expect(sut.articles.last?.id == "test-bbc")
        #expect(sut.articles.first?.id == "test-polygon")
    }
    
    @Test("Load news from cache")
    func loadNewsOffline() async {
        let mockCache = MockFeedCaching()
        let mockConnector = MockRssConnector()
        let mockNetworkMonitor = MockNetworkMonitor()
        let sut = NewsViewModel(cache: mockCache, rssConnector: mockConnector, networkMonitor: mockNetworkMonitor)
        
        mockNetworkMonitor.isConnected = false
        let cachedArticles = [NewsArticle.mockBBCArticle()]
        mockCache.articlesByKey["bbcNews"] = cachedArticles
        
        await sut.loadNews()
        
        #expect(sut.isLoading == false)
        #expect(sut.articles.count == 1)
        #expect(sut.articles.first?.id == "test-bbc")
    }
    
    @Test("Add news to saved")
    func addArticleToSaved() {
        let mockCache = MockFeedCaching()
        let sut = NewsViewModel(cache: mockCache, rssConnector: MockRssConnector(), networkMonitor: MockNetworkMonitor())
        let article = NewsArticle.mockBBCArticle()
        #expect(sut.isSaved(article) == false)
        
        sut.toggleSave(for: article)
        
        #expect(sut.isSaved(article) == true)
        #expect(mockCache.savedArticles.contains(where: { $0.id == "test-bbc" }))
    }
    
    @Test("Delete news from saved")
    func removeArticleFromSaved() {
        let mockCache = MockFeedCaching()
        let sut = NewsViewModel(cache: mockCache, rssConnector: MockRssConnector(), networkMonitor: MockNetworkMonitor())
        let article = NewsArticle.mockBBCArticle()
        
        sut.toggleSave(for: article)
        
        #expect(sut.isSaved(article) == true)
        
        sut.toggleSave(for: article)
        
        #expect(sut.isSaved(article) == false)
        #expect(mockCache.savedArticles.isEmpty)
    }
}
