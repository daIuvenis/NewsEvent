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
    
    init() {
        let saved = FeedCache.shared.loadSaved()
        self.savedIDs = Set(saved.map(\.id))
    }
    
    private let pageSize = 10
    
    private var items: [NewsArticle] = []
    
    var visibleArticles: [NewsArticle] {
        Array(articles.prefix(visibleCount))
    }
    
    private let monitor = NetworkMonitor.shared
    
    @MainActor
    func loadNews() async {
        guard !isLoading else { return }
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }
        
        let links: [RssLink] = [.bbcNews, .nytWorld, .polygon]
        
        guard NetworkMonitor.shared.isConnected else {
            let cached = links
                .compactMap {
                    FeedCache.shared.load(
                        for: $0.cacheKey,
                        maxAge: .greatestFiniteMagnitude
                    )
                }
                .flatMap { $0 }
            
            let unique = dedupByIDKeepingNewest(cached)
            let sorted = unique.sorted { $0.pubDate > $1.pubDate }
            
            self.articles = sorted
            self.visibleCount = min(pageSize, sorted.count)
            return
        }
        
        do {
            var fetchedAll: [NewsArticle] = []
            try await withThrowingTaskGroup(of: [NewsArticle].self) { group in
                for link in links {
                    group.addTask { try await RssConnector.shared.fetchNews(for: link) }
                }
                for try await batch in group {
                    fetchedAll.append(contentsOf: batch)
                }
            }
            
            let unique = dedupByIDKeepingNewest(fetchedAll)
            let sorted = unique.sorted { $0.pubDate > $1.pubDate }
            
            self.articles = sorted
            self.visibleCount = min(pageSize, sorted.count)
            
        } catch {
            self.errorMessage = error.localizedDescription
            
            let cached = links
                .compactMap {
                    FeedCache.shared.load(
                        for: $0.cacheKey,
                        maxAge: .greatestFiniteMagnitude
                    )
                }
                .flatMap { $0 }
            
            if !cached.isEmpty {
                let unique = dedupByIDKeepingNewest(cached)
                let sorted = unique.sorted { $0.pubDate > $1.pubDate }
                self.articles = sorted
                self.visibleCount = min(pageSize, sorted.count)
            }
        }
        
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
    
    func dedupByIDKeepingNewest(_ articles: [NewsArticle]) -> [NewsArticle] {
        let grouped = Dictionary(grouping: articles, by: \.id)
        return grouped.values.compactMap { group in
            group.max(by: { $0.pubDate < $1.pubDate })
        }
    }
    
    func toggleSave(for article: NewsArticle) {
        if savedIDs.contains(article.id) {
            savedIDs.remove(article.id)
            FeedCache.shared.deleteSaved(id: article.id)
        } else {
            savedIDs.insert(article.id)
            var saved = FeedCache.shared.loadSaved()
            if !saved.contains(where: { $0.id == article.id }) {
                saved.append(article)
                FeedCache.shared.saveSaved(saved)
            }
        }
    }
    
    private func persistSavedArticles() {
        let saved = articles.filter { savedIDs.contains($0.id) }
        FeedCache.shared.saveSaved(saved)
    }
    
    func isSaved(_ article: NewsArticle) -> Bool {
        savedIDs.contains(article.id)
    }
}
