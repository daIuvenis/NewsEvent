//
//  NewsListView.swift
//  NewsEvent
//
//  Created by User on 19/08/2025.
//

import SwiftUI

@available(iOS 17.0, *)
struct NewsListView: View {
    @ObservedObject private var network = NetworkMonitor.shared
    @StateObject private var viewModel = NewsViewModel()
    
    @State private var wasOffline = false
    @State private var showBanner = false
    
    var body: some View {
        VStack {
            Header()
            Group {
                if viewModel.isLoading {
                    ProgressView("Loading...")
                } else if let error = viewModel.errorMessage {
                    ErrorViewSection(
                        viewModel: viewModel,
                        error: error
                    )
                } else if viewModel.articles.isEmpty {
                    EmptyStateView(
                        title: network.isConnected ? "No available news" : "No internet connection",
                        subtitle: network.isConnected
                        ? "Try again later."
                        : "Check your internet connection and try again.",
                        showRefresh: network.isConnected,
                        onRefresh: { Task { await viewModel.loadNews() } }
                    )
                }
                else {
                    NewsScrollView(
                        viewModel: viewModel
                    )
                }
            }
            .task { await viewModel.loadNews() }
        }
        .background(Color(UIColor(red: 56/255, green: 56/255, blue: 56/255, alpha: 1.0)))
    }
}

//TODO: private struct

private struct Header: View {
    var body: some View {
        Text("Timeline")
            .font(.custom("Poppins-Medium", size: 16))
            .foregroundStyle(.white)
        
        Divider()
            .frame(height: 1)
            .background(Color.gray)
    }
}

private struct EmptyStateView: View {
    let title: String
    let subtitle: String
    let showRefresh: Bool
    let onRefresh: () -> Void
    
    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: "icloud.slash")
                .font(.system(size: 48))
                .foregroundStyle(.white)
            
            Text(title)
                .font(.headline)
                .foregroundStyle(.white)
            
            Text(subtitle)
                .font(.subheadline)
                .foregroundColor(.white)
            
            if showRefresh {
                Button(action: onRefresh) {
                    Text("Refresh")
                        .padding(.horizontal, 16)
                        .padding(.vertical, 8)
                        .background(Color.white.opacity(0.2))
                        .foregroundColor(.white)
                        .cornerRadius(8)
                }
                .transition(.opacity)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

@available(iOS 17.0, *)
private struct ErrorViewSection: View {
    @ObservedObject var viewModel: NewsViewModel
    let error: String
    
    var body: some View {
        VStack {
            Text(error).foregroundColor(.red)
            Button("Try again") { Task { await viewModel.loadNews() } }
        }
    }
}

@available(iOS 17.0, *)
private struct NewsScrollView: View {
    @ObservedObject var viewModel: NewsViewModel
    
    var body: some View {
        ScrollView {
            LazyVStack(spacing: 0) {
                ForEach(Array(viewModel.visibleArticles.enumerated()), id: \.element.id) { index, article in
                    NavigationLink(value: article) {
                        NewsRowView(
                            article: article,
                            isSaved: viewModel.isSaved(article),
                            onToggleSave: { viewModel.toggleSave(for: article) },
                            id: index
                        )
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .contentShape(Rectangle())
                        .padding(.vertical, 10)
                        .padding(.horizontal, 0)
                    }
                    .buttonStyle(.plain)
                    .onAppear { viewModel.loadMoreIfNeeded(current: article) }
                    
                    if (index + 1).isMultiple(of: 10) {
                        AdRow()
                    }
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

#Preview {
    if #available(iOS 17.0, *) {
        NewsListView()
    }
}
