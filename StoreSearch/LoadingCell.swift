//
//  LoadingCell.swift
//  StoreSearch
//
//  Created by Павел Попов on 29.11.2026.
//

import UIKit

class LoadingCell: UITableViewCell {

    private static let spinnerTag = 100

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)

        selectionStyle = .none

        let label = UILabel()
        label.text = NSLocalizedString("Loading…", comment: "Loading cell: spinner label")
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
