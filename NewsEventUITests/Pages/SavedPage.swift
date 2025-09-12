//
//  SavedPage.swift
//  NewsEvent
//
//  Created by Anna Baidakova on 10/09/2025.
//

import XCTest

class SavedPage {
    private let app: XCUIApplication
    
    func newsTitle(at index: Int) -> XCUIElement { app.staticTexts["\(NewsListViewAccessibilityIDs.newsTitle)\(index)"] }
    
    init(app: XCUIApplication) {
        self.app = app
    }
    
    func openSavedNews(at index: Int) -> NewsDetailPage {
        newsTitle(at: index).tap()
        
        return NewsDetailPage(app: app)
    }
}
