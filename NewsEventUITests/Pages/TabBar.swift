//
//  TabBar.swift
//  NewsEvent
//
//  Created by Anna Baidakova on 10/09/2025.
//

import XCTest

class TabBar {
    private let app: XCUIApplication
    
    init(app: XCUIApplication) {
        self.app = app
    }
    
    private var homeTab: XCUIElement { app.buttons[TabBarAccessibilityIDs.newsTab] }
    private var savedTab: XCUIElement { app.buttons[TabBarAccessibilityIDs.savedNewsTab] }
    
    @discardableResult
    func openHomeTab() -> NewsListPage {
        homeTab.tap()
         
        return NewsListPage(app: app)
    }
    
    @discardableResult
    func openSavedTab() -> SavedPage {
        savedTab.tap()
        
        return SavedPage(app: app)
    }
}
