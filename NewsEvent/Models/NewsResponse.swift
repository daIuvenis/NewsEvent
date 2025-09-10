//
//  BBCNewsResponse.swift
//  NewsEvent
//
//  Created by User on 21/08/2025.
//

import Foundation

struct NewsArticle: Identifiable, Hashable, Codable {
    var id: String { guid ?? link }
    let guid: String?
    let provider: String!
    let title: String
    let link: String
    let description: String?
    var detailsDescription: String?
    let pubDate: Date
    let mediaThumbnail: String!
    
    var publishedRelative: String {
        let date = pubDate
        let fmt = RelativeDateTimeFormatter()
        fmt.unitsStyle = .short
        return fmt.localizedString(for: date, relativeTo: Date())
    }
    
    var highResThumbnail: String? {
        guard let thumb = mediaThumbnail else { return nil }
        return BBCImageURLProcessor.highResImageURL(from: thumb, targetWidth: 720)
    }
}
