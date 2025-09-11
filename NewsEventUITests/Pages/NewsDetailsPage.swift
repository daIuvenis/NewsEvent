//
//  NewsDetailsPage.swift
//  NewsEvent
//
//  Created by Anna Baidakova on 10/09/2025.
//

import XCTest

class NewsDetailPage {
    private let app: XCUIApplication
    
    init(app: XCUIApplication) {
        self.app = app
    }
    
    var newsTitle: XCUIElement { app.staticTexts[NewsDetailViewAccessibilityIDs.newsTitle] }
    var newsDescription: XCUIElement { app.staticTexts[NewsDetailViewAccessibilityIDs.description] }
    var readInSourceButton: XCUIElement { app.buttons[NewsDetailViewAccessibilityIDs.readInSourceButton] }
    var backButton: XCUIElement { app.navigationBars.buttons.firstMatch }
    
    @discardableResult
    func goBack() -> NewsListPage {
        backButton.tap()
        
        return NewsListPage(app: app)
    }
    
    @discardableResult
    func openInSource() -> Self {
        readInSourceButton.tap()
        
        return self
    }
    
    @discardableResult
    func verifyReadInSourceButtonIsHitable() -> Self {
        XCTAssertTrue(
            readInSourceButton.exists,
            "Read in source button should exist"
        )
        XCTAssertTrue(
            readInSourceButton.isEnabled,
            "Read in source button should be enabled"
        )
        
        return self
    }
    
    @discardableResult
    func verifyTitleIs(_ expectedTitle: String) -> Self {
        XCTAssertTrue(
            newsTitle.waitForExistence(timeout: 5),
            "News title should exist"
        )
        XCTAssertEqual(
            newsTitle.label,
            expectedTitle,
            "News title should match"
        )
        
        return self
    }
    
    @discardableResult
    func verifyDescriptionIsNotEmpty() -> Self {
        XCTAssertTrue(
            newsDescription.waitForExistence(timeout: 5),
            "News description should exist"
        )
        XCTAssertFalse(
            newsDescription.label.isEmpty,
            "News description should not be empty"
        )
        
        return self
    }
}
