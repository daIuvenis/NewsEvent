//
//  SavedView.swift
//  NewsEvent
//
//  Created by User on 27/08/2025.
//

import SwiftUI

@available(iOS 17.0, *)
struct SavedView: View {
    @StateObject private var viewModel = SavedViewModel()
    
    var body: some View {
        VStack {
            Text("Saved")
                .font(.custom("Poppins-Medium", size: 16))
                .foregroundStyle(.white)
            
            Divider()
                .frame(height: 1)
                .background(Color.gray)
            
            if viewModel.savedArticles.isEmpty {
                ContentUnavailableView("No saved articles", systemImage: "bookmark")
                    .font(.custom("Poppins-Medium", size: 25))
                    .foregroundStyle(.white)
                    .padding()
            } else {
                ScrollView {
                    LazyVStack(spacing: 0) {
                        ForEach(viewModel.savedArticles) { article in
                            NavigationLink(value: article) {
                                NewsRowView(
                                    article: article,
                                    isSaved: true,
                                    onToggleSave: {
                                        viewModel.removeArticle(article)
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
                    await viewModel.loadSavedArticles()
                }
            }
        }
        .task {
            await viewModel.loadSavedArticles()
        }
        .background(Color(UIColor(red: 56/255, green: 56/255, blue: 56/255, alpha: 1.0)))
        .alert("Error", isPresented: $viewModel.showError) {
            Button("OK", role: .cancel) { }
        } message: {
            Text(viewModel.errorMessage ?? "Unknown error occurred")
        }
    }
}

#Preview {
    if #available(iOS 17.0, *) {
        SavedView()
    } else {
        EmptyView()
    }
}
