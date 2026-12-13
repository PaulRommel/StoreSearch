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
    private let segmentedControl = UISegmentedControl(items: [
        NSLocalizedString("All", comment: "Segment control: All"),
        NSLocalizedString("Music", comment: "Segment control: Music"),
        NSLocalizedString("Software", comment: "Segment control: Software"),
        NSLocalizedString("E-books", comment: "Segment control: E-books")
    ])
    private let search = Search()
    var landscapeVC: LandscapeViewController?
    weak var splitViewDetail: DetailViewController?

    override func viewDidLoad() {
        super.viewDidLoad()

        title = NSLocalizedString("Search", comment: "split view primary button")

        setupViews()
        setupConstraints()

        searchBar.delegate = self
        searchBar.placeholder = NSLocalizedString(
            "App name, artist, song, album, e-book",
            comment: "Search bar placeholder")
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

        if UIDevice.current.userInterfaceIdiom != .pad {
            searchBar.becomeFirstResponder()
        }
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        if UIDevice.current.userInterfaceIdiom == .phone {
            navigationController?.navigationBar.isHidden = true
        }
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

    func showNetworkError() {
        DispatchQueue.main.async {
            let alert = UIAlertController(
                title: NSLocalizedString("Whoops...", comment: "Error alert: title"),
                message: NSLocalizedString(
                    "There was an error accessing the iTunes Store. Please try again.",
                    comment: "Error alert: message"),
                preferredStyle: .alert)

            let action = UIAlertAction(
                title: NSLocalizedString("OK", comment: "Error alert: OK button"),
                style: .default,
                handler: nil)
            alert.addAction(action)
            self.present(alert, animated: true, completion: nil)
        }
    }

    private func performSearch() {
        if let category = Search.Category(rawValue: segmentedControl.selectedSegmentIndex) {
            search.performSearch(for: searchBar.text!, category: category) { success in
                if !success {
                    self.showNetworkError()
                }
                self.tableView.reloadData()
                self.landscapeVC?.searchResultsReceived()
            }

            tableView.reloadData()
            searchBar.resignFirstResponder()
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
            if newCollection.horizontalSizeClass == .compact {
                showLandscape(with: coordinator)
            }
        case .regular, .unspecified:
            hideLandscape(with: coordinator)
        @unknown default:
            break
        }
    }

    // MARK: - Private Methods

    private func hidePrimaryPane() {
        UIView.animate(
            withDuration: 0.25,
            animations: {
                self.splitViewController!.preferredDisplayMode = .secondaryOnly
            }, completion: { _ in
                self.splitViewController!.preferredDisplayMode = .automatic
            }
        )
    }

    func showLandscape(with coordinator: UIViewControllerTransitionCoordinator) {
        guard landscapeVC == nil else { return }

        landscapeVC = LandscapeViewController()
        if let controller = landscapeVC {
            controller.search = search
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
                    if self.presentedViewController != nil {
                        self.dismiss(animated: true, completion: nil)
                    }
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
        switch search.state {
        case .notSearchedYet:
            return 0
        case .loading:
            return 1
        case .noResults:
            return 1
        case .results(let list):
            return list.count
        }
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        switch search.state {
        case .notSearchedYet:
            fatalError("Should never get here")

        case .loading:
            let cell = tableView.dequeueReusableCell(
                withIdentifier: TableView.CellIdentifiers.loadingCell,
                for: indexPath)

            let spinner = cell.viewWithTag(100) as! UIActivityIndicatorView
            spinner.startAnimating()
            return cell

        case .noResults:
            return tableView.dequeueReusableCell(
                withIdentifier: TableView.CellIdentifiers.nothingFoundCell,
                for: indexPath)

        case .results(let list):
            let cell = tableView.dequeueReusableCell(
                withIdentifier: TableView.CellIdentifiers.searchResultCell,
                for: indexPath) as! SearchResultCell

            let searchResult = list[indexPath.row]
            cell.configure(for: searchResult)
            return cell
        }
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        searchBar.resignFirstResponder()

        if view.window!.rootViewController!.traitCollection.horizontalSizeClass == .compact {
            tableView.deselectRow(at: indexPath, animated: true)

            if case .results(let list) = search.state {
                let detailViewController = DetailViewController()
                detailViewController.searchResult = list[indexPath.row]
                detailViewController.isPopUp = true
                present(detailViewController, animated: true, completion: nil)
            }
        } else {
            if case .results(let list) = search.state {
                splitViewDetail?.searchResult = list[indexPath.row]
            }
            if splitViewController!.displayMode != .oneBesideSecondary {
                hidePrimaryPane()
            }
        }
    }

    func tableView(_ tableView: UITableView, willSelectRowAt indexPath: IndexPath) -> IndexPath? {
        switch search.state {
        case .notSearchedYet, .loading, .noResults:
            return nil
        case .results:
            return indexPath
        }
    }
}
