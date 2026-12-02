//
//  NavRouteViewModel.swift
//  ThirdLandscapeMap
//
//  Created by liqinghua on 1/5/26.
//

import Foundation
import AMapNaviKit

class NavRouteViewModel{
    
    var origin: LocationInformationModel
    var destination: LocationInformationModel
    weak var mapview: MAMapView?
    
    private lazy var carViewModel: NavRouteCarViewModel = {
        let viewModel = NavRouteCarViewModel(mapView: mapview, from: origin, to: destination)
        return viewModel
    }()
    
    private lazy var walkViewModel: NavRouteWalkViewModel = {
        let viewModel = NavRouteWalkViewModel(mapView: mapview, from: origin, to: destination)
        return viewModel
    }()
    
    private lazy var bikeViewModel: NavRouteBikeViewModel = {
        let viewModel = NavRouteBikeViewModel(mapView: mapview, from: origin, to: destination)
        return viewModel
    }()
    
    var currMethod: NavRouteMethod = .car
    
    init(origin: LocationInformationModel,
         destination: LocationInformationModel,
         mapView: MAMapView?) {
        self.origin = origin
        self.destination = destination
        self.mapview = mapView
    }
    
    func startRoute(method: NavRouteMethod, callback: @escaping (NavRoutePlanResult) -> Void) {
        currMethod = method
        switch method {
        case .car:
            carViewModel.startDriveNavigation(callback: callback)
        case .bike:
            bikeViewModel.startRideNavigation(callback: callback)
        case .walk:
            walkViewModel.startWalkNavigation(callback: callback)
        }
    }
    
    func updateSelectedLine(lineId: Int){
        switch currMethod {
        case .car:
            carViewModel.selectRoute(withId: lineId)
        case .bike:
            bikeViewModel.selectRoute(withId: lineId)
        case .walk:
            walkViewModel.selectRoute(withId: lineId)
        }
    }
    
    func justUpdateOriginLocation(_ location: LocationInformationModel) {
        carViewModel.updateOriginLocation(location)
        walkViewModel.updateOriginLocation(location)
        bikeViewModel.updateOriginLocation(location)
    }
    
    func justUpdateDestinationLocation(_ location: LocationInformationModel) {
        carViewModel.updateDestinationLocation(location)
        walkViewModel.updateDestinationLocation(location)
        bikeViewModel.updateDestinationLocation(location)
    }
}
