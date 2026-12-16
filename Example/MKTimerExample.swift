//  MKTimerExample.swift
//  Created by Fushanshui

import SwiftUI
import UIKit
import MKTimer

@main
struct MKTimerExample: App {
    var body: some Scene {
        WindowGroup { MKDemoView() }
    }
}

struct MKDemoView: View {
    @State private var timer: MKTimer?
    @State private var seconds = 0
    private func stop() { timer?.invalidate(); timer = nil; seconds = 0 }
    var body: some View {
        VStack(spacing: 20) {
            Text("MKTimer").font(.headline)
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
        }
        .onDisappear { stop() }
    }
}
