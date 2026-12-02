//
//  PACustomInfoflowView.swift
//  MindLab
//

import UIKit
import BUAdSDK
import Kingfisher

final class PACustomInfoflowView: UIView {
    private weak var adTag: UIImageView?
    private weak var detailTag: UIImageView?
    private weak var closeButton: UIButton?
    private weak var currentCanvas: BUMCanvasView?
    private var onClose: (() -> Void)?
    private var contentHeight: CGFloat = UIView.noIntrinsicMetric
    var onHeightChange: ((CGFloat) -> Void)?

    override var intrinsicContentSize: CGSize {
        CGSize(width: UIView.noIntrinsicMetric, height: contentHeight)
    }

    func configure(ad: BUNativeAd, onClose: @escaping () -> Void) {
        guard let mediation = ad.mediation else { return }
        self.onClose = onClose
        let canvas = mediation.canvasView
        if let currentCanvas = currentCanvas, currentCanvas !== canvas {
            currentCanvas.removeFromSuperview()
        }
        currentCanvas = canvas
        canvas.frame = bounds
        canvas.autoresizingMask = [.flexibleWidth, .flexibleHeight]

        var imageWidth = 0.0
        var imageHeight = 0.0
        if let image = ad.data?.imageAry?.first, image.width > 0, image.height > 0 {
            let ratio = CGFloat(image.width / image.height)
            if ratio < 1 {
                imageHeight = 180
                imageWidth = imageHeight * ratio
            } else {
                imageWidth = 136
                imageHeight = imageWidth * CGFloat(image.height / image.width)
            }
        }

        let isVideo = (ad.data?.imageMode).map { isVideoAd($0) } ?? false
        if isVideo {
            canvas.mediaView?.frame = CGRect(x: 0, y: 10, width: imageWidth, height: imageHeight)
            mediation.reSizeMediaView()
            let mediaFrame = canvas.mediaView?.frame ?? .zero
            canvas.titleLabel.frame = CGRect(x: mediaFrame.maxX + 16, y: mediaFrame.minY,
                                             width: canvas.frame.width - mediaFrame.maxX - 26, height: 50)
            canvas.titleLabel.numberOfLines = 2
            canvas.titleLabel.font = .systemFont(ofSize: 15)
            canvas.titleLabel.textColor = UIColor(hexString: "#333333")
            canvas.titleLabel.text = ad.data?.adTitle
            canvas.descLabel.frame = CGRect(x: canvas.titleLabel.frame.minX, y: canvas.titleLabel.frame.maxY + 5,
                                            width: canvas.frame.width - mediaFrame.maxX - 26, height: 20)
        } else {
            if let image = ad.data?.imageAry?.first, let string = image.imageURL {
                canvas.imageView.frame = CGRect(x: 10, y: 10, width: imageWidth, height: imageHeight)
                canvas.imageView.kf.setImage(with: URL(string: string))
            }
            let imageFrame = canvas.imageView.frame
            canvas.titleLabel.frame = CGRect(x: imageFrame.maxX + 16, y: imageFrame.minY,
                                             width: canvas.frame.width - imageFrame.maxX - 26, height: 50)
            canvas.titleLabel.numberOfLines = 2
            canvas.titleLabel.text = ad.data?.adTitle
            canvas.titleLabel.textColor = UIColor(hexString: "#333333")
            canvas.descLabel.frame = CGRect(x: canvas.titleLabel.frame.minX, y: canvas.titleLabel.frame.maxY + 5,
                                            width: max(0, canvas.frame.width - imageFrame.maxX - 26), height: 20)
        }
        canvas.descLabel.numberOfLines = 1
        canvas.descLabel.font = .systemFont(ofSize: 12)
        canvas.descLabel.textColor = UIColor(hexString: "#999999")
        canvas.descLabel.text = ad.data?.adSource

        let mediaFrame = isVideo ? (canvas.mediaView?.frame ?? .zero) : canvas.imageView.frame
        let requiredHeight = ceil(max(mediaFrame.maxY, canvas.descLabel.frame.maxY + 26) + 10)
        updateHeight(requiredHeight)
        canvas.frame = bounds

        addSubview(canvas)
        configureIndicators(on: canvas, isVideo: isVideo)
        ad.registerContainer(canvas, withClickableViews: [canvas])
    }

    private func updateHeight(_ height: CGFloat) {
        guard contentHeight != height else { return }
        contentHeight = height
        invalidateIntrinsicContentSize()
        if translatesAutoresizingMaskIntoConstraints {
            frame.size.height = height
        }
        onHeightChange?(height)
    }

    private func configureIndicators(on canvas: BUMCanvasView, isVideo: Bool) {
        adTag?.removeFromSuperview()
        detailTag?.removeFromSuperview()
        closeButton?.removeFromSuperview()

        let adTag = UIImageView(image: UIImage(named: "ad_tag"))
        let detailTag = UIImageView(image: UIImage(named: "ad_detail_tag"))
        let actionButton = canvas.callToActionBtn
        actionButton.removeFromSuperview()
        actionButton.setTitle(nil, for: .normal)
        actionButton.setImage(nil, for: .normal)
        actionButton.backgroundColor = .clear
        let closeButton = UIButton(type: .custom)
        closeButton.setImage(UIImage(named: "ad_close"), for: .normal)
        closeButton.addTarget(self, action: #selector(closeAd), for: .touchUpInside)
        let indicators: [UIView] = [adTag, actionButton]
        indicators.forEach {
            $0.translatesAutoresizingMaskIntoConstraints = false
            canvas.addSubview($0)
        }
        detailTag.translatesAutoresizingMaskIntoConstraints = false
        detailTag.isUserInteractionEnabled = false
        actionButton.addSubview(detailTag)
        closeButton.translatesAutoresizingMaskIntoConstraints = false
        addSubview(closeButton)

        let candidateMedia = isVideo ? canvas.mediaView : canvas.imageView
        let media = candidateMedia.flatMap { $0.isDescendant(of: canvas) ? $0 : nil } ?? canvas
        NSLayoutConstraint.activate([
            adTag.leadingAnchor.constraint(equalTo: media.leadingAnchor),
            adTag.bottomAnchor.constraint(equalTo: media.bottomAnchor),
            adTag.widthAnchor.constraint(equalToConstant: 42),
            adTag.heightAnchor.constraint(equalToConstant: 16),
            actionButton.trailingAnchor.constraint(equalTo: canvas.trailingAnchor, constant: -10),
            actionButton.bottomAnchor.constraint(equalTo: canvas.bottomAnchor, constant: -10),
            actionButton.widthAnchor.constraint(equalToConstant: 52),
            actionButton.heightAnchor.constraint(equalToConstant: 18),
            detailTag.leadingAnchor.constraint(equalTo: actionButton.leadingAnchor),
            detailTag.trailingAnchor.constraint(equalTo: actionButton.trailingAnchor),
            detailTag.topAnchor.constraint(equalTo: actionButton.topAnchor),
            detailTag.bottomAnchor.constraint(equalTo: actionButton.bottomAnchor),
            closeButton.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -10),
            closeButton.topAnchor.constraint(equalTo: topAnchor, constant: 10),
            closeButton.widthAnchor.constraint(equalToConstant: 20),
            closeButton.heightAnchor.constraint(equalToConstant: 20)
        ])
        self.adTag = adTag
        self.detailTag = detailTag
        self.closeButton = closeButton
        let title = canvas.titleLabel
        title.frame.size.width = max(0, min(title.frame.width, canvas.bounds.width - title.frame.minX - 40))
    }

    @objc private func closeAd() {
        onClose?()
    }

    private func isVideoAd(_ imageMode: BUFeedADMode) -> Bool {
        imageMode == .videoAdModeImage ||
        imageMode == .videoAdModePortrait ||
        imageMode == .adModeSquareVideo ||
        imageMode == .adModeCreativeVideoImage ||
        imageMode == .adModeCreativeVideoImagePortrait
    }
}
