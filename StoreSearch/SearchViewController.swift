//
//  SearchViewController.swift
//  StoreSearch
//
//  Created by Павел Попов on 29.11.2026.
//

import UIKit

class SearchViewController: UIViewController {

    struct TableView {
        struct CellIdentifiers {
            static let searchResultCell = "SearchResultCell"
            static let nothingFoundCell = "NothingFoundCell"
            static let loadingCell = "LoadingCell"
        }
    }

    private let searchBar = UISearchBar()
    private let tableView = UITableView(frame: .zero, style: .plain)

    private var searchResults = [SearchResult]()
    private var hasSearched = false
    private var isLoading = false

    override func viewDidLoad() {
        super.viewDidLoad()

        setupViews()
        setupConstraints()

        searchBar.delegate = self
        searchBar.placeholder = "App name, artist, song, album, e-book"
        searchBar.barTintColor = UIColor(named: "SearchBar")

        tableView.dataSource = self
        tableView.delegate = self
        tableView.keyboardDismissMode = .interactive

        tableView.register(SearchResultCell.self, forCellReuseIdentifier: TableView.CellIdentifiers.searchResultCell)
        tableView.register(NothingFoundCell.self, forCellReuseIdentifier: TableView.CellIdentifiers.nothingFoundCell)
        tableView.register(LoadingCell.self, forCellReuseIdentifier: TableView.CellIdentifiers.loadingCell)
        tableView.rowHeight = 80

        tableView.contentInset = UIEdgeInsets(top: 51, left: 0, bottom: 0, right: 0)

        searchBar.becomeFirstResponder()
    }

    private func setupViews() {
        view.addSubview(tableView)
        view.addSubview(searchBar)
    }

    private func setupConstraints() {
        tableView.translatesAutoresizingMaskIntoConstraints = false
        searchBar.translatesAutoresizingMaskIntoConstraints = false

        let guide = view.safeAreaLayoutGuide

        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: view.topAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor),

            searchBar.topAnchor.constraint(equalTo: guide.topAnchor),
            searchBar.leadingAnchor.constraint(equalTo: guide.leadingAnchor),
            searchBar.trailingAnchor.constraint(equalTo: guide.trailingAnchor)
        ])
    }

    // MARK: - Helper Methods

    func iTunesURL(searchText: String) -> URL {
        let encodedText = searchText.addingPercentEncoding(withAllowedCharacters: CharacterSet.urlQueryAllowed)!
        let urlString = String(format: "https://itunes.apple.com/search?term=%@&limit=200", encodedText)
        let url = URL(string: urlString)
        return url!
    }

    func performStoreRequest(with url: URL) -> Data? {
        do {
            return try Data(contentsOf: url)
        } catch {
            print("Download Error: \(error.localizedDescription)")
            showNetworkError()
            return nil
        }
    }

    func parse(data: Data) -> [SearchResult] {
        do {
            let decoder = JSONDecoder()
            let result = try decoder.decode(ResultArray.self, from: data)
            return result.results
        } catch {
            print("JSON Error: \(error)")
            return []
        }
    }

    func showNetworkError() {
        DispatchQueue.main.async {
            let alert = UIAlertController(
                title: "Whoops...",
                message: "There was an error accessing the iTunes Store." +
                    " Please try again.",
                preferredStyle: .alert)

            let action = UIAlertAction(title: "OK", style: .default, handler: nil)
            alert.addAction(action)
            self.present(alert, animated: true, completion: nil)
        }
    }
}

// MARK: - Search Bar Delegate
extension SearchViewController: UISearchBarDelegate {

    func searchBarSearchButtonClicked(_ searchBar: UISearchBar) {

        if !searchBar.text!.isEmpty {
            searchBar.resignFirstResponder()

            isLoading = true
            tableView.reloadData()

            hasSearched = true
            searchResults = []

            let queue = DispatchQueue.global()
            let url = iTunesURL(searchText: searchBar.text!)

            queue.async {
                if let data = self.performStoreRequest(with: url) {
                    self.searchResults = self.parse(data: data)
                    self.searchResults.sort(by: <)
                }

                DispatchQueue.main.async {
                    self.isLoading = false
                    self.tableView.reloadData()
                }
            }
        }
    }

    func position(for bar: UIBarPositioning) -> UIBarPosition {
        return .topAttached
    }
}

// MARK: - Table View Delegate & Data Source

extension SearchViewController: UITableViewDelegate, UITableViewDataSource {

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if isLoading {
            return 1
        } else if !hasSearched {
            return 0
        } else if searchResults.count == 0 {
            return 1
        } else {
            return searchResults.count
        }
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {

        if isLoading {
            let cell = tableView.dequeueReusableCell(
                withIdentifier: TableView.CellIdentifiers.loadingCell,
                for: indexPath)

            let spinner = cell.viewWithTag(100) as! UIActivityIndicatorView
            spinner.startAnimating()
            return cell
        }

        if searchResults.count == 0 {
            return tableView.dequeueReusableCell(
                withIdentifier: TableView.CellIdentifiers.nothingFoundCell,
                for: indexPath)
        } else {
            let cell = tableView.dequeueReusableCell(
                withIdentifier: TableView.CellIdentifiers.searchResultCell,
                for: indexPath) as! SearchResultCell

            let searchResult = searchResults[indexPath.row]
            cell.nameLabel.text = searchResult.name

            if searchResult.artist.isEmpty {
                cell.artistNameLabel.text = "Unknown"
            } else {
                cell.artistNameLabel.text = String(
                    format: "%@ (%@)",
                    searchResult.artist,
                    searchResult.type)
            }
            return cell
        }
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
    }

    func tableView(_ tableView: UITableView, willSelectRowAt indexPath: IndexPath) -> IndexPath? {

        if searchResults.count == 0 || isLoading {
            return nil
        } else {
            return indexPath
        }
    }
}
