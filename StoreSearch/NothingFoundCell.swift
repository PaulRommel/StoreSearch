//
//  NothingFoundCell.swift
//  StoreSearch
//
//  Created by Павел Попов on 29.11.2026.
//

import UIKit

class NothingFoundCell: UITableViewCell {

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)

        selectionStyle = .none

        let label = UILabel()
        label.text = NSLocalizedString("Nothing Found", comment: "Landscape: no results label")
        label.font = UIFont.systemFont(ofSize: 15)
        label.textColor = UIColor(named: "ArtistName")
        label.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(label)

        NSLayoutConstraint.activate([
            label.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
            label.centerYAnchor.constraint(equalTo: contentView.centerYAnchor)
        ])
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}
