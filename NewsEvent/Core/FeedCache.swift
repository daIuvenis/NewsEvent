import Foundation

protocol FeedCaching {
    func load(for key: String, maxAge: TimeInterval) throws -> [NewsArticle]
    func save(_ articles: [NewsArticle], for key: String) throws
    func eTag(for key: String) -> String?
    func setETag(_ etag: String?, for key: String)
    func lastModified(for key: String) -> String?
    func setLastModified(_ lastModified: String?, for key: String)
    
    func loadSaved() throws -> [NewsArticle]
    func saveSavedNews(_ articles: [NewsArticle]) throws
    func deleteSaved(id: String) throws
    func updateArticleWithDescription(article: NewsArticle, description: String) throws
}

final class FeedCache: FeedCaching {
    static let shared = FeedCache()
    
    private let fileManager: FileManager
    private let userDefaults: UserDefaults
    private let decoder: JSONDecoder
    private let encoder: JSONEncoder
    
    init(
        fileManager: FileManager = .default,
        userDefaults: UserDefaults = .standard,
        decoder: JSONDecoder = JSONDecoder(),
        encoder: JSONEncoder = JSONEncoder()
    ) {
        self.fileManager = fileManager
        self.userDefaults = userDefaults
        self.decoder = decoder
        self.encoder = encoder
    }
    
    // MARK: - Cache Keys
    
    private enum UDKey {
        static func etag(_ k: String) -> String { "etag-\(k)" }
        static func lastModified(_ k: String) -> String { "lm-\(k)" }
    }
    
    private func cacheURL(for key: String) -> URL {
        let directory = fileManager.urls(for: .cachesDirectory, in: .userDomainMask)[0]
        return directory.appendingPathComponent("feed-\(key).json")
    }
    
    // MARK: - Feed Caching
    
    func load(for key: String, maxAge: TimeInterval) throws -> [NewsArticle] {
        let url = cacheURL(for: key)
        
        guard fileManager.fileExists(atPath: url.path) else {
            throw CacheError.fileNotFound
        }
        
        let data = try Data(contentsOf: url)
        let cached = try decoder.decode(CachedFeed.self, from: data)
        
        guard Date().timeIntervalSince(cached.fetchedAt) <= maxAge else {
            throw CacheError.cacheExpired
        }
        
        return cached.articles
    }
    
    func save(_ articles: [NewsArticle], for key: String) throws {
        let payload = CachedFeed(fetchedAt: Date(), articles: articles)
        let data = try encoder.encode(payload)
        let url = cacheURL(for: key)
        
        // Create directory if needed
        let directory = url.deletingLastPathComponent()
        if !fileManager.fileExists(atPath: directory.path) {
            try fileManager.createDirectory(at: directory, withIntermediateDirectories: true)
        }
        
        try data.write(to: url, options: .atomic)
    }
    
    func eTag(for key: String) -> String? {
        userDefaults.string(forKey: UDKey.etag(key))
    }
    
    func setETag(_ value: String?, for key: String) {
        let key = UDKey.etag(key)
        if let value = value {
            userDefaults.set(value, forKey: key)
        } else {
            userDefaults.removeObject(forKey: key)
        }
    }
    
    func lastModified(for key: String) -> String? {
        userDefaults.string(forKey: UDKey.lastModified(key))
    }
    
    func setLastModified(_ value: String?, for key: String) {
        let key = UDKey.lastModified(key)
        if let value = value {
            userDefaults.set(value, forKey: key)
        } else {
            userDefaults.removeObject(forKey: key)
        }
    }
    
    // MARK: - Saved Articles
    
    private var savedKey: String { "savedArticles" }
    
    func loadSaved() throws -> [NewsArticle] {
        let url = cacheURL(for: savedKey)
        
        guard fileManager.fileExists(atPath: url.path) else {
            return []
        }
        
        let data = try Data(contentsOf: url)
        let saved = try decoder.decode(SavedArticles.self, from: data)
        return saved.articles
    }
    
    func saveSavedNews(_ articles: [NewsArticle]) throws {
        let payload = SavedArticles(savedAt: Date(), articles: articles)
        let data = try encoder.encode(payload)
        let url = cacheURL(for: savedKey)
        
        try data.write(to: url, options: .atomic)
    }
    
    func deleteSaved(id: String) throws {
        var savedArticles = try loadSaved()
        savedArticles.removeAll { $0.id == id }
        try saveSavedNews(savedArticles)
    }
    
    func updateArticleWithDescription(article: NewsArticle, description: String) throws {
        var savedArticles = try loadSaved()
        
        if let index = savedArticles.firstIndex(where: { $0.id == article.id }) {
            var updatedArticle = savedArticles[index]
            updatedArticle.detailsDescription = description
            savedArticles[index] = updatedArticle
        } else {
            let minimalArticle = NewsArticle(
                guid: article.guid,
                provider: article.provider,
                title: article.title,
                link: article.link,
                description: article.description,
                detailsDescription: description,
                pubDate: article.pubDate,
                mediaThumbnail: article.mediaThumbnail
            )
            savedArticles.append(minimalArticle)
        }
        
        try saveSavedNews(savedArticles)
    }
}

// MARK: - Supporting Types

private struct CachedFeed: Codable {
    let fetchedAt: Date
    let articles: [NewsArticle]
}

private struct SavedArticles: Codable {
    let savedAt: Date
    let articles: [NewsArticle]
}

enum CacheError: Error, LocalizedError {
    case fileNotFound
    case cacheExpired
    case encodingFailed
    case decodingFailed
    case fileWriteFailed
    
    var errorDescription: String? {
        switch self {
        case .fileNotFound: return "Cache file not found"
        case .cacheExpired: return "Cache has expired"
        case .encodingFailed: return "Failed to encode data"
        case .decodingFailed: return "Failed to decode data"
        case .fileWriteFailed: return "Failed to write to file"
        }
    }
}
