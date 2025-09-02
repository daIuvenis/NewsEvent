import Foundation

struct CachedFeed: Codable {
    let fetchedAt: Date
    let articles: [BBCNewsArticle]
}

struct SavedArticles: Codable {
    let savedAt: Date
    let articles: [BBCNewsArticle]
}

final class FeedCache {
    static let shared = FeedCache()
    private let fm = FileManager.default

    private func cacheURL(for key: String) -> URL {
        let dir = fm.urls(for: .cachesDirectory, in: .userDomainMask)[0]
        return dir.appendingPathComponent("feed-\(key).json")
    }

    func load(for key: String, maxAge: TimeInterval) -> [BBCNewsArticle]? {
        let url = cacheURL(for: key)
        guard let data = try? Data(contentsOf: url),
              let cached = try? JSONDecoder().decode(CachedFeed.self, from: data) else { return nil }
        print("Loaded cached feed for \(key)")
        print(cached)
        if Date().timeIntervalSince(cached.fetchedAt) <= maxAge {
            return cached.articles
        }
        return nil
    }

    func save(_ articles: [BBCNewsArticle], for key: String) {
        let payload = CachedFeed(fetchedAt: Date(), articles: articles)
        if let data = try? JSONEncoder().encode(payload) {
            try? data.write(to: cacheURL(for: key), options: .atomic)
        }
    }

    func etag(for key: String) -> String? {
        UserDefaults.standard.string(forKey: "etag-\(key)")
    }
    func setETag(_ v: String?, for key: String) {
        UserDefaults.standard.setValue(v, forKey: "etag-\(key)")
    }

    func lastModified(for key: String) -> String? {
        UserDefaults.standard.string(forKey: "lm-\(key)")
    }
    func setLastModified(_ v: String?, for key: String) {
        UserDefaults.standard.setValue(v, forKey: "lm-\(key)")
    }
}

extension FeedCache {
    private var savedKey: String { "savedArticles" }
    func loadSaved() -> [BBCNewsArticle] {
        let url = cacheURL(for: savedKey)
        guard let data = try? Data(contentsOf: url),
              let cached = try? JSONDecoder().decode(SavedArticles.self, from: data)
        else { return [] }
        return cached.articles
    }
    
    func saveSaved(_ articles: [BBCNewsArticle]) {
        let payload = SavedArticles(savedAt: Date(), articles: articles)
        if let data = try? JSONEncoder().encode(payload) {
            try? data.write(to: cacheURL(for: savedKey), options: .atomic)
        }
    }
    
    func deleteSaved(id: String) {
        var saved = loadSaved()
        saved.removeAll { $0.id == id }
        saveSaved(saved)
    }
    
    func updateArticleWithDescription(article: BBCNewsArticle, description: String) {
        var savedArticles = loadSaved()
        
        if let index = savedArticles.firstIndex(where: { $0.id == article.id }) {
            let oldArticle = savedArticles[index]
            print(article.id)
            let updatedArticle = BBCNewsArticle(
                guid: oldArticle.link,
                provider: oldArticle.provider,
                title: oldArticle.title,
                link: oldArticle.link,
                description: oldArticle.description,
                detailsDescription: description,
                pubDate: oldArticle.pubDate,
                mediaThumbnail: oldArticle.mediaThumbnail
            )
            
            savedArticles[index] = updatedArticle
            saveSaved(savedArticles)
        } else {
            let minimalArticle = BBCNewsArticle(
                guid: article.id,
                provider: article.provider,
                title: article.title,
                link: article.link,
                description: article.description,
                detailsDescription: description,
                pubDate: article.pubDate,
                mediaThumbnail: article.mediaThumbnail
            )
            
            savedArticles.append(minimalArticle)
            saveSaved(savedArticles)
            print("Minimal article created from URL only")
        }
    }
}
