//
//  NewsListPage.swift
//  NewsEvent
//
//  Created by Anna Baidakova on 10/09/2025.
//

import XCTest

class NewsListPage {
    private let app: XCUIApplication
    
    init(app: XCUIApplication) {
        self.app = app
    }
    
    func newsTitle(at index: Int) -> XCUIElement { app.staticTexts["\(NewsListViewAccessibilityIDs.newsTitle)\(index)"] }
    
    func saveButton(at index: Int) -> XCUIElement {
        app.buttons["\(NewsListViewAccessibilityIDs.saveNewsButton)\(index)"]
    }
    
    @discardableResult
    func tapNews(at index: Int) -> NewsDetailPage {
        let row = newsTitle(at: index)
        XCTAssertTrue(row.waitForExistence(timeout: 5), "News row \(index) should exist")
        row.tap()
        
        return NewsDetailPage(app: app)
    }
    
    func tapSaveButton(at index: Int) {
        let saveButton = self.saveButton(at: index)
        
        XCTAssertTrue(saveButton.waitForExistence(timeout: 5), "Save button \(index) should exist")
        saveButton.tap()
    }
    
    func getNewsTitle(at index: Int) -> String {
        let title = newsTitle(at: index)
        XCTAssertTrue(title.waitForExistence(timeout: 5), "News title \(index) should exist")
        
        return title.label
    }
    
}
