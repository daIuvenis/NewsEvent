//
//  NewsRowView.swift
//  NewsEvent
//
//  Created by User on 20/08/2025.
//

import SwiftUI

@available(iOS 17.0, *)
struct NewsRowView: View {
    
    let article: NewsArticle
    let isSaved: Bool
    let onToggleSave: () -> Void
    
    var urlImage: String? {
        article.highResThumbnail ?? article.mediaThumbnail
    }
    var id: Int = 0
    
    var body: some View {
        VStack(alignment: .center, spacing: 0) {
            Header(
                provider: article.provider,
                date: article.publishedRelative,
                isSaved: isSaved,
                onToggleSave: onToggleSave,
                index: id
            )
            titleSection
            descriptionSection
            if let url = URL(string: urlImage ?? "") {
                NewsImage(url: url)
            }
        }
        .contentShape(Rectangle())
    }
    
    @ViewBuilder
    private var titleSection: some View {
        Text(article.title)
            .font(.custom("Poppins-SemiBold", size: 24))
            .padding(.bottom, 8)
            .padding(.horizontal)
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity, alignment: .leading)
            .accessibilityIdentifier("newsTitle-\(id)")
    }
    
    @ViewBuilder
    private var descriptionSection: some View {
        if let description = article.description {
            let cleanedText = description.trimmingCharacters(in: .whitespacesAndNewlines)
            Text(cleanedText)
                .font(.custom("Poppins-Medium", size: 16))
                .foregroundStyle(.white)
                .padding(.horizontal)
                .padding(.bottom, 8)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}

//TODO: private struct
private struct Header: View {
    let provider: String
    let date: String
    let isSaved: Bool
    let onToggleSave: () -> Void
    var index: Int = 0
    
    var body: some View {
        ZStack {
            HStack {
                Text("\(provider) · \(date)")
                    .font(.custom("Poppins-Regular", size: 12))
                    .foregroundStyle(Color.gray)
                Spacer()
                
                Button(action: onToggleSave) {
                    Image(systemName: "bookmark")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 28, height: 28)
                        .foregroundStyle(isSaved ? .red : .gray)
                }
                .buttonStyle(.plain)
                .contentShape(Circle())
                .zIndex(1)
                .accessibilityIdentifier("\(NewsListViewAccessibilityIDs.saveNewsButton)\(index)")
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 16)
        }
    }
}

private struct NewsImage: View {
    let url: URL
    
    var body: some View {
        AsyncImage(url: url) { phase in
            switch phase {
            case .empty:
                ProgressView().frame(width: 60, height: 60)
            case .success(let image):
                image.resizable().scaledToFit()
            case .failure(_):
                Image(systemName: "camera.metering.unknown")
                
            @unknown default:
                EmptyView()
            }
        }
        .scaledToFill()
        .frame(maxWidth: .infinity, minHeight: 200, maxHeight: 200)
        .clipped()
        .transaction { $0.animation = nil }
    }
}

#Preview {
    if #available(iOS 17.0, *) {
        
        let mock = NewsArticle(
            guid: "Asdsadsadas",
            provider: "BVC",
            title: "Sample Title",
            link: "https://www.bbc.com/sport/football/videos/ckgj0n5gp41o?at_medium=RSS&at_campaign=rss",
            description: "asdsadsad sa dsa ds ad sa d",
            detailsDescription: "s",
            pubDate: Date().addingTimeInterval(-3600),
            mediaThumbnail: "https://ichef.bbci.co.uk/ace/standard/740/cpsprodpb/7592/live/80b0af40-7e7d-11f0-83cc-c5da98c419b8.jpg"
        )
        NewsRowView(article: mock, isSaved: false, onToggleSave: {})
    }
}
