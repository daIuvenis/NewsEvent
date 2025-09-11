//
//  NewsDetailView.swift
//  NewsEvent
//
//  Created by User on 20/08/2025.
//

import SwiftUI

struct NewsDetailView: View {
    let article: NewsArticle
    let onToggleSave: () -> Void
    let isSaved: Bool
    
    var urlImage: String? { article.highResThumbnail ?? article.mediaThumbnail }
    
    @State private var didRegisterOpen = false
    @State private var sessionID = UUID()
    @StateObject private var viewModel = DescriptionViewModel()
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Header(
                    onToggleSave: onToggleSave,
                    isSaved: isSaved
                )
                divider
                providerAndDate
                titleSection
                if let link = URL(string: article.link) { SourceLink(url: link) }
                if let urlStr = urlImage, let url = URL(string: urlStr) { NewsImage(url: url) }
                NewsDescription(viewModel: viewModel)
            }
            .padding(.top, 8)
        }
        .background(Color(UIColor(red: 56/255, green: 56/255, blue: 56/255, alpha: 1.0)))
        .navigationBarBackButtonHidden(true)
        .navigationBarTitleDisplayMode(.inline)
        .task {
            await viewModel.loadDescription(for: article)
            guard !didRegisterOpen else { return }
            didRegisterOpen = true
            InterstitialManager.shared.handleAdDisplay(for: sessionID)
        }
    }
    
    @ViewBuilder
    private var divider: some View {
        Rectangle()
            .fill(.white.opacity(0.15))
            .frame(height: 1)
    }
    
    @ViewBuilder
    private var providerAndDate: some View {
        Text("\(article.provider) · \(article.publishedRelative)")
            .font(.custom("Poppins-Regular", size: 12))
            .foregroundStyle(.gray)
            .padding(.horizontal, 12)
            .padding(.top, 8)
    }
    
    @ViewBuilder
    private var titleSection: some View {
        Text(article.title)
            .font(.custom("Poppins-SemiBold", size: 20))
            .foregroundStyle(.white)
            .padding(.horizontal, 16)
            .accessibilityIdentifier(NewsDetailViewAccessibilityIDs.newsTitle)
    }
}

private struct SourceLink: View {
    let url: URL
    
    var body: some View {
        Link("read in source", destination: url)
            .font(.custom("Poppins-Medium", size: 16))
            .foregroundStyle(.red)
            .underline()
            .padding(.horizontal, 16)
            .accessibilityIdentifier(NewsDetailViewAccessibilityIDs.readInSourceButton)
    }
}

private struct Header: View {
    let onToggleSave: () -> Void
    let isSaved: Bool
    
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        HStack {
            Button { dismiss() } label: {
                Image(systemName: "chevron.left")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 20, height: 20)
                    .foregroundStyle(.white)
                    .padding(8)
            }
            .buttonStyle(.plain)
            
            Spacer()
            
            Button(action: onToggleSave) {
                Image(systemName: isSaved ? "bookmark.fill" : "bookmark")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 20, height: 20)
                    .foregroundStyle(isSaved ? .red : .gray)
                    .padding(8)
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 12)
    }
}

private struct NewsImage: View {
    let url: URL
    
    var body: some View {
        AsyncImage(url: url) { phase in
            switch phase {
            case .empty:
                ProgressView().frame(height: 200)
            case .success(let image):
                image
                    .resizable()
                    .scaledToFill()
            case .failure:
                Image(systemName: "photo")
                    .resizable().scaledToFit().opacity(0.4)
            @unknown default:
                EmptyView()
            }
        }
        .frame(maxWidth: .infinity, minHeight: 200, maxHeight: 220)
        .clipped()
        .transaction { $0.animation = nil }
    }
}

private struct NewsDescription: View {
    @ObservedObject var viewModel: DescriptionViewModel
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            
            if let loadedDescription = viewModel.feedDescription {
                Text(loadedDescription)
                    .font(.custom("Poppins-Medium", size: 14))
                    .foregroundStyle(.white)
                    .padding(.top, 8)
                    .accessibilityIdentifier(NewsDetailViewAccessibilityIDs.description)
            }
            
            if viewModel.isLoading {
                ProgressView()
                    .progressViewStyle(CircularProgressViewStyle(tint: .white))
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding()
            }
            
            if let error = viewModel.error {
                Text("Unable to load description: \(error.localizedDescription)")
                    .font(.custom("Poppins-Regular", size: 12))
                    .foregroundStyle(.red)
                    .padding(.top, 8)
            }
        }
        .padding(.horizontal, 16)
    }
}

#Preview {
    let mock = NewsArticle(
        guid: nil,
        provider: "BBC",
        title: "Sample title",
        link: "https://example.com",
        description: "Short abstract…Short abstract…Short abstract…",
        detailsDescription: "a",
        pubDate: Date(),
        mediaThumbnail: "https://images.pexels.com/photos/33724872/pexels-photo-33724872.jpeg?cs=srgb&dl=pexels-loutphy-33724872.jpg&fm=jpg"
    )
    NewsDetailView(article: mock, onToggleSave: {}, isSaved: false)
}
