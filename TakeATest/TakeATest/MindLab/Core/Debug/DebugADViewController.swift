//
//  DebugADViewController.swift
//  MindLab
//
//  Created by kkkkkramel on 2026/11/3.
//

import UIKit

class DebugADViewController: UIViewController {
    
    private var coldSplashLoader:PAGMLoader?
    
    private var feedView:PACustomInfoflowView?

    override func viewDidLoad() {
        super.viewDidLoad()

        view.backgroundColor = .white
        loadAD()
        
    }
    
    private func loadAD(){
        
        feedView = PACustomInfoflowView(frame: .init(x: 10, y: 30, width: UIScreen.main.bounds.width - 20, height: 200))
        view.addSubview(feedView!)
        
        let loader = PAGMLoader(placementID: PAConfiguration.GMAdCode.infoflow_middle_main.code,adType: .feed, presentingController: self,feedContainer:feedView!)
        
        coldSplashLoader = loader
        
        loader.onLoadSuccess = { [weak self] loader in
            loader?.showAd()
        }
        loader.onLoadError = { [weak self] _, _ in
            
        }
        loader.onShowError = { [weak self] _ in
            
        }
        loader.onComplete = { [weak self] _ in
            
        }
        loader.loadAd()
    }
    

   

}
