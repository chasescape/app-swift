import SnapKit
import UIKit

/// 冷启动自定义启动页：布局与系统 `LaunchScreenV2.storyboard` 一致（全屏 `LaunchPageV2`）。
final class HGLaunchPageViewController: UIViewController {
    private let launchImageView = UIImageView()

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .white

        launchImageView.image = UIImage(named: "LaunchPageV2")
        launchImageView.contentMode = .scaleAspectFill
        launchImageView.clipsToBounds = true
        view.addSubview(launchImageView)
        launchImageView.snp.makeConstraints { make in
            make.top.bottom.equalToSuperview()
            make.leading.trailing.equalTo(view.safeAreaLayoutGuide)
        }
    }
}
