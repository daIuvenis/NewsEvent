//
//  ContentView.swift
//  NewsEvent
//
//  Created by User on 18/08/2025.
//

import SwiftUI

@available(iOS 17.0, *)
struct ContentView: View {
    @State private var selectedTab: TabBarView.Tab = .home
    @StateObject private var viewModel = NewsViewModel()
    @ObservedObject private var network = NetworkMonitor.shared
    
    var body: some View {
        ZStack(alignment: .bottom) {
            NavigationStack {
                VStack {
                    switch selectedTab {
                    case .home:
                        NewsListView()
                    case .search:
                        SearchView()
                    case .notification:
                        NotificationView()
                    case .saved:
                        SavedView()
                    }
                }
                .navigationDestination(for: NewsArticle.self) { article in
                    NewsDetailView(
                        article: article,
                        onToggleSave: { viewModel.toggleSave(for: article) },
                        isSaved: viewModel.isSaved(article)
                    )
                }
            }
            
            TabBarView(selectedTab: $selectedTab)
        }
        .ignoresSafeArea(.keyboard, edges: .bottom)
    }
}

#Preview {
    if #available(iOS 17.0, *) {
        ContentView()
    }
}
