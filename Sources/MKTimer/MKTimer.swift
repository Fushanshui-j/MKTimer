//
//  MKTimer.swift
//
//
//  Created by Fushanshui on 2023/3/27.
//

import UIKit

public typealias MKTimeInterval = DispatchTimeInterval

public class MKTimer: NSObject {
    // MARK: - Propertys
    public private(set) var repeats: Bool
    public private(set) var timeInterval: MKTimeInterval
    /// Timer 是否有效
    public private(set) var isValid: Bool
    /// Timer 是否处于挂起（暂停）状态
    public private(set) var isSuspend: Bool = false
    private weak var target: AnyObject?
    private var selector: Selector?
    private var block: ((MKTimer) -> Void)?
    private var sourceTimer: DispatchSourceTimer?
    private var lock: DispatchSemaphore

    // MARK: - inits
    public init(fireTime startAfter: MKTimeInterval,
                timeInterval interval: MKTimeInterval,
                target aTarget: AnyObject,
                selector aSelector: Selector,
                repeats yesOrNo: Bool) {
        self.repeats = yesOrNo
        self.timeInterval = interval
        self.isValid = true
        self.lock = DispatchSemaphore(value: 1)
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
        self.isValid = true
        self.lock = DispatchSemaphore(value: 1)
        super.init()
        self.block = block
        self.initSourceTimer(fireTime: startAfter, timeInterval: interval)
    }

    private func initSourceTimer(fireTime startAfter: MKTimeInterval,
                                 timeInterval interval: MKTimeInterval) {
        let timer = DispatchSource.makeTimerSource(queue: DispatchQueue.main)
        let initial = DispatchTime.now() + startAfter
        timer.schedule(deadline: initial, repeating: interval, leeway: .nanoseconds(0))
        timer.setEventHandler(handler: { [weak self] in
            guard let `self` = self else { return }
            self.fire()
        })
        timer.resume()
        self.sourceTimer = timer
    }

    // MARK: - invalidate、fire
    public func invalidate() {
        self.lock.wait()
        if self.isValid {
            if self.isSuspend == true {
                self.sourceTimer?.resume()
                self.isSuspend = false
            }
            self.sourceTimer?.cancel()
            self.sourceTimer = nil
            self.target = nil
            self.block = nil
            self.isValid = false
        }
        self.lock.signal()
    }

    public func fire() {
        if !self.isValid { return }

        self.lock.wait()
        if let target = self.target {
            self.lock.signal()
            _ = target.perform(self.selector, with: self)
            if !self.repeats {
                self.invalidate()
            }
        } else if let block = self.block {
            self.lock.signal()
            block(self)
            if !self.repeats {
                self.invalidate()
            }
        } else {
            self.lock.signal()
            self.invalidate()
        }
    }

    public func pause() {
        self.lock.wait()
        if self.isSuspend == false {
            self.sourceTimer?.suspend()
            self.isSuspend = true
        }
        self.lock.signal()
    }

    public func resume() {
        self.lock.wait()
        if self.isSuspend == true {
            self.sourceTimer?.resume()
            self.isSuspend = false
        }
        self.lock.signal()
    }

    // MARK: - deinit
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
