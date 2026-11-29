//
//  SearchViewController.swift
//  StoreSearch
//

import UIKit

// Глава 32 "Search Bar": первый экран StoreSearch — обычный UIViewController,
// а не UITableViewController. UITableViewController годится только тогда,
// когда весь экран — это сама таблица; здесь же помимо таблицы есть ещё и
// UISearchBar, поэтому берём базовый UIViewController и подключаем
// протоколы таблицы вручную (ниже, без override).
class SearchViewController: UIViewController {

    private let searchBar = UISearchBar()
    private let tableView = UITableView(frame: .zero, style: .plain)

    private let searchResultCellIdentifier = "SearchResultCell"

    // Раньше результат поиска был бы просто String. Используем отдельный
    // класс SearchResult, чтобы позже было куда добавлять остальные поля
    // (цена, обложка и т.д.) из настоящего ответа iTunes Store.
    private var searchResults = [SearchResult]()

    // Отличаем "ещё не искали" от "искали, но ничего не нашли" — без этого
    // флага обе ситуации выглядели бы одинаково (пустой массив). Книга
    // специально выбирает Bool вместо optional-массива: с optional пришлось
    // бы разворачивать его через if let в паре мест без особой пользы.
    private var hasSearched = false

    override func viewDidLoad() {
        super.viewDidLoad()

        setupViews()
        setupConstraints()

        searchBar.delegate = self
        searchBar.placeholder = "App name, artist, song, album, e-book"

        tableView.dataSource = self
        tableView.delegate = self
        tableView.keyboardDismissMode = .interactive

        // У UISearchBar нет аналога "Scroll View - Content Inset" в
        // инспекторе storyboard — настраиваем смещение контента таблицы
        // кодом, чтобы первая строка не пряталась под строкой поиска
        // (её собственная высота — ровно 51pt).
        tableView.contentInset = UIEdgeInsets(top: 51, left: 0, bottom: 0, right: 0)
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
            // Таблица растягивается на весь экран (а не на Safe Area),
            // чтобы её содержимое могло прокручиваться под строкой поиска.
            tableView.topAnchor.constraint(equalTo: view.topAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor),

            // У UISearchBar есть собственная внутренняя высота (51pt),
            // поэтому constraint по высоте, в отличие от таблицы, не нужен.
            searchBar.topAnchor.constraint(equalTo: guide.topAnchor),
            searchBar.leadingAnchor.constraint(equalTo: guide.leadingAnchor),
            searchBar.trailingAnchor.constraint(equalTo: guide.trailingAnchor)
        ])
    }
}

// MARK: - Search Bar Delegate
extension SearchViewController: UISearchBarDelegate {

    func searchBarSearchButtonClicked(_ searchBar: UISearchBar) {
        // Прячем клавиатуру сразу по нажатию Search — иначе она закрывает
        // половину таблицы и не скрывается сама.
        searchBar.resignFirstResponder()

        searchResults = []

        // Глава 32 "Handle not getting any results": специально не находим
        // ничего по запросу "justin bieber", чтобы заранее проверить
        // состояние "ничего не найдено" — до появления настоящего поиска
        // по iTunes Store.
        if searchBar.text! != "justin bieber" {
            for i in 0...2 {
                let searchResult = SearchResult()
                searchResult.name = String(format: "Fake Result %d for", i)
                searchResult.artistName = searchBar.text!
                searchResults.append(searchResult)
            }
        }

        hasSearched = true
        tableView.reloadData()
    }

    // Этого метода нет в самом UISearchBarDelegate — он объявлен в
    // UIBarPositioningDelegate, от которого UISearchBarDelegate наследуется.
    // .topAttached визуально "сливает" строку поиска со статус-баром,
    // убирая тонкую полоску-разделитель между ними.
    func position(for bar: UIBarPositioning) -> UIBarPosition {
        return .topAttached
    }
}

// MARK: - Table View Delegate & Data Source
// SearchViewController — обычный UIViewController, а не
// UITableViewController, который уже сам подключает эти протоколы.
// Поэтому дата-сорс и делегат таблицы подключаются вручную, а методы ниже
// идут без override — переопределять тут попросту нечего.
extension SearchViewController: UITableViewDelegate, UITableViewDataSource {

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if !hasSearched {
            return 0
        } else if searchResults.count == 0 {
            return 1
        } else {
            return searchResults.count
        }
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        var cell: UITableViewCell! = tableView.dequeueReusableCell(withIdentifier: searchResultCellIdentifier)
        if cell == nil {
            cell = UITableViewCell(style: .subtitle, reuseIdentifier: searchResultCellIdentifier)
        }

        if searchResults.count == 0 {
            cell.textLabel!.text = "(Nothing found)"
            cell.detailTextLabel!.text = ""
        } else {
            let searchResult = searchResults[indexPath.row]
            cell.textLabel!.text = searchResult.name
            cell.detailTextLabel!.text = searchResult.artistName
        }

        return cell
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
    }

    func tableView(_ tableView: UITableView, willSelectRowAt indexPath: IndexPath) -> IndexPath? {
        // Не даём выделять строку "(Nothing found)" — выделять нечего.
        if searchResults.count == 0 {
            return nil
        } else {
            return indexPath
        }
    }
}
