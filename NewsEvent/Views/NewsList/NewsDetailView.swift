//
//  NewsDetailView.swift
//  NewsEvent
//
//  Created by User on 20/08/2025.
//

import SwiftUI

struct NewsDetailView: View {
    let article: BBCNewsArticle
    let onToggleSave: () -> Void
    let isSaved: Bool
    
    var urlImage: String? { article.highResThumbnail ?? article.mediaThumbnail }
    @Environment(\.dismiss) private var dismiss
    
    @StateObject private var viewModel = DescriptionViewModel()

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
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

                Rectangle().fill(.white.opacity(0.15)).frame(height: 1)

                Text("\(article.provider) · \(article.publishedRelative)")
                    .font(.custom("Poppins-Regular", size: 12))
                    .foregroundStyle(.gray)
                    .padding(.horizontal, 12)
                    .padding(.top, 8)

                Text(article.title)
                    .font(.custom("Poppins-SemiBold", size: 20))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 16)

                if let linkURL = URL(string: article.link) {
                    Link("read in source", destination: linkURL)
                        .font(.custom("Poppins-Medium", size: 16))
                        .foregroundStyle(.red)
                        .underline()
                        .padding(.horizontal, 16)
                }

                if let urlStr = urlImage, let url = URL(string: urlStr) {
                    AsyncImage(url: url) { phase in
                        switch phase {
                        case .empty:
                            ProgressView().frame(height: 200)
                        case .success(let image):
                            image.resizable().scaledToFill()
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

                descriptionSection
            }
            .padding(.top, 8)
        }
        .background(Color(UIColor(red: 56/255, green: 56/255, blue: 56/255, alpha: 1.0)))
        .navigationBarBackButtonHidden(true)
        .navigationBarTitleDisplayMode(.inline)
        .task {
            await viewModel.loadDescription(for: article)
        }
    }
    
    private var descriptionSection: some View {
        VStack(alignment: .leading, spacing: 8) {
//            if let desc = article.description {
//                let cleanedText = desc.trimmingCharacters(in: .whitespacesAndNewlines)
//                Text(cleanedText)
//                    .font(.custom("Poppins-Medium", size: 14))
//                    .foregroundStyle(.white)
//            }
            
            if let loadedDescription = viewModel.feedDescription {
                Text(loadedDescription)
                    .font(.custom("Poppins-Medium", size: 14))
                    .foregroundStyle(.white)
                    .padding(.top, 8)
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
    let mock = BBCNewsArticle(
        guid: nil,
        provider: "BBC",
        title: "Sample title",
        link: "https://example.com",
        description: "Short abstract…Short abstract…Short abstract…",
        detailsDescription: "a",
        pubDate: Date(),
        mediaThumbnail: nil
    )
    NewsDetailView(article: mock, onToggleSave: {}, isSaved: false)
}
