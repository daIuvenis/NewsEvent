//
//  SavedViewModel.swift
//  NewsEvent
//
//  Created by Anna Baidakova on 08/09/2025.
//

import Foundation
import Combine

@available(iOS 17.0, *)
@MainActor
final class SavedViewModel: ObservableObject {
    @Published var savedArticles: [NewsArticle] = []
    @Published var showError: Bool = false
    @Published var errorMessage: String? = nil
    
    private let cache: FeedCaching
    
    init(cache: FeedCaching = FeedCache.shared) {
        self.cache = cache
    }
    
    func loadSavedArticles() async {
        do {
            savedArticles = try cache.loadSaved()
        } catch {
            handleError(error, message: "Failed to load saved articles")
        }
    }
    
    func removeArticle(_ article: NewsArticle) {
        do {
            try cache.deleteSaved(id: article.id)
            // Update local state immediately for better UX
            savedArticles.removeAll { $0.id == article.id }
        } catch {
            handleError(error, message: "Failed to remove article")
            // Reload to ensure consistency
            Task {
                await loadSavedArticles()
            }
        }
    }
    
    private func handleError(_ error: Error, message: String) {
        errorMessage = "\(message): \(error.localizedDescription)"
        showError = true
        print(errorMessage ?? message)
    }
}
