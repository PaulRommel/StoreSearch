//
//  SearchViewController.swift
//  StoreSearch
//
//  Created by Павел Попов on 06.12.2026.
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
    private let toolbar = UIToolbar()
    private let segmentedControl = UISegmentedControl(items: ["All", "Music", "Software", "E-books"])
    private var searchResults = [SearchResult]()
    private var hasSearched = false
    private var isLoading = false
    private var dataTask: URLSessionDataTask?
    var landscapeVC: LandscapeViewController?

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
        
        segmentedControl.selectedSegmentIndex = 0
        segmentedControl.addTarget(self, action: #selector(segmentChanged(_:)), for: .valueChanged)

        tableView.contentInset = UIEdgeInsets(top: 91, left: 0, bottom: 0, right: 0)

        searchBar.becomeFirstResponder()
    }

    private func setupViews() {
        view.addSubview(tableView)
        view.addSubview(searchBar)
        view.addSubview(toolbar)
        
        toolbar.addSubview(segmentedControl)
    }

    private func setupConstraints() {
        tableView.translatesAutoresizingMaskIntoConstraints = false
        searchBar.translatesAutoresizingMaskIntoConstraints = false
        toolbar.translatesAutoresizingMaskIntoConstraints = false
        segmentedControl.translatesAutoresizingMaskIntoConstraints = false

        let guide = view.safeAreaLayoutGuide

        NSLayoutConstraint.activate([

            tableView.topAnchor.constraint(equalTo: view.topAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor),

            searchBar.topAnchor.constraint(equalTo: guide.topAnchor),
            searchBar.leadingAnchor.constraint(equalTo: guide.leadingAnchor),
            searchBar.trailingAnchor.constraint(equalTo: guide.trailingAnchor),

            toolbar.topAnchor.constraint(equalTo: searchBar.bottomAnchor),
            toolbar.leadingAnchor.constraint(equalTo: guide.leadingAnchor),
            toolbar.trailingAnchor.constraint(equalTo: guide.trailingAnchor),

            segmentedControl.leadingAnchor.constraint(equalTo: toolbar.leadingAnchor, constant: 8),
            segmentedControl.trailingAnchor.constraint(equalTo: toolbar.trailingAnchor, constant: -8),
            segmentedControl.centerYAnchor.constraint(equalTo: toolbar.centerYAnchor)
        ])
    }

    // MARK: - Helper Methods

    func iTunesURL(searchText: String, category: Int) -> URL {
        let kind: String
        switch category {
        case 1: kind = "musicTrack"
        case 2: kind = "software"
        case 3: kind = "ebook"
        default: kind = ""
        }

        let encodedText = searchText.addingPercentEncoding(withAllowedCharacters: CharacterSet.urlQueryAllowed)!
        let urlString = "https://itunes.apple.com/search?" +
            "term=\(encodedText)&limit=200&entity=\(kind)"
        let url = URL(string: urlString)
        return url!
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

    private func performSearch() {
        if !searchBar.text!.isEmpty {
            searchBar.resignFirstResponder()

            dataTask?.cancel()

            isLoading = true
            tableView.reloadData()

            hasSearched = true
            searchResults = []

            let url = iTunesURL(
                searchText: searchBar.text!,
                category: segmentedControl.selectedSegmentIndex)

            let session = URLSession.shared

            dataTask = session.dataTask(with: url) { data, response, error in

                if let error = error as NSError?, error.code == -999 {
                    return // Search was cancelled
                } else if let httpResponse = response as? HTTPURLResponse,
                    httpResponse.statusCode == 200, let data = data {
                    self.searchResults = self.parse(data: data)
                    self.searchResults.sort(by: <)

                    DispatchQueue.main.async {
                        self.isLoading = false
                        self.tableView.reloadData()
                    }
                    return
                }

                DispatchQueue.main.async {
                    self.hasSearched = false
                    self.isLoading = false
                    self.tableView.reloadData()
                    self.showNetworkError()
                }
            }
            dataTask?.resume()
        }
    }

    @objc private func segmentChanged(_ sender: UISegmentedControl) {
        performSearch()
    }

    // MARK: - Landscape

    override func willTransition(to newCollection: UITraitCollection, with coordinator: UIViewControllerTransitionCoordinator) {
        super.willTransition(to: newCollection, with: coordinator)

        switch newCollection.verticalSizeClass {
        case .compact:
            showLandscape(with: coordinator)
        case .regular, .unspecified:
            hideLandscape(with: coordinator)
        @unknown default:
            break
        }
    }

    func showLandscape(with coordinator: UIViewControllerTransitionCoordinator) {
        guard landscapeVC == nil else { return }

        landscapeVC = LandscapeViewController()
        if let controller = landscapeVC {
            controller.searchResults = searchResults
            controller.view.frame = view.bounds
            controller.view.alpha = 0

            view.addSubview(controller.view)
            addChild(controller)

            coordinator.animate(
                alongsideTransition: { _ in
                    controller.view.alpha = 1
                    self.searchBar.resignFirstResponder()
                    if self.presentedViewController != nil {
                        self.dismiss(animated: true, completion: nil)
                    }
                }, completion: { _ in
                    controller.didMove(toParent: self)
                })
        }
    }

    func hideLandscape(with coordinator: UIViewControllerTransitionCoordinator) {
        if let controller = landscapeVC {
            controller.willMove(toParent: nil)

            coordinator.animate(
                alongsideTransition: { _ in
                    controller.view.alpha = 0
                }, completion: { _ in
                    controller.view.removeFromSuperview()
                    controller.removeFromParent()
                    self.landscapeVC = nil
                })
        }
    }
}

// MARK: - Search Bar Delegate
extension SearchViewController: UISearchBarDelegate {

    func searchBarSearchButtonClicked(_ searchBar: UISearchBar) {
        performSearch()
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
            cell.configure(for: searchResult)
            return cell
        }
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)

        let detailViewController = DetailViewController()
        detailViewController.searchResult = searchResults[indexPath.row]
        present(detailViewController, animated: true, completion: nil)
    }

    func tableView(_ tableView: UITableView, willSelectRowAt indexPath: IndexPath) -> IndexPath? {

        if searchResults.count == 0 || isLoading {
            return nil
        } else {
            return indexPath
        }
    }
}
