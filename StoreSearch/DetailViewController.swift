//
//  DetailViewController.swift
//  StoreSearch
//
//  Created by Павел Попов on 06.12.2026.
//

import UIKit
import MessageUI

class DetailViewController: UIViewController {

    private let popupView = UIView()
    private let closeButton = UIButton(type: .system)
    private let mainStack = UIStackView()
    private let grid = UIStackView()

    private let artworkImageView = UIImageView()
    private let nameLabel = UILabel()
    private let artistNameLabel = UILabel()
    private let kindTitleLabel = UILabel()
    private let genreTitleLabel = UILabel()
    private let kindLabel = UILabel()
    private let genreLabel = UILabel()
    private let priceButton = UIButton(type: .system)

    private var popupLeadingConstraint: NSLayoutConstraint!
    private var popupTrailingConstraint: NSLayoutConstraint!
    private var imageWidthConstraint: NSLayoutConstraint!
    private var imageHeightConstraint: NSLayoutConstraint!

    enum AnimationStyle {
        case slide
        case fade
    }

    var isPopUp = false

    var searchResult: SearchResult! {
        didSet {
            if isViewLoaded {
                updateUI()
            }
        }
    }
    var downloadTask: URLSessionDownloadTask?
    var dismissStyle = AnimationStyle.fade

    override init(nibName nibNameOrNil: String?, bundle nibBundleOrNil: Bundle?) {
        super.init(nibName: nibNameOrNil, bundle: nibBundleOrNil)
        transitioningDelegate = self
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()

        setupViews()
        setupConstraints()
        applySizeClassStyling()

        closeButton.isHidden = !isPopUp

        if isPopUp {
            popupView.layer.cornerRadius = 10

            let gestureRecognizer = UITapGestureRecognizer(target: self, action: #selector(close))
            gestureRecognizer.cancelsTouchesInView = false
            gestureRecognizer.delegate = self
            view.addGestureRecognizer(gestureRecognizer)

            view.backgroundColor = UIColor.clear
            let dimmingView = GradientView(frame: CGRect.zero)
            dimmingView.frame = view.bounds
            dimmingView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
            view.insertSubview(dimmingView, at: 0)
        } else {
            view.backgroundColor = UIColor.secondarySystemBackground
            popupView.isHidden = true

            // Popover action button
            navigationItem.rightBarButtonItem = UIBarButtonItem(
                barButtonSystemItem: .action,
                target: self,
                action: #selector(showPopover(_:)))
        }

        if searchResult != nil {
            updateUI()
        }
    }

    override func traitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {
        super.traitCollectionDidChange(previousTraitCollection)
        guard isViewLoaded else { return }
        if traitCollection.horizontalSizeClass != previousTraitCollection?.horizontalSizeClass ||
            traitCollection.verticalSizeClass != previousTraitCollection?.verticalSizeClass {
            applySizeClassStyling()
        }
    }

    private func setupViews() {

        popupView.backgroundColor = UIColor(named: "DetailBG")
        view.addSubview(popupView)

        let closeConfig = UIImage.SymbolConfiguration(pointSize: 22, weight: .regular, scale: .small)
        closeButton.setImage(UIImage(systemName: "xmark.circle.fill", withConfiguration: closeConfig), for: .normal)
        closeButton.tintColor = UIColor(named: "AccentColor")
        closeButton.addTarget(self, action: #selector(close), for: .touchUpInside)

        artworkImageView.contentMode = .scaleAspectFit

        nameLabel.font = UIFont.preferredFont(forTextStyle: .headline)
        nameLabel.adjustsFontForContentSizeCategory = true
        nameLabel.numberOfLines = 0
        nameLabel.textAlignment = .center

        artistNameLabel.font = UIFont.preferredFont(forTextStyle: .subheadline)
        artistNameLabel.adjustsFontForContentSizeCategory = true
        artistNameLabel.textAlignment = .center

        kindTitleLabel.text = NSLocalizedString("Type:", comment: "Detail popup: Type label")
        genreTitleLabel.text = NSLocalizedString("Genre:", comment: "Detail popup: Genre label")
        for label in [kindTitleLabel, genreTitleLabel, kindLabel, genreLabel] {
            label.font = UIFont.preferredFont(forTextStyle: .caption1)
            label.adjustsFontForContentSizeCategory = true
        }
        for label in [kindTitleLabel, genreTitleLabel] {
            label.textColor = UIColor(named: "ArtistName")
            label.setContentHuggingPriority(UILayoutPriority(252), for: .horizontal)
        }

        var priceConfig = UIButton.Configuration.filled()
        priceConfig.title = "$9.99"
        priceConfig.baseBackgroundColor = UIColor(named: "AccentColor")
        priceConfig.baseForegroundColor = .white
        priceConfig.cornerStyle = .capsule
        priceConfig.contentInsets = NSDirectionalEdgeInsets(top: 4, leading: 16, bottom: 4, trailing: 16)
        priceConfig.titleTextAttributesTransformer = UIConfigurationTextAttributesTransformer { incoming in
            var outgoing = incoming
            outgoing.font = UIFontMetrics(forTextStyle: .headline).scaledFont(for: UIFont.boldSystemFont(ofSize: 20))
            return outgoing
        }
        priceButton.configuration = priceConfig
        priceButton.addTarget(self, action: #selector(openInStore), for: .touchUpInside)

        let imageWrapper = UIStackView(arrangedSubviews: [artworkImageView])
        imageWrapper.axis = .vertical
        imageWrapper.alignment = .center

        let column1 = UIStackView(arrangedSubviews: [kindTitleLabel, genreTitleLabel])
        column1.axis = .vertical
        column1.spacing = 8

        let column2 = UIStackView(arrangedSubviews: [kindLabel, genreLabel])
        column2.axis = .vertical
        column2.spacing = 8

        grid.addArrangedSubview(column1)
        grid.addArrangedSubview(column2)
        grid.axis = .horizontal
        grid.spacing = 8

        let priceWrapper = UIStackView(arrangedSubviews: [priceButton])
        priceWrapper.axis = .vertical
        priceWrapper.alignment = .trailing

        mainStack.addArrangedSubview(imageWrapper)
        mainStack.addArrangedSubview(nameLabel)
        mainStack.addArrangedSubview(artistNameLabel)
        mainStack.addArrangedSubview(grid)
        mainStack.addArrangedSubview(priceWrapper)
        mainStack.axis = .vertical
        mainStack.alignment = .fill
        mainStack.distribution = .equalSpacing
        popupView.addSubview(mainStack)
        popupView.addSubview(closeButton)
    }

    private func setupConstraints() {
        popupView.translatesAutoresizingMaskIntoConstraints = false
        closeButton.translatesAutoresizingMaskIntoConstraints = false
        mainStack.translatesAutoresizingMaskIntoConstraints = false
        artworkImageView.translatesAutoresizingMaskIntoConstraints = false

        popupLeadingConstraint = popupView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 32)
        popupTrailingConstraint = popupView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -32)
        imageWidthConstraint = artworkImageView.widthAnchor.constraint(equalToConstant: 100)
        imageHeightConstraint = artworkImageView.heightAnchor.constraint(equalToConstant: 100)

        NSLayoutConstraint.activate([

            popupView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            popupView.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            popupLeadingConstraint,
            popupTrailingConstraint,
            popupView.topAnchor.constraint(greaterThanOrEqualTo: view.topAnchor, constant: 16),
            popupView.bottomAnchor.constraint(lessThanOrEqualTo: view.bottomAnchor, constant: -16),

            mainStack.topAnchor.constraint(equalTo: popupView.topAnchor, constant: 16),
            mainStack.leadingAnchor.constraint(equalTo: popupView.leadingAnchor, constant: 16),
            mainStack.trailingAnchor.constraint(equalTo: popupView.trailingAnchor, constant: -16),
            mainStack.bottomAnchor.constraint(equalTo: popupView.bottomAnchor, constant: -16),

            imageWidthConstraint,
            imageHeightConstraint,

            closeButton.topAnchor.constraint(equalTo: popupView.topAnchor, constant: 8),
            closeButton.trailingAnchor.constraint(equalTo: popupView.trailingAnchor, constant: -8)
        ])
    }

    private func applySizeClassStyling() {
        let isRegularRegular = traitCollection.horizontalSizeClass == .regular
            && traitCollection.verticalSizeClass == .regular

        if isRegularRegular {
            popupLeadingConstraint.constant = 80
            popupTrailingConstraint.constant = -80
            imageWidthConstraint.constant = 180
            imageHeightConstraint.constant = 180
            mainStack.spacing = 20
            grid.spacing = 20
            nameLabel.font = UIFont.boldSystemFont(ofSize: 28)
            for label in [artistNameLabel, kindTitleLabel, genreTitleLabel, kindLabel, genreLabel] {
                label.font = UIFont.systemFont(ofSize: 20)
            }
        } else {
            let horizontalMargin: CGFloat = traitCollection.verticalSizeClass == .compact ? 150 : 32
            popupLeadingConstraint.constant = horizontalMargin
            popupTrailingConstraint.constant = -horizontalMargin
            imageWidthConstraint.constant = 100
            imageHeightConstraint.constant = 100
            mainStack.spacing = 0
            grid.spacing = 8
            nameLabel.font = UIFont.preferredFont(forTextStyle: .headline)
            artistNameLabel.font = UIFont.preferredFont(forTextStyle: .subheadline)
            for label in [kindTitleLabel, genreTitleLabel, kindLabel, genreLabel] {
                label.font = UIFont.preferredFont(forTextStyle: .caption1)
            }
        }

        view.layoutIfNeeded()
    }

    // MARK: - Actions

    @objc private func close() {
        dismissStyle = .slide
        dismiss(animated: true, completion: nil)
    }

    @objc private func openInStore() {
        if let url = URL(string: searchResult.storeURL) {
            UIApplication.shared.open(url, options: [:], completionHandler: nil)
        }
    }

    // MARK: - Helper Methods

    private func updateUI() {
        nameLabel.text = searchResult.name

        if searchResult.artist.isEmpty {
            artistNameLabel.text = NSLocalizedString("Unknown", comment: "Unknown")
        } else {
            artistNameLabel.text = searchResult.artist
        }

        kindLabel.text = searchResult.type
        genreLabel.text = searchResult.genre

        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = searchResult.currency

        let priceText: String
        if searchResult.price == 0 {
            priceText = NSLocalizedString("Free", comment: "Price: Free")
        } else if let text = formatter.string(from: searchResult.price as NSNumber) {
            priceText = text
        } else {
            priceText = ""
        }

        priceButton.configuration?.title = priceText

        if let largeURL = URL(string: searchResult.imageLarge) {
            downloadTask = artworkImageView.loadImage(url: largeURL)
        }

        popupView.isHidden = false
    }

    @objc func showPopover(_ sender: UIBarButtonItem) {
        let popover = MenuViewController()
        popover.modalPresentationStyle = .popover
        popover.preferredContentSize = CGSize(width: 320, height: 204)
        if let ppc = popover.popoverPresentationController {
            ppc.barButtonItem = sender
        }
        popover.delegate = self
        present(popover, animated: true, completion: nil)
    }

    deinit {
        print("deinit \(self)")
        downloadTask?.cancel()
    }
}

// MARK: - Gesture Recognizer Delegate
extension DetailViewController: UIGestureRecognizerDelegate {

    func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldReceive touch: UITouch) -> Bool {
        return (touch.view === self.view)
    }
}

// MARK: - Transitioning Delegate
extension DetailViewController: UIViewControllerTransitioningDelegate {

    func animationController(
        forPresented presented: UIViewController,
        presenting: UIViewController,
        source: UIViewController
    ) -> UIViewControllerAnimatedTransitioning? {
        return BounceAnimationController()
    }

    func animationController(
        forDismissed dismissed: UIViewController
    ) -> UIViewControllerAnimatedTransitioning? {
        switch dismissStyle {
        case .slide:
            return SlideOutAnimationController()
        case .fade:
            return FadeOutAnimationController()
        }
    }
}

// MARK: - Menu View Controller Delegate
extension DetailViewController: MenuViewControllerDelegate {

    func menuViewControllerSendEmail(_ controller: MenuViewController) {
        dismiss(animated: true) {
            if MFMailComposeViewController.canSendMail() {
                let controller = MFMailComposeViewController()
                controller.setSubject(NSLocalizedString("Support Request", comment: "Email subject"))
                controller.setToRecipients(["support@storesearch-app.example.com"])
                controller.mailComposeDelegate = self
                self.present(controller, animated: true, completion: nil)
            }
        }
    }
}

// MARK: - Mail Compose View Controller Delegate
extension DetailViewController: MFMailComposeViewControllerDelegate {

    func mailComposeController(
        _ controller: MFMailComposeViewController,
        didFinishWith result: MFMailComposeResult,
        error: Error?
    ) {
        dismiss(animated: true, completion: nil)
    }
}
