//
//  Search.swift
//  StoreSearch
//
//  Created by Павел Попов on 08.12.2026.
//

import Foundation

class Search {

    typealias SearchComplete = (Bool) -> Void

    enum Category: Int {
        case all = 0
        case music = 1
        case software = 2
        case ebooks = 3

        var type: String {
            switch self {
            case .all: return ""
            case .music: return "musicTrack"
            case .software: return "software"
            case .ebooks: return "ebook"
            }
        }
    }

    enum State {
        case notSearchedYet
        case loading
        case noResults
        case results([SearchResult])
    }

    private(set) var state: State = .notSearchedYet

    private var dataTask: URLSessionDataTask?

    func performSearch(for text: String, category: Category, completion: @escaping SearchComplete) {
        performSearch(for: text, category: category, useRegionalSettings: true, completion: completion)
    }

    private func performSearch(
        for text: String,
        category: Category,
        useRegionalSettings: Bool,
        completion: @escaping SearchComplete
    ) {
        if !text.isEmpty {
            dataTask?.cancel()

            state = .loading

            let url = iTunesURL(searchText: text, category: category, useRegionalSettings: useRegionalSettings)
            let session = URLSession.shared

            dataTask = session.dataTask(with: url) { data, response, error in
                if let error = error as NSError?, error.code == -999 {
                    return
                }

                if let httpResponse = response as? HTTPURLResponse,
                    httpResponse.statusCode == 200, let data = data {
                    var searchResults = self.parse(data: data)
                    let newState: State
                    if searchResults.isEmpty {
                        newState = .noResults
                    } else {
                        searchResults.sort(by: <)
                        newState = .results(searchResults)
                    }
                    DispatchQueue.main.async {
                        self.state = newState
                        completion(true)
                    }
                } else if useRegionalSettings {
                    // The device's language/region combination may not be
                    // recognized by the iTunes Store web service. Retry once
                    // with the plain, region-agnostic request.
                    self.performSearch(for: text, category: category, useRegionalSettings: false, completion: completion)
                } else {
                    DispatchQueue.main.async {
                        self.state = .notSearchedYet
                        completion(false)
                    }
                }
            }
            dataTask?.resume()
        }
    }

    private func iTunesURL(searchText: String, category: Category, useRegionalSettings: Bool) -> URL {
        let kind = category.type
        let encodedText = searchText.addingPercentEncoding(withAllowedCharacters: CharacterSet.urlQueryAllowed)!

        var urlString = "https://itunes.apple.com/search?" +
            "term=\(encodedText)&limit=200&entity=\(kind)"

        if useRegionalSettings {
            let locale = Locale.autoupdatingCurrent
            let countryCode = locale.region?.identifier ?? "US"
            // The iTunes Search API's lang parameter only officially
            // supports English or Japanese; any other language is ignored,
            // so only send it when it matches one of those two.
            let languageCode = locale.language.languageCode?.identifier ?? "en"
            if languageCode == "ja" {
                urlString += "&lang=ja_JP"
            } else {
                urlString += "&lang=en_US"
            }
            urlString += "&country=\(countryCode)"
        }

        let url = URL(string: urlString)
        print("URL: \(url!)")
        return url!
    }

    private func parse(data: Data) -> [SearchResult] {
        do {
            let decoder = JSONDecoder()
            let result = try decoder.decode(ResultArray.self, from: data)
            return result.results
        } catch {
            print("JSON Error: \(error)")
            return []
        }
    }
}
