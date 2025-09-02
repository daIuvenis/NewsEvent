//
//  BBCRssConnector.swift
//  NewsEvent
//
//  Created by User on 21/08/2025.
//
import Foundation
import FeedKit

final class RssConnector {
    static let shared = RssConnector()
    
    func fetchBBCNews() async throws -> [BBCNewsArticle] {
        let url = URL(string: "https://feeds.bbci.co.uk/news/rss.xml")!
        let parser = FeedParser(URL: url)
        
        return try await withCheckedThrowingContinuation { continuation in
            parser.parseAsync(queue: .global(qos: .userInitiated)) { result in
                switch result {
                case .success(let feed):
                    guard let rss = feed.rssFeed else {
                        continuation.resume(returning: [])
                        return
                    }
                    
                    let articles = (rss.items ?? []).map { item in
                        let article = BBCNewsArticle(
                            title: item.title!,
                            link: item.link!,
                            description: item.description!,
                            pubDate: item.pubDate!,
                            mediaThumbnail: item.media?.mediaThumbnails?.first?.attributes?.url
                        )
                        
//                        print(article.mediaThumbnail)
//                        print(article.highResThumbnail)
                        return article
                    }
                    continuation.resume(returning: articles)
                    
                case .failure(let error):
                    continuation.resume(throwing: error)
                }
            }
        }
    }
}
