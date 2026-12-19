//
//  MKTimer.swift
//
//
//  Created by Fushanshui on 2023/3/27.
//

import UIKit

public typealias MKTimeInterval = DispatchTimeInterval

public class MKTimer: NSObject {
    // MARK: - Properties
    public private(set) var repeats: Bool
    public private(set) var timeInterval: MKTimeInterval
    private let lock = NSLock()
    private var valid = true
    private var paused = false
    public var isValid: Bool { lock.withLock { valid } }
    public var isSuspend: Bool { lock.withLock { paused } }
    private weak var target: AnyObject?
    private var selector: Selector?
    private var block: ((MKTimer) -> Void)?
    private var sourceTimer: DispatchSourceTimer?

    // MARK: - inits
    public init(fireTime startAfter: MKTimeInterval,
                timeInterval interval: MKTimeInterval,
                target aTarget: AnyObject,
                selector aSelector: Selector,
                repeats yesOrNo: Bool) {
        self.repeats = yesOrNo
        self.timeInterval = interval
        super.init()
        self.target = aTarget
        self.selector = aSelector
        self.initSourceTimer(fireTime: startAfter, timeInterval: interval)
    }

    public init(fireTime startAfter: MKTimeInterval,
                timeInterval interval: MKTimeInterval,
                repeats yesOrNo: Bool,
                block: @escaping (MKTimer) -> Void) {
        self.repeats = yesOrNo
        self.timeInterval = interval
        super.init()
        self.block = block
        self.initSourceTimer(fireTime: startAfter, timeInterval: interval)
    }

    private func initSourceTimer(fireTime startAfter: MKTimeInterval,
                                 timeInterval interval: MKTimeInterval) {
        if repeats {
            switch interval {
            case .seconds(let value), .milliseconds(let value), .microseconds(let value), .nanoseconds(let value):
                guard value > 0 else {
                    // 无效的重复间隔不能让主队列持续空转。
                    invalidate()
                    return
                }
            case .never: break
            @unknown default: break
            }
        }
        let timer = DispatchSource.makeTimerSource(queue: .main)
        let initial = DispatchTime.now() + startAfter
        if repeats {
            timer.schedule(deadline: initial, repeating: interval)
        } else {
            timer.schedule(deadline: initial)
        }
        timer.setEventHandler(handler: { [weak self] in
            guard let `self` = self else { return }
            self.fire(automatic: true)
        })
        self.sourceTimer = timer
        timer.resume()
    }

    // MARK: - invalidate、fire
    // 调用者持锁。挂起的 DispatchSource 释放前必须平衡 suspend。
    private func invalidateLocked() {
        guard valid else { return }
        valid = false
        if paused { sourceTimer?.resume() }
        paused = false
        sourceTimer?.cancel()
        sourceTimer = nil
        target = nil
        block = nil
    }

    public func invalidate() {
        // 在解锁后释放回调捕获的对象，避免其 deinit 重入同一把锁。
        let retained = lock.withLock {
            let callback = block
            invalidateLocked()
            return callback
        }
        withExtendedLifetime(retained) {}
    }

    /// 在主执行器上同步触发一次，与自动计时使用相同的 UI 执行环境。
    @MainActor public func fire() {
        fire(automatic: false)
    }

    private func fire(automatic: Bool) {
        lock.lock()
        guard valid, !automatic || !paused else {
            lock.unlock()
            return
        }
        let receiver = target
        let action = selector
        let callback = block
        // 先消费单次事件，再在锁外执行用户代码，防止回调重入。
        if !repeats || (receiver == nil && callback == nil) {
            invalidateLocked()
        }
        lock.unlock()

        if let receiver, let action {
            guard receiver.responds(to: action) else {
                invalidate()
                return
            }
            _ = receiver.perform(action, with: self)
        } else {
            callback?(self)
        }
    }

    public func pause() {
        lock.withLock {
            guard valid, !paused else { return }
            sourceTimer?.suspend()
            paused = true
        }
    }

    public func resume() {
        lock.withLock {
            guard valid, paused else { return }
            sourceTimer?.resume()
            paused = false
        }
    }

    deinit {
        self.invalidate()
    }
}

// MARK: - convenience inits
extension MKTimer {
    public convenience init(timeInterval interval: MKTimeInterval,
                            target aTarget: AnyObject,
                            selector aSelector: Selector,
                            repeats yesOrNo: Bool) {
        self.init(fireTime: interval,
                  timeInterval: interval,
                  target: aTarget,
                  selector: aSelector,
                  repeats: yesOrNo)
    }

    public convenience init(timeInterval interval: MKTimeInterval,
                            repeats yesOrNo: Bool,
                            block: @escaping (MKTimer) -> Void) {
        self.init(fireTime: interval,
                  timeInterval: interval,
                  repeats: yesOrNo,
                  block: block)
    }
}
