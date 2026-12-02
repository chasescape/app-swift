//
//  VideoView.swift
//  ThirdLandscapeMap
//
//  Created by zzhxmiles on 2026/1/9.
//

import UIKit
import AVFoundation
import SnapKit

class VideoView: UIView {
    
    //定义播放器组件
    var player: AVPlayer?

    private var playerLayer: AVPlayerLayer?
    
    //记录当前的通知监听者，方便精准移除
    private var playerItemContext = 0
    private var currentItem: AVPlayerItem?
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        backgroundColor = .white
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        playerLayer?.frame = self.bounds
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func configure(url: URL) {
        //清理
        stopAndClear()
        
        //初始化Player和Item
        let playerItem = AVPlayerItem(url: url)
        self.currentItem = playerItem
        
        //初始化播放器
        player = AVPlayer(playerItem: playerItem)
        
        //初始化Layer并添加到视图层级
        playerLayer = AVPlayerLayer(player: player)
        
        //视频填充模式
        // .resizeAspectFill: 铺满全屏，可能会裁切
        // .resizeAspect: 保持比例显示全貌，可能有黑边
        playerLayer?.videoGravity = .resizeAspectFill
        
        if let layer = playerLayer {
            self.layer.addSublayer(layer)
            layer.frame = self.bounds
        }
        
        //静音
        player?.isMuted = true
        
        //循环播放
        NotificationCenter.default.addObserver(self, selector: #selector(playerItemDidReachEnd), name: .AVPlayerItemDidPlayToEndTime, object: playerItem)
    }
    
    @objc private func playerItemDidReachEnd(notification: Notification) {
        //确保是当前正在播放的item
        guard (notification.object as? AVPlayerItem) == currentItem else { return }
        player?.seek(to: .zero)
        player?.play()
    }
    
    func play() {
        player?.play()
    }
    
    func pause() {
        player?.pause()
    }
    
    func stopAndClear() {
        player?.pause()
        NotificationCenter.default.removeObserver(self)
        playerLayer?.removeFromSuperlayer()
        player = nil
        playerLayer = nil
        currentItem = nil
    }
    
    deinit {
        NotificationCenter.default.removeObserver(self)
    }
}
