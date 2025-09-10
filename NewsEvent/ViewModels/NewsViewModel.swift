//
//  NewsViewModel.swift
//  NewsEvent
//
//  Created by User on 19/08/2025.
//

import SwiftUI
import Combine

@available(iOS 17.0, *)
@MainActor
final class NewsViewModel: ObservableObject {
    
    @Published var articles: [NewsArticle] = []
    @Published var isLoading: Bool = false
    @Published var errorMessage: String? = nil
    @Published var isSaved: Bool = false
    @Published private(set) var visibleCount: Int = 0
    @Published var isLoadingMore = false
    @Published private(set) var savedIDs: Set<String> = []
        
    private let cache: FeedCaching
    private let rssConnector: RssConnecting
    private let networkMonitor: NetworkMonitoring
    private let pageSize = 10
    private var hasLoadedSavedArticles = false
        
    init(
        cache: FeedCaching = FeedCache.shared,
        rssConnector: RssConnecting = RssConnector.shared,
        networkMonitor: NetworkMonitoring = NetworkMonitor.shared
    ) {
        self.cache = cache
        self.rssConnector = rssConnector
        self.networkMonitor = networkMonitor
    }
    
    // MARK: - Public Methods
    
    func loadInitialData() async {
        await loadSavedArticles()
        await loadNews()
    }
    
    func loadNews() async {
        guard !isLoading else { return }
        
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }
        
        let links: [RssLink] = [.bbcNews, .nytWorld, .polygon]
        
        guard networkMonitor.isConnected else {
            await loadFromCache(links: links)
            return
        }
        
        await fetchFromNetwork(links: links)
    }
    
    func loadMoreIfNeeded(current item: NewsArticle?) {
        guard !isLoading, !isLoadingMore, visibleCount < articles.count else { return }
        guard let item, let idx = articles.firstIndex(of: item) else { return }
        
        if idx >= visibleCount - 3 {
            isLoadingMore = true
            Task { @MainActor in
                try? await Task.sleep(nanoseconds: 150_000_000)
                visibleCount = min(visibleCount + pageSize, articles.count)
                isLoadingMore = false
            }
        }
    }
    
    func toggleSave(for article: NewsArticle) {
        if savedIDs.contains(article.id) {
            removeFromSaved(article)
        } else {
            addToSaved(article)
        }
    }
    
    func isSaved(_ article: NewsArticle) -> Bool {
        savedIDs.contains(article.id)
    }
    
    var visibleArticles: [NewsArticle] {
        Array(articles.prefix(visibleCount))
    }
}

// MARK: - Private Methods
@available(iOS 17.0, *)
private extension NewsViewModel {
    
    func loadSavedArticles() async {
        guard !hasLoadedSavedArticles else { return }
        
        do {
            let saved = try cache.loadSaved()
            self.savedIDs = Set(saved.map(\.id))
            self.hasLoadedSavedArticles = true
        } catch {
            print("Failed to load saved articles: \(error.localizedDescription)")
            self.savedIDs = []
        }
    }
    
    func loadFromCache(links: [RssLink]) async {
        var cachedArticles: [NewsArticle] = []
        
        for link in links {
            do {
                if let articles = try? cache.load(for: link.cacheKey, maxAge: .greatestFiniteMagnitude) {
                    cachedArticles.append(contentsOf: articles)
                }
            }
        }
        
        if !cachedArticles.isEmpty {
            updateArticles(with: cachedArticles)
        } else {
            self.errorMessage = "No internet connection and no cached data available"
        }
    }
    
    func fetchFromNetwork(links: [RssLink]) async {
        do {
            var fetchedAll: [NewsArticle] = []
            
            try await withThrowingTaskGroup(of: [NewsArticle].self) { group in
                for link in links {
                    group.addTask {
                        try await self.rssConnector.fetchNews(for: link, maxCacheAge: 15 * 60)
                    }
                }
                
                for try await batch in group {
                    fetchedAll.append(contentsOf: batch)
                }
            }
            
            updateArticles(with: fetchedAll)
            
        } catch {
            self.errorMessage = error.localizedDescription
            await loadFromCache(links: links)
        }
    }
    
    func updateArticles(with newArticles: [NewsArticle]) {
        let unique = removeDuplicatesKeepingNewest(newArticles)
        let sorted = unique.sorted { $0.pubDate > $1.pubDate }
        
        self.articles = sorted
        self.visibleCount = min(pageSize, sorted.count)
    }
    
    func removeDuplicatesKeepingNewest(_ articles: [NewsArticle]) -> [NewsArticle] {
        var newestArticlesByID: [String: NewsArticle] = [:]
        
        for article in articles {
            if let existingArticle = newestArticlesByID[article.id],
               existingArticle.pubDate > article.pubDate {
                continue
            }
            newestArticlesByID[article.id] = article
        }
        
        return Array(newestArticlesByID.values)
    }
    
    func addToSaved(_ article: NewsArticle) {
        savedIDs.insert(article.id)
        
        do {
            var saved = try cache.loadSaved()
            if !saved.contains(where: { $0.id == article.id }) {
                saved.append(article)
                try cache.saveSavedNews(saved)
            }
        } catch {
            print("Failed to save article: \(error.localizedDescription)")
            savedIDs.remove(article.id)
        }
    }
    
    func removeFromSaved(_ article: NewsArticle) {
        savedIDs.remove(article.id)
        
        do {
            try cache.deleteSaved(id: article.id)
        } catch {
            print("Failed to delete saved article: \(error.localizedDescription)")
            savedIDs.insert(article.id)
        }
    }
}

// MARK: - NetworkMonitoring Protocol
protocol NetworkMonitoring {
    var isConnected: Bool { get }
}

extension NetworkMonitor: NetworkMonitoring {}
