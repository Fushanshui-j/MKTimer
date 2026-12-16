//  Created by Fushanshui

import UIKit
import MKTimer

@main
final class MKAppDelegate: UIResponder, UIApplicationDelegate {
    func application(_ application: UIApplication,
                     configurationForConnecting session: UISceneSession,
                     options: UIScene.ConnectionOptions) -> UISceneConfiguration {
        let configuration = UISceneConfiguration(name: nil, sessionRole: session.role)
        configuration.delegateClass = MKSceneDelegate.self
        return configuration
    }
}

final class MKSceneDelegate: UIResponder, UIWindowSceneDelegate {
    var window: UIWindow?

    func scene(_ scene: UIScene, willConnectTo session: UISceneSession,
               options connectionOptions: UIScene.ConnectionOptions) {
        guard let scene = scene as? UIWindowScene else { return }
        let window = UIWindow(windowScene: scene)
        let navigation = UINavigationController(rootViewController: MKDemoController())
        navigation.view.tintColor = .systemIndigo
        window.rootViewController = navigation
        window.makeKeyAndVisible()
        self.window = window
    }
}


/// 垂直排列演示内容，窄屏和横屏下可滚动。
@MainActor
class MKGallery: UIViewController {
    let stack = UIStackView()
    let status = UILabel()

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemGroupedBackground
        let scroll = UIScrollView()
        scroll.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(scroll)
        stack.axis = .vertical
        stack.spacing = 14
        stack.translatesAutoresizingMaskIntoConstraints = false
        scroll.addSubview(stack)
        let guide = scroll.contentLayoutGuide
        NSLayoutConstraint.activate([
            scroll.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scroll.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            scroll.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor),
            scroll.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor),
            stack.topAnchor.constraint(equalTo: guide.topAnchor, constant: 16),
            stack.leadingAnchor.constraint(equalTo: guide.leadingAnchor, constant: 20),
            stack.trailingAnchor.constraint(equalTo: guide.trailingAnchor, constant: -20),
            stack.bottomAnchor.constraint(equalTo: guide.bottomAnchor, constant: -24),
            stack.widthAnchor.constraint(equalTo: scroll.frameLayoutGuide.widthAnchor, constant: -40)
        ])
        status.textColor = .secondaryLabel
        status.font = .preferredFont(forTextStyle: .subheadline)
        status.numberOfLines = 0
    }

    func section(_ text: String) {
        let label = UILabel()
        label.text = text
        label.font = .preferredFont(forTextStyle: .headline)
        stack.addArrangedSubview(label)
    }

    func row(_ views: [UIView], equal: Bool = true) {
        let line = UIStackView(arrangedSubviews: views)
        line.spacing = 12
        line.alignment = .center
        line.distribution = equal ? .fillEqually : .fill
        stack.addArrangedSubview(line)
    }

    func action(_ title: String, _ block: @escaping () -> Void) -> UIButton {
        var config = UIButton.Configuration.tinted()
        config.title = title
        config.cornerStyle = .medium
        config.buttonSize = .large
        return UIButton(configuration: config, primaryAction: UIAction { _ in block() })
    }
}

final class MKDemoController: MKGallery {
    private var timer: MKTimer?
    private var seconds = 0
    private let display = UILabel()

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "MKTimer"
        display.font = .monospacedDigitSystemFont(ofSize: 58, weight: .semibold)
        display.textColor = .systemIndigo
        display.textAlignment = .center
        display.text = "00:00"
        display.heightAnchor.constraint(equalToConstant: 150).isActive = true
        stack.addArrangedSubview(display)
        section("重复计时  ·  每秒一次")
        row([action("开始") { [weak self] in self?.start() },
             action("暂停") { [weak self] in self?.timer?.pause(); self?.report() },
             action("继续") { [weak self] in self?.timer?.resume(); self?.report() }])
        row([action("立即触发") { [weak self] in self?.timer?.fire() },
             action("停止并清零") { [weak self] in self?.reset() }])
        section("单次计时  ·  延迟两秒")
        row([action("闭包") { [weak self] in self?.once() },
             action("Target / Action") { [weak self] in self?.once(selector: true) }])
        stack.addArrangedSubview(status)
        report()
    }

    override func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
        reset()
    }

    private func start() {
        reset()
        timer = MKTimer(timeInterval: .seconds(1), repeats: true) { [weak self] _ in
            self?.tick()
        }
        report()
    }

    private func once(selector: Bool = false) {
        reset()
        if selector {
            timer = MKTimer(timeInterval: .seconds(2), target: self,
                            selector: #selector(fired(_:)), repeats: false)
        } else {
            timer = MKTimer(fireTime: .seconds(2), timeInterval: .seconds(1), repeats: false) { [weak self] _ in
                self?.status.text = "闭包已执行一次"
            }
        }
        status.text = "等待单次触发…"
    }

    @objc private func fired(_ sender: MKTimer) {
        status.text = "Selector 已执行一次"
    }

    private func tick() {
        seconds += 1
        display.text = String(format: "%02d:%02d", seconds / 60, seconds % 60)
    }

    private func reset() {
        timer?.invalidate()
        timer = nil
        seconds = 0
        display.text = "00:00"
        report()
    }

    private func report() {
        guard let timer, timer.isValid else { status.text = "未启动"; return }
        status.text = timer.isSuspend ? "已暂停" : (timer.repeats ? "计时中" : "等待单次触发…")
    }
}
