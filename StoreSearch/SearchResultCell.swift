//
//  SearchResultCell.swift
//  StoreSearch
//
//  Created by Павел Попов on 29.11.2026.
//

import UIKit

class SearchResultCell: UITableViewCell {

    let nameLabel = UILabel()
    let artistNameLabel = UILabel()
    let artworkImageView = UIImageView()

    var downloadTask: URLSessionDownloadTask?

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupViews()
        setupConstraints()
        setupSelectedBackground()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func setupViews() {

        let config = UIImage.SymbolConfiguration(weight: .thin)
        artworkImageView.image = UIImage(systemName: "square", withConfiguration: config)
        artworkImageView.tintColor = .systemGray
        artworkImageView.contentMode = .scaleAspectFit

        nameLabel.font = UIFont.systemFont(ofSize: 18)
        nameLabel.setContentCompressionResistancePriority(UILayoutPriority(751), for: .vertical)

        artistNameLabel.font = UIFont.systemFont(ofSize: 15)
        artistNameLabel.textColor = UIColor(named: "ArtistName")

        contentView.addSubview(artworkImageView)
        contentView.addSubview(nameLabel)
        contentView.addSubview(artistNameLabel)
    }

    private func setupConstraints() {
        artworkImageView.translatesAutoresizingMaskIntoConstraints = false
        nameLabel.translatesAutoresizingMaskIntoConstraints = false
        artistNameLabel.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            artworkImageView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            artworkImageView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 10),
            artworkImageView.widthAnchor.constraint(equalToConstant: 60),
            artworkImageView.heightAnchor.constraint(equalToConstant: 60),

            nameLabel.leadingAnchor.constraint(equalTo: artworkImageView.trailingAnchor, constant: 8),
            nameLabel.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 16),
            nameLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),

            artistNameLabel.leadingAnchor.constraint(equalTo: artworkImageView.trailingAnchor, constant: 8),
            artistNameLabel.topAnchor.constraint(equalTo: nameLabel.bottomAnchor, constant: 8),
            artistNameLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            artistNameLabel.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -16)
        ])
    }

    private func setupSelectedBackground() {
        let selectedView = UIView(frame: .zero)
        selectedView.backgroundColor = UIColor(named: "SearchBar")?.withAlphaComponent(0.5)
        selectedBackgroundView = selectedView
    }

    // MARK: - Helper Methods

    func configure(for result: SearchResult) {
        nameLabel.text = result.name

        if result.artist.isEmpty {
            artistNameLabel.text = NSLocalizedString("Unknown", comment: "Unknown")
        } else {
            artistNameLabel.text = String(
                format: NSLocalizedString(
                    "ARTIST_NAME_LABEL_FORMAT",
                    comment: "Format for artist name label"),
                result.artist,
                result.type)
        }

        let config = UIImage.SymbolConfiguration(weight: .thin)
        artworkImageView.image = UIImage(systemName: "square", withConfiguration: config)
        if let smallURL = URL(string: result.imageSmall) {
            downloadTask = artworkImageView.loadImage(url: smallURL)
        }
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        downloadTask?.cancel()
        downloadTask = nil
    }
}
