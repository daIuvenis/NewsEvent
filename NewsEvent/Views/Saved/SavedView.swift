//
//  SavedView.swift
//  NewsEvent
//
//  Created by User on 27/08/2025.
//

import SwiftUI

@available(iOS 17.0, *)
struct SavedView: View {
    @State private var saved: [BBCNewsArticle] = FeedCache.shared.loadSaved()
    
    var body: some View {
        VStack {
            Text("Saved")
                .font(.custom("Poppins-Medium", size: 16))
                .foregroundStyle(.white)
            
            Divider()
                .frame(height: 1)
                .background(Color.gray)
            
            if saved.isEmpty {
                ContentUnavailableView("No saved articles", systemImage: "bookmark")
                    .font(.custom("Poppins-Medium", size: 25))
                    .foregroundStyle(.white)
                    .padding()
            } else {
                ScrollView {
                    LazyVStack(spacing: 0) {
                        ForEach(saved) { article in
                            NavigationLink(value: article) {
                                NewsRowView(
                                    article: article,
                                    isSaved: true,
                                    onToggleSave: {
                                        var current = FeedCache.shared.loadSaved()
                                        current.removeAll { $0.id == article.id }
                                        FeedCache.shared.saveSaved(current)
                                        saved = FeedCache.shared.loadSaved()
                                    }
                                )
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .contentShape(Rectangle())
                                .padding(.vertical, 10)
                            }
                            .buttonStyle(.plain)
                            
                            Rectangle().fill(.white.opacity(0.08)).frame(height: 1)
                        }
                    }
                    .contentMargins(.horizontal, 0)
                }
                .refreshable {
                    saved = FeedCache.shared.loadSaved()
                }
            }
        }
        .task { saved = FeedCache.shared.loadSaved() }
        .background(Color(UIColor(red: 56/255, green: 56/255, blue: 56/255, alpha: 1.0)))
    }
}

#Preview {
    if #available(iOS 17.0, *) {
        SavedView()
    } else {
        // Fallback on earlier versions
    }
}
