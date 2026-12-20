# MKTimer

基于 DispatchSourceTimer 的主队列计时器。支持 iOS 16+，使用 Swift 6.2 或更高版本的工具链。

[集成](#集成) · [快速开始](#快速开始) · [公开接口](#公开接口) · [运行示例](#运行示例) · [常见问题](#常见问题)

## 集成

### Swift Package Manager

在 Xcode 的 Add Package Dependencies 中输入 `https://github.com/Fushanshui-j/MKTimer.git`，选择分支 `master`，将 `MKTimer` 添加到 App Target。手写 Package.swift 时，分别加入以下两项。

```swift
// Package.dependencies
.package(url: "https://github.com/Fushanshui-j/MKTimer.git", branch: "master")

// target.dependencies
.product(name: "MKTimer", package: "MKTimer")
```

### CocoaPods

```ruby
pod 'MKTimer', :git => 'https://github.com/Fushanshui-j/MKTimer.git', :branch => 'master'
```

执行 `pod install` 后打开工作区。两种方式任选其一。

## 快速开始

把下面这段放进页面里就能看到效果。完整交互见 [示例源码](Example/MKTimer/MKTimerExample.swift)。

```swift
import UIKit
import MKTimer

// 以下属性和方法放进 UIViewController 子类
private var timer: MKTimer?
private var count = 0

private func tick() {
    count += 1
    title = "已触发 \(count) 次"
}

override func viewDidAppear(_ animated: Bool) {
    super.viewDidAppear(animated)
    start()
}

override func viewDidDisappear(_ animated: Bool) {
    super.viewDidDisappear(animated)
    timer?.invalidate()
    timer = nil
}

func start() {
    timer?.invalidate()
    timer = MKTimer(timeInterval: .seconds(1), repeats: true) { [weak self] _ in
        self?.tick()
    }
}
```

## 公开接口

### 跟着示例验证计时行为

| 操作 | 观察结果 | 对应代码 |
| --- | --- | --- |
| 点「开始」，等两次自动回调 | 计数依次变为 00:01、00:02 | `start()` 创建重复计时器 |
| 点「暂停」，等两秒，再点「继续」 | 暂停期间数字保持不变，恢复后继续累加 | `pause()`、`resume()` |
| 计时中点「立即触发」 | 不必等下一个周期就会多计一次 | `fire()` |
| 点「停止并清零」 | 显示 00:00，再点「开始」会创建新实例 | `reset()` |
| 分别点「闭包」和「Selector」，每次等两秒 | 两种方式各显示一次完成提示 | `once(selector:)` |

**实际场景**　轮播图适合重复计时，延迟关闭提示适合单次计时。验证码倒计时建议保存截止时间，每次回调重新计算剩余秒数。可以用「立即触发」验证为什么回调次数不能代表实际经过的秒数。

### UIKit 用法

在控制器中强引用计时器，回调中弱引用控制器。自动触发在主队列执行。手动触发的 `fire()` 标注了 `@MainActor`，可在主执行器上直接调用 `timer.fire()`。从其他执行器发起操作时，请通过主执行器隔离的控制器或 ViewModel 调用，避免跨执行器传递计时器实例。示例中的数字记录触发次数，不用它精确推算应用进入后台后的时间。

```swift
import UIKit
import MKTimer

// 以下属性和方法放进 UIViewController 子类
private var timer: MKTimer?
private var count = 0

private func tick() {
    count += 1
    title = "已触发 \(count) 次"
}

override func viewDidAppear(_ animated: Bool) {
    super.viewDidAppear(animated)
    start()
}

override func viewDidDisappear(_ animated: Bool) {
    super.viewDidDisappear(animated)
    timer?.invalidate()
    timer = nil
}

func start() {
    timer?.invalidate()
    timer = MKTimer(timeInterval: .seconds(1), repeats: true) { [weak self] _ in
        self?.tick()
    }
}
```

需要分别指定首次触发延迟和重复间隔时，用 `init(fireTime:timeInterval:repeats:block:)`。也可使用 Target / Action。

```swift
timer = MKTimer(timeInterval: .seconds(2), target: self,
                selector: #selector(fired(_:)), repeats: false)

@objc private func fired(_ sender: MKTimer) {
    print("执行一次")
}
```

| 操作 | 用途 |
|---|---|
| `pause()` / `resume()` | 暂停、继续自动触发 |
| `fire()` | 在主执行器上同步执行回调。单次计时器执行后失效 |
| `invalidate()` | 停止并清除回调，下次启动需创建新实例 |
| `isValid` / `isSuspend` | 查询有效性、暂停状态 |

示例在页面离开时停止计时。

## 运行示例

克隆仓库后，在 Xcode 打开 [MKTimerExample.xcodeproj](Example/MKTimerExample.xcodeproj)，选择 iPhone 模拟器或真机，按 ⌘R。示例工程已配置好组件依赖，可在 [示例源码](Example/MKTimer/MKTimer/MKTimerExample.swift) 中查看完整实现。

UIKit 演示重复计时、暂停与恢复、手动触发、重置、延时执行和 Selector 回调。

<img src="Docs/MKTimer1.jpg" width="275" alt="MKTimer 示例">

CocoaPods 示例打开 `Example/MKTimer.xcworkspace`。Swift Package Manager 示例打开 `Example/MKTimerExample.xcodeproj`。

## 常见问题

示例默认使用本地路径集成。改到业务工程时，按上面的集成方式选择 Swift Package Manager 或 CocoaPods，两种方式不要同时引入同一组件。

## 作者与许可

[Fushanshui](https://github.com/Fushanshui-j) · [LICENSE](LICENSE)
