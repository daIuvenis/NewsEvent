//
//  NewsEventUITests.swift
//  NewsEventUITests
//
//  Created by Anna Baidakova on 10/09/2025.
//

import XCTest

final class NewsEventUITests: XCTestCase {
    private var app: XCUIApplication!
    private var newsListPage: NewsListPage!
    private var tabBar: TabBar!
    
    override func setUpWithError() throws {
        app = XCUIApplication()
        app.launch()
        continueAfterFailure = false
        
        newsListPage = NewsListPage(app: app)
        tabBar = TabBar(app: app)
        
    }
    
    override func tearDownWithError() throws {
        app = nil
        newsListPage = nil
        tabBar = nil
    }
    
    @MainActor
    func testTitleOfOpenedNews() throws {
        let newsTitle = newsListPage.getNewsTitle(at: 0)
        
        let detailsPage = newsListPage.tapNews(at: 0)
        
        detailsPage.verifyTitleIs(newsTitle)
        detailsPage.verifyDescriptionIsNotEmpty()
        
    }
    
    @MainActor
    func testDetailsPageIsPresented() throws {
        let newsTitle = newsListPage.getNewsTitle(at: 0)
        let detailsPage = newsListPage.tapNews(at: 0)
        
        detailsPage.verifyTitleIs(newsTitle)
        detailsPage.verifyReadInSourceButtonIsHitable()
        detailsPage.verifyDescriptionIsNotEmpty()
        
    }
    
    @MainActor
    func testReadInSourceButton() throws {
        let detailsPage = newsListPage.tapNews(at: 0)
        
        detailsPage.verifyReadInSourceButtonIsHitable()
        
        detailsPage.openInSource()
        
        XCTAssertTrue(app.waitForExistence(timeout: 2))
    }
    
    @MainActor
    func testOpenSavedNews() throws {
        let newsTitle = newsListPage.getNewsTitle(at: 0)
        
        newsListPage.tapSaveButton(at: 0)
        
        let savedPage = tabBar.openSavedTab()
        
        let detailsPage = savedPage.openSavedNews(at: 0)
        
        detailsPage.verifyTitleIs(newsTitle)
    }
    
}
