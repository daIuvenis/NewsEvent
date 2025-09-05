//
//  DescriptionViewModel.swift
//  NewsEvent
//
//  Created by User on 28/08/2025.
//

import Foundation

@MainActor
final class DescriptionViewModel: ObservableObject {
    @Published var feedDescription: String?
    @Published var isLoading = false
    @Published var error: Error?
    
    func loadDescription(for article: NewsArticle) async {
        guard let url = URL(string: article.link) else { return }
        
        isLoading = true
        error = nil
        
        do {
            switch article.provider.trimmingCharacters(in: .whitespacesAndNewlines) {
            case "BBC News":
                if let description = try await DescriptionFeed.shared.fetchDescriptionFromBBCNews(from: url, article: article) {
                    feedDescription = description
                }
            case "Polygon.com":
                if let description = try await DescriptionFeed.shared.fetchDescriptionFromPolygon(from: url, article: article) {
                    feedDescription = description
                }
            default:
                feedDescription = article.description
            }
        } catch {
            self.error = error
            print("Error loading description: \(error)")
        }
        
        isLoading = false
    }
}
