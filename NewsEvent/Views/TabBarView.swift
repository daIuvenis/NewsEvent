//
//  TabBarView.swift
//  NewsEvent
//
//  Created by User on 27/08/2025.
//

import SwiftUI

@available(iOS 17.0, *)
struct TabBarView: View {
    @Binding var selectedTab: Tab
    
    enum Tab: String, CaseIterable, Hashable {
        case home = "house"
        case search = "magnifyingglass"
        case notification = "bell"
        case saved = "bookmark"
    }
    
    var body: some View {
        VStack {
            Divider()
                .frame(height: 1)
                .background(Color.gray)
                .frame(maxWidth: .infinity)
            
            HStack {
                ForEach(Tab.allCases, id: \.self) { tab in
                    Button {
                        selectedTab = tab
                        UIImpactFeedbackGenerator(style: .light).impactOccurred()
                    } label: {
                        Image(systemName: tab.rawValue)
                            .resizable()
                            .scaledToFit()
                            .frame(width: 28, height: 28)
                            .foregroundStyle(selectedTab == tab ? .red : .white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 0)
                    }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier("\(tab.rawValue)Tab")
                }
            }
            .padding(.horizontal)
        }
        .background(Color(UIColor(red: 56/255, green: 56/255, blue: 56/255, alpha: 1.0)))
    }
}
