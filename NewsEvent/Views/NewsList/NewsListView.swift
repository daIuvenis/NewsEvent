//
//  NewsListView.swift
//  NewsEvent
//
//  Created by User on 19/08/2025.
//

import SwiftUI

@available(iOS 17.0, *)
struct NewsListView: View {
    @StateObject private var viewModel = NewsViewModel()
    
    var body: some View {
        VStack {
            Text("Timeline")
                .font(.custom("Poppins-Medium", size: 16))
                .foregroundStyle(.white)
            
            Divider()
                .frame(height: 1)
                .background(Color.gray)
            
            Group {
                if viewModel.isLoading {
                    ProgressView("Loading...")
                } else if let error = viewModel.errorMessage {
                    VStack {
                        Text(error).foregroundColor(.red)
                        Button("Try again") { Task { await viewModel.loadNews() } }
                    }
                } else {
                    ScrollView {
                        LazyVStack(spacing: 0) {
                            ForEach(viewModel.visibleArticles) { article in
                                NavigationLink(value: article) {
                                    NewsRowView(
                                        article: article,
                                        isSaved: viewModel.isSaved(article),
                                        onToggleSave: { viewModel.toggleSave(for: article) }
                                    )
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .contentShape(Rectangle())
                                    .padding(.vertical, 10)
                                    .padding(.horizontal, 0)
                                }
                                .buttonStyle(.plain)
                                .onAppear { viewModel.loadMoreIfNeeded(current: article) }
                            }
                            
                            if viewModel.isLoadingMore {
                                ProgressView().padding(.vertical, 16)
                                    .backgroundStyle(.white)
                            }
                        }
                        .background(Color.clear)
                        .contentMargins(.horizontal, 0)
                    }
                    .background(Color.clear)
                    .refreshable { await viewModel.loadNews() }
                }
            }
            .task { await viewModel.loadNews() }
        }
        .background(Color(UIColor(red: 56/255, green: 56/255, blue: 56/255, alpha: 1.0)))
    }
}

#Preview {
    if #available(iOS 17.0, *) {
        NewsListView()
    }
}
