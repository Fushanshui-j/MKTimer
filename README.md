# MKTimer

基于 DispatchSourceTimer 的主队列计时器。支持 iOS 16+，使用 Swift 6.2 或更高版本的工具链。

## 运行示例

用 Xcode 打开 [示例工程](Example/MKTimerExample.xcodeproj)，选择 iPhone 模拟器或真机，按 ⌘R。工程通过相对路径引用本地包。[查看完整示例](Example/MKTimerExample.swift)。

在 SwiftUI 视图中用 @State 保存 seconds 和可选的 timer。stop() 调用 invalidate() 后清空引用并将秒数归零。自动回调在主队列执行，离开页面要停止计时器。控制器在闭包中引用自身时使用弱引用。

## Swift Package Manager

本地开发时在 Xcode 中选择 File → Add Package Dependencies → Add Local，选择本仓库根目录并勾选 `MKTimer`。使用远程版本时，添加以下依赖，并在目标的 dependencies 中添加 `.product(name: "MKTimer", package: "MKTimer")`。

```swift
.package(url: "https://github.com/Fushanshui-j/MKTimer.git", from: "1.0.0")
```

## CocoaPods

在 Podfile 的应用 target 内添加以下一行，按实际目录调整路径，再运行 `pod install` 并打开生成的 workspace。

```ruby
pod 'MKTimer', :path => '../MKTimer'
# 使用远程版本时，可将上面一行替换成下面一行
# pod 'MKTimer', :git => 'https://github.com/Fushanshui-j/MKTimer.git', :tag => '1.0.0'
```

依赖情况：仅使用系统框架。

## 使用片段

```swift
import MKTimer

Text("已计时 \(seconds) 秒").font(.title.monospacedDigit())
Button("开始或继续") {
    if let timer { timer.resume() }
    else {
        timer = MKTimer(timeInterval: .seconds(1), repeats: true) { _ in
            seconds += 1
        }
    }
}
Button("暂停") { timer?.pause() }
Button("重置") { stop() }
```

## 作者

[Fushanshui](https://github.com/Fushanshui-j)

## 许可

见 [LICENSE](LICENSE)。
