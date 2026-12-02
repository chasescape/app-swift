import UIKit
import MapKit
import CoreLocation
import SnapKit

enum JobMapSupport {
    private static let centers: [String: CLLocationCoordinate2D] = [
        "深圳": .init(latitude: 22.5431, longitude: 114.0579), "广州": .init(latitude: 23.1291, longitude: 113.2644),
        "东莞": .init(latitude: 23.0207, longitude: 113.7518), "佛山": .init(latitude: 23.0215, longitude: 113.1214),
        "惠州": .init(latitude: 23.1115, longitude: 114.4168), "上海": .init(latitude: 31.2304, longitude: 121.4737),
        "北京": .init(latitude: 39.9042, longitude: 116.4074), "杭州": .init(latitude: 30.2741, longitude: 120.1551),
        "成都": .init(latitude: 30.5728, longitude: 104.0668)
    ]
    static func coordinate(for job: Job) -> CLLocationCoordinate2D {
        let city = String(job.district.split(separator: "·").first ?? "深圳").trimmingCharacters(in: .whitespaces)
        let center = centers[city] ?? centers["深圳"]!
        let localID = job.id % 100
        let slot = localID >= 90 ? localID - 87 : max(0, localID - 1)
        let offsets = [(0.025, 0.030), (-0.018, 0.022), (0.012, -0.035), (-0.028, -0.020), (0.032, -0.012)]
        let offset = offsets[min(slot, offsets.count - 1)]
        return .init(latitude: center.latitude + offset.0, longitude: center.longitude + offset.1)
    }
    static func center(for city: String) -> CLLocationCoordinate2D { centers[city.replacingOccurrences(of: "市", with: "")] ?? centers["深圳"]! }
}

private final class JobAnnotation: NSObject, MKAnnotation {
    let job: Job; let coordinate: CLLocationCoordinate2D
    var title: String? { job.title }; var subtitle: String? { "\(job.company) · \(job.salary)" }
    init(job: Job) { self.job = job; coordinate = JobMapSupport.coordinate(for: job) }
}

final class JobMapViewController: ThemedViewController, MKMapViewDelegate, CLLocationManagerDelegate {
    private let mapView = MKMapView()
    private let locationManager = CLLocationManager()
    private let selectedAtLaunch: Job?
    private var selectedJob: Job?
    private let panel = UIView()
    private let jobTitle = UILabel.make("选择地图上的岗位", size: 18, weight: .bold, color: .nhBlack)
    private let jobInfo = UILabel.make("查看岗位地点、距离与通勤路线", size: 11, color: UIColor.nhBlack.withAlphaComponent(0.55))
    private let eta = UILabel.make("", size: 11, weight: .semibold, color: .systemIndigo)
    private let detailButton = UIButton(type: .system)
    private let routeButton = UIButton(type: .system)
    private var routeOverlay: MKPolyline?

    init(selectedJob: Job? = nil) { selectedAtLaunch = selectedJob; super.init(nibName: nil, bundle: nil); hidesBottomBarWhenPushed = true }
    required init?(coder: NSCoder) { fatalError() }

    override func viewDidLoad() {
        super.viewDidLoad(); buildUI(); configureMap(); requestLocation()
    }

    private func buildUI() {
        view.addSubview(mapView); mapView.snp.makeConstraints { $0.edges.equalToSuperview() }
        let header = UIView(); header.backgroundColor = AppTheme.current.background.withAlphaComponent(0.94); header.round(22); view.addSubview(header)
        let back = UIButton.symbol("chevron.left", tint: AppTheme.current.foreground); back.backgroundColor = AppTheme.current.surface; back.round(20); back.addTarget(self, action: #selector(close), for: .touchUpInside)
        let title = UILabel.make("岗位地图", size: 20, weight: .bold, color: AppTheme.current.foreground)
        let locate = UIButton.symbol("location.fill", tint: .nhBlack); locate.backgroundColor = .nhPurple; locate.round(20); locate.addTarget(self, action: #selector(centerUser), for: .touchUpInside)
        [back,title,locate].forEach(header.addSubview); header.snp.makeConstraints { $0.top.equalTo(view.safeAreaLayoutGuide).offset(8); $0.leading.trailing.equalToSuperview().inset(16); $0.height.equalTo(58) }; back.snp.makeConstraints { $0.leading.equalToSuperview().inset(9); $0.centerY.equalToSuperview(); $0.size.equalTo(40) }; title.snp.makeConstraints { $0.center.equalToSuperview() }; locate.snp.makeConstraints { $0.trailing.equalToSuperview().inset(9); $0.centerY.equalToSuperview(); $0.size.equalTo(40) }

        let dark = AppTheme.current == .dark
        panel.backgroundColor = dark ? .nhBlack : .white; panel.round(24); panel.layer.shadowColor = UIColor.black.cgColor; panel.layer.shadowOpacity = 0.16; panel.layer.shadowRadius = 18; panel.layer.shadowOffset = CGSize(width: 0, height: 6); view.addSubview(panel)
        jobTitle.textColor = dark ? .white : .nhBlack
        jobInfo.textColor = dark ? UIColor.white.withAlphaComponent(0.58) : UIColor.nhBlack.withAlphaComponent(0.55)
        eta.textColor = dark ? .nhBlue : .systemIndigo
        jobTitle.numberOfLines = 2; jobInfo.numberOfLines = 2
        detailButton.setTitle("岗位详情", for: .normal); detailButton.setTitleColor(dark ? .white : .nhBlack, for: .normal); detailButton.backgroundColor = dark ? UIColor.white.withAlphaComponent(0.13) : UIColor.black.withAlphaComponent(0.07); detailButton.round(14); detailButton.titleLabel?.font = .systemFont(ofSize: 13, weight: .bold); detailButton.addTarget(self, action: #selector(openDetail), for: .touchUpInside)
        routeButton.setTitle("路线导航", for: .normal); routeButton.setTitleColor(dark ? .nhBlack : .white, for: .normal); routeButton.backgroundColor = dark ? .nhPurple : .nhBlack; routeButton.round(14); routeButton.titleLabel?.font = .systemFont(ofSize: 13, weight: .bold); routeButton.addTarget(self, action: #selector(openRoute), for: .touchUpInside)
        let buttons = UIStackView(arrangedSubviews: [detailButton,routeButton]); buttons.spacing = 10; buttons.distribution = .fillEqually
        [jobTitle,jobInfo,eta,buttons].forEach(panel.addSubview); panel.snp.makeConstraints { $0.leading.trailing.equalToSuperview().inset(16); $0.bottom.equalTo(view.safeAreaLayoutGuide).inset(12); $0.height.equalTo(174) }; jobTitle.snp.makeConstraints { $0.top.leading.trailing.equalToSuperview().inset(18) }; jobInfo.snp.makeConstraints { $0.top.equalTo(jobTitle.snp.bottom).offset(6); $0.leading.trailing.equalTo(jobTitle) }; eta.snp.makeConstraints { $0.top.equalTo(jobInfo.snp.bottom).offset(6); $0.leading.equalTo(jobTitle) }; buttons.snp.makeConstraints { $0.leading.trailing.bottom.equalToSuperview().inset(12); $0.height.equalTo(46) }
        setButtons(enabled: false)
    }

    private func configureMap() {
        mapView.delegate = self; mapView.showsUserLocation = true; mapView.pointOfInterestFilter = .excludingAll
        let jobs = AppStore.shared.jobs; mapView.addAnnotations(jobs.map(JobAnnotation.init))
        let center = JobMapSupport.center(for: AppStore.shared.profile.city); mapView.setRegion(MKCoordinateRegion(center: center, latitudinalMeters: 18000, longitudinalMeters: 18000), animated: false)
        if let selectedAtLaunch, let annotation = mapView.annotations.compactMap({ $0 as? JobAnnotation }).first(where: { $0.job.id == selectedAtLaunch.id }) { mapView.selectAnnotation(annotation, animated: false); select(selectedAtLaunch); mapView.setCenter(annotation.coordinate, animated: false) }
    }

    private func requestLocation() { locationManager.delegate = self; locationManager.desiredAccuracy = kCLLocationAccuracyHundredMeters; if locationManager.authorizationStatus == .notDetermined { locationManager.requestWhenInUseAuthorization() } else if locationManager.authorizationStatus == .authorizedWhenInUse || locationManager.authorizationStatus == .authorizedAlways { locationManager.requestLocation() } }
    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) { if manager.authorizationStatus == .authorizedWhenInUse || manager.authorizationStatus == .authorizedAlways { manager.requestLocation() } }
    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) { if selectedJob != nil { calculateRoute() } }
    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {}
    func mapView(_ mapView: MKMapView, viewFor annotation: MKAnnotation) -> MKAnnotationView? { guard let jobAnnotation = annotation as? JobAnnotation else { return nil }; let id = "job"; let marker = (mapView.dequeueReusableAnnotationView(withIdentifier: id) as? MKMarkerAnnotationView) ?? MKMarkerAnnotationView(annotation: annotation, reuseIdentifier: id); marker.annotation = annotation; marker.markerTintColor = jobAnnotation.job.isPartTime ? .nhOrange : .nhPurple; marker.glyphImage = UIImage(systemName: jobAnnotation.job.isPartTime ? "clock.fill" : "briefcase.fill"); marker.canShowCallout = true; marker.titleVisibility = .adaptive; marker.subtitleVisibility = .adaptive; marker.displayPriority = jobAnnotation.job.id == selectedAtLaunch?.id ? .required : .defaultHigh; return marker }
    func mapView(_ mapView: MKMapView, didSelect view: MKAnnotationView) { guard let annotation = view.annotation as? JobAnnotation else { return }; select(annotation.job) }
    private func select(_ job: Job) { selectedJob = job; jobTitle.text = job.title; jobInfo.text = "\(job.company) · \(job.district) · \(job.salary)"; eta.text = "正在规划驾车路线…"; setButtons(enabled: true); calculateRoute() }
    private func calculateRoute() {
        guard let job = selectedJob else { return }
        let sourceLocation = locationManager.location ?? CLLocation(latitude: JobMapSupport.center(for: AppStore.shared.profile.city).latitude, longitude: JobMapSupport.center(for: AppStore.shared.profile.city).longitude)
        let destinationCoordinate = JobMapSupport.coordinate(for: job)
        let destinationLocation = CLLocation(latitude: destinationCoordinate.latitude, longitude: destinationCoordinate.longitude)
        let request = MKDirections.Request(); request.source = MKMapItem(location: sourceLocation, address: nil); request.destination = MKMapItem(location: destinationLocation, address: nil); request.transportType = .automobile; request.requestsAlternateRoutes = false
        MKDirections(request: request).calculate { [weak self] response, _ in
            guard let self, let route = response?.routes.first else { self?.eta.text = "暂时无法生成路线，可跳转苹果地图查看"; return }
            if let old = self.routeOverlay { self.mapView.removeOverlay(old) }
            self.routeOverlay = route.polyline; self.mapView.addOverlay(route.polyline, level: .aboveRoads)
            let km = route.distance / 1000
            let prefix = self.locationManager.location == nil ? "从城市中心预览 · " : ""
            self.eta.text = String(format: "%@%.1f km · 驾车约 %d 分钟", prefix, km, Int(route.expectedTravelTime / 60))
            self.mapView.setVisibleMapRect(route.polyline.boundingMapRect, edgePadding: UIEdgeInsets(top: 105, left: 45, bottom: 225, right: 45), animated: true)
        }
    }
    func mapView(_ mapView: MKMapView, rendererFor overlay: MKOverlay) -> MKOverlayRenderer { guard let line = overlay as? MKPolyline else { return MKOverlayRenderer(overlay: overlay) }; let renderer = MKPolylineRenderer(polyline: line); renderer.strokeColor = .systemBlue; renderer.lineWidth = 6; renderer.lineCap = .round; renderer.lineJoin = .round; return renderer }
    private func setButtons(enabled: Bool) { detailButton.isEnabled = enabled; routeButton.isEnabled = enabled; detailButton.alpha = enabled ? 1 : 0.4; routeButton.alpha = enabled ? 1 : 0.4 }
    @objc private func centerUser() { guard let coordinate = mapView.userLocation.location?.coordinate else { requestLocation(); return }; mapView.setRegion(MKCoordinateRegion(center: coordinate, latitudinalMeters: 6000, longitudinalMeters: 6000), animated: true) }
    @objc private func openDetail() { guard let selectedJob else { return }; navigationController?.pushViewController(JobDetailViewController(job: selectedJob), animated: true) }
    @objc private func openRoute() { guard let job = selectedJob else { return }; let coordinate = JobMapSupport.coordinate(for: job); let destination = MKMapItem(location: CLLocation(latitude: coordinate.latitude, longitude: coordinate.longitude), address: nil); destination.name = job.company; let alert = UIAlertController(title: "选择出行方式", message: job.district, preferredStyle: .actionSheet); [("驾车", MKLaunchOptionsDirectionsModeDriving),("步行", MKLaunchOptionsDirectionsModeWalking),("公共交通", MKLaunchOptionsDirectionsModeTransit)].forEach { title, mode in alert.addAction(UIAlertAction(title: title, style: .default) { _ in destination.openInMaps(launchOptions: [MKLaunchOptionsDirectionsModeKey: mode]) }) }; alert.addAction(UIAlertAction(title: "取消", style: .cancel)); present(alert, animated: true) }
    @objc private func close() { navigationController?.popViewController(animated: true) }
}
