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
    
    var body: some View {
        NavigationStack {
            TabView(selection: $selectedTab) {
                NewsListView()
                    .tag(TabBarView.Tab.home)
                SearchView()
                    .tag(TabBarView.Tab.search)
                NotificationView()
                    .tag(TabBarView.Tab.notification)
                SavedView()
                    .tag(TabBarView.Tab.saved)
            }
            .safeAreaInset(edge: .bottom) {
                TabBarView(selectedTab: $selectedTab)
            }
            
            .navigationDestination(for: BBCNewsArticle.self) { article in
                NewsDetailView(article: article, onToggleSave: { viewModel.toggleSave(for: article) }, isSaved: viewModel.isSaved(article))
            }
        }
    }
}

#Preview {
    if #available(iOS 17.0, *) {
        ContentView()
    }
}
