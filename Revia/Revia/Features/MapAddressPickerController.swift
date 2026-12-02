import UIKit
import SnapKit
import MapKit
import CoreLocation

/// Only returns a draft address. Saving remains the address editor's responsibility.
final class MapAddressPickerController: UIViewController, CLLocationManagerDelegate, UISearchBarDelegate, UITableViewDataSource, UITableViewDelegate {
    private let onSelect: (String, String) -> Void
    private let map = MKMapView()
    private let searchBar = UISearchBar()
    private let table = UITableView(frame: .zero, style: .plain)
    private let status = UILabel()
    private let locationManager = CLLocationManager()
    private let geocoder = CLGeocoder()
    private var search: MKLocalSearch?
    private var results: [MKMapItem] = []
    private var selectedAddress: (region: String, detail: String)?
    private var requestID = UUID()
    private var wantsLocation = false
    private var locationTimeout: Timer?
    private var confirm: ActionButton!
    private var locate: ActionButton!

    init(onSelect: @escaping (String, String) -> Void) {
        self.onSelect = onSelect
        super.init(nibName: nil, bundle: nil)
        title = "选择地址"
    }
    required init?(coder: NSCoder) { fatalError() }
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = Palette.background
        let a = UIAdapter(size: view.window?.bounds.size ?? UIScreen.main.bounds.size)
        searchBar.placeholder = "搜索小区、街道或写字楼"
        searchBar.searchBarStyle = .minimal
        searchBar.tintColor = Palette.brand
        searchBar.delegate = self
        searchBar.searchTextField.autocorrectionType = .no
        view.addSubview(searchBar)
        searchBar.snp.makeConstraints { $0.top.equalTo(view.safeAreaLayoutGuide); $0.leading.trailing.equalToSuperview().inset(a.w(12)) }
        let footer = UIView(); footer.backgroundColor = .white; view.addSubview(footer)
        footer.snp.makeConstraints { $0.leading.trailing.bottom.equalToSuperview() }
        status.font = a.font(13); status.textColor = Palette.secondary; status.numberOfLines = 2
        status.text = "搜索地点，或轻点地图选择位置"
        confirm = primary("使用此地址", a) { [weak self] in
            guard let self = self, let address = self.selectedAddress else { return }
            self.onSelect(address.region, address.detail)
            self.navigationController?.popViewController(animated: true)
        }
        setConfirmEnabled(false)
        let contents = column([status, confirm], spacing: a.h(14)); footer.addSubview(contents)
        contents.snp.makeConstraints { $0.top.equalToSuperview().offset(a.h(18)); $0.leading.trailing.equalToSuperview().inset(a.w(20)); $0.bottom.equalTo(view.safeAreaLayoutGuide).offset(-a.h(12)) }
        view.addSubview(map)
        map.snp.makeConstraints { $0.top.equalTo(searchBar.snp.bottom).offset(8); $0.leading.trailing.equalToSuperview(); $0.bottom.equalTo(footer.snp.top) }
        // An overview is not a user location and never triggers a permission request.
        map.setRegion(MKCoordinateRegion(center: CLLocationCoordinate2D(latitude: 35, longitude: 105), span: MKCoordinateSpan(latitudeDelta: 40, longitudeDelta: 50)), animated: false)
        map.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(tapMap(_:))))
        locate = ActionButton("定位当前位置", symbol: "location.fill") { [weak self] in self?.requestCurrentLocation() }
        locate.backgroundColor = .white; locate.layer.cornerRadius = a.s(16); locate.tintColor = Palette.brand
        locate.setTitleColor(Palette.pressed, for: .normal); locate.titleLabel?.font = a.font(13, .medium)
        locate.contentEdgeInsets = UIEdgeInsets(top: 12, left: 16, bottom: 12, right: 16)
        view.addSubview(locate)
        locate.snp.makeConstraints { $0.trailing.equalToSuperview().inset(a.w(16)); $0.bottom.equalTo(map).inset(a.h(16)); $0.height.greaterThanOrEqualTo(44) }
        table.dataSource = self; table.delegate = self; table.keyboardDismissMode = .onDrag
        table.backgroundColor = .white; table.isHidden = true; table.tableFooterView = UIView()
        view.addSubview(table)
        table.snp.makeConstraints { $0.edges.equalTo(map) }
        locationManager.delegate = self
        locationManager.desiredAccuracy = kCLLocationAccuracyHundredMeters
    }
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        view.endEditing(true); search?.cancel(); geocoder.cancelGeocode()
        requestID = UUID(); locationManager.stopUpdatingLocation(); wantsLocation = false
        locationTimeout?.invalidate()
    }
    private func setConfirmEnabled(_ enabled: Bool) {
        confirm.isEnabled = enabled; confirm.alpha = enabled ? 1 : 0.45
    }
    private func invalidateSelection() {
        search?.cancel(); geocoder.cancelGeocode(); requestID = UUID()
        selectedAddress = nil; setConfirmEnabled(false)
    }
    func searchBar(_ searchBar: UISearchBar, textDidChange searchText: String) {
        finishLocation(); invalidateSelection(); results = []; table.reloadData(); table.isHidden = true
        status.text = "输入地点后，点击键盘搜索"
    }
    func searchBarSearchButtonClicked(_ searchBar: UISearchBar) {
        let query = (searchBar.text ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        guard !query.isEmpty else { return }
        view.endEditing(true); finishLocation(); invalidateSelection(); status.text = "正在搜索…"
        let token = requestID
        let request = MKLocalSearch.Request(); request.naturalLanguageQuery = query
        request.region = map.region
        let operation = MKLocalSearch(request: request); search = operation
        operation.start { [weak self] response, error in
            guard let self = self, self.requestID == token else { return }
            self.results = response?.mapItems ?? []
            self.table.reloadData(); self.table.isHidden = self.results.isEmpty
            self.status.text = error != nil ? "搜索失败，请检查网络后重试" : self.results.isEmpty ? "没有找到地点，换个关键词试试" : "选择一个搜索结果"
        }
    }
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int { results.count }
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = UITableViewCell(style: .subtitle, reuseIdentifier: nil)
        let item = results[indexPath.row]
        cell.textLabel?.text = item.name
        cell.textLabel?.textColor = Palette.ink
        cell.detailTextLabel?.text = item.placemark.title
        cell.detailTextLabel?.textColor = Palette.secondary
        cell.detailTextLabel?.numberOfLines = 2
        cell.accessoryType = .disclosureIndicator
        return cell
    }
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let item = results[indexPath.row]
        finishLocation()
        table.isHidden = true
        invalidateSelection()
        showPin(item.placemark.coordinate)
        apply(item.placemark, name: item.name)
    }
    @objc private func tapMap(_ gesture: UITapGestureRecognizer) {
        view.endEditing(true); finishLocation()
        resolve(map.convert(gesture.location(in: map), toCoordinateFrom: map))
    }
    private func showPin(_ coordinate: CLLocationCoordinate2D) {
        map.removeAnnotations(map.annotations.filter { !($0 is MKUserLocation) })
        let pin = MKPointAnnotation(); pin.coordinate = coordinate; map.addAnnotation(pin)
        map.setRegion(MKCoordinateRegion(center: coordinate, latitudinalMeters: 1200, longitudinalMeters: 1200), animated: true)
    }
    private func resolve(_ coordinate: CLLocationCoordinate2D) {
        invalidateSelection(); table.isHidden = true; showPin(coordinate)
        status.text = "正在获取地址…"
        let token = requestID
        geocoder.reverseGeocodeLocation(CLLocation(latitude: coordinate.latitude, longitude: coordinate.longitude), preferredLocale: Locale(identifier: "zh_CN")) { [weak self] places, error in
            guard let self = self, self.requestID == token else { return }
            guard error == nil, let place = places?.first else {
                self.status.text = "无法获取地址，请重试或搜索地点"; return
            }
            self.apply(place, name: place.name)
        }
    }
    private func apply(_ place: CLPlacemark, name: String?) {
        var components: [String] = []
        for value in [place.administrativeArea, place.locality ?? place.subAdministrativeArea, place.subLocality].compactMap({ $0 }) where !value.isEmpty {
            if !components.contains(value) { components.append(value) }
        }
        let region = components.joined(separator: " ")
        let street = [place.thoroughfare, place.subThoroughfare].compactMap { $0 }.joined()
        var detail = street
        if let name = name, !name.isEmpty, !region.contains(name), !street.contains(name) { detail += (detail.isEmpty ? "" : " ") + name }
        guard !region.isEmpty else {
            status.text = "此位置暂无地区信息，请选择附近地点或返回手动填写"; return
        }
        selectedAddress = (region, detail)
        status.text = [region, detail].filter { !$0.isEmpty }.joined(separator: "\n")
        setConfirmEnabled(true)
    }
    private func requestCurrentLocation() {
        view.endEditing(true)
        wantsLocation = true
        switch locationManager.authorizationStatus {
        case .notDetermined: locationManager.requestWhenInUseAuthorization()
        case .authorizedWhenInUse, .authorizedAlways: startLocation()
        case .denied, .restricted:
            wantsLocation = false
            let alert = UIAlertController(title: "未开启定位权限", message: "可在设置中开启，或继续搜索地点、手动填写地址。", preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "取消", style: .cancel))
            if locationManager.authorizationStatus == .denied {
                alert.addAction(UIAlertAction(title: "去设置", style: .default) { _ in
                    if let url = URL(string: UIApplication.openSettingsURLString) { UIApplication.shared.open(url) }
                })
            }
            present(alert, animated: true)
        @unknown default: wantsLocation = false
        }
    }
    private func startLocation() {
        guard wantsLocation else { return }
        locate.isEnabled = false; locate.setTitle("正在定位…", for: .normal)
        locationManager.requestLocation()
        locationTimeout?.invalidate()
        locationTimeout = Timer.scheduledTimer(withTimeInterval: 15, repeats: false) { [weak self] _ in
            self?.finishLocation(); self?.status.text = "定位超时，可重试或搜索地点"
        }
    }
    private func finishLocation() {
        wantsLocation = false; locationTimeout?.invalidate(); locationTimeout = nil
        locate.isEnabled = true; locate.setTitle("定位当前位置", for: .normal)
        locationManager.stopUpdatingLocation()
    }
    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        guard wantsLocation else { return }
        switch manager.authorizationStatus {
        case .authorizedAlways, .authorizedWhenInUse: startLocation()
        case .denied, .restricted: finishLocation(); status.text = "定位未授权，仍可搜索地点或返回手动填写"
        default: break
        }
    }
    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard wantsLocation, let location = locations.last, location.horizontalAccuracy >= 0 else { return }
        finishLocation(); resolve(location.coordinate)
    }
    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        guard wantsLocation else { return }
        finishLocation(); status.text = "暂时无法定位，可重试或搜索地点"
    }
}
