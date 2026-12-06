//
//  LoadingCell.swift
//  StoreSearch
//

import UIKit

// Глава 35 "The activity indicator": в книге это отдельный .xib с лейблом
// "Loading…" и UIActivityIndicatorView внутри UIStackView. Без nib — то же
// самое кодом: UIStackView с лейблом и спиннером, отцентрованный в ячейке
// через Auto Layout.
class LoadingCell: UITableViewCell {

    // Тег 100 — так же, как в книге: по нему потом находят спиннер через
    // cell.viewWithTag(100), а не через IBOutlet (его тут просто нет).
    private static let spinnerTag = 100

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)

        selectionStyle = .none

        let label = UILabel()
        label.text = "Loading…"
        label.font = UIFont.systemFont(ofSize: 15)
        label.textColor = UIColor(named: "ArtistName")

        let spinner = UIActivityIndicatorView(style: .medium)
        spinner.tag = LoadingCell.spinnerTag

        let stack = UIStackView(arrangedSubviews: [label, spinner])
        stack.axis = .horizontal
        stack.spacing = 8
        stack.alignment = .center
        stack.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(stack)

        NSLayoutConstraint.activate([
            stack.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
            stack.centerYAnchor.constraint(equalTo: contentView.centerYAnchor)
        ])
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}
