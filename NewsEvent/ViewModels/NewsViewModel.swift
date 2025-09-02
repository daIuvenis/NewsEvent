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
    @Published var articles: [BBCNewsArticle] = []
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
    
    private var items: [BBCNewsArticle] = []

    var visibleArticles: [BBCNewsArticle] {
        Array(articles.prefix(visibleCount))
    }
    
    func loadNews() async {
        guard !isLoading else { return }
        isLoading = true; errorMessage = nil
        defer { isLoading = false }
        
        do {
            for link in [RssLink.bbcNews, .nytWorld, .polygon] {
                let fetched = try await RssConnector.shared.fetchNews(for: link)
                items.append(contentsOf: fetched)
            }
            
            let unique = dedupByIDKeepingNewest(items)
            let sorted = unique.sorted { $0.pubDate > $1.pubDate }
            self.articles = sorted
            self.visibleCount = min(pageSize, sorted.count)
        } catch {
            self.errorMessage = error.localizedDescription
        }
    }
    
    func loadMoreIfNeeded(current item: BBCNewsArticle?) {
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
    
    func dedupByIDKeepingNewest(_ articles: [BBCNewsArticle]) -> [BBCNewsArticle] {
        let grouped = Dictionary(grouping: articles, by: \.id)
        return grouped.values.compactMap { group in
            group.max(by: { $0.pubDate < $1.pubDate })
        }
    }
    
    func toggleSave(for article: BBCNewsArticle) {
        if savedIDs.contains(article.id) {
            savedIDs.remove(article.id)
            print(article)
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
    
    func isSaved(_ article: BBCNewsArticle) -> Bool {
        savedIDs.contains(article.id)
    }
}
