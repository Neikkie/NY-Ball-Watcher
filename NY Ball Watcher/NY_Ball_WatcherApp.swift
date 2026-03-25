//
//  NY_Ball_WatcherApp.swift
//  NY Ball Watcher
//
//  Created by Shanique Beckford on 3/7/26.
//

import SwiftUI
import GoogleMobileAds
import AppTrackingTransparency
import AdSupport

@main
struct NY_Ball_WatcherApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
                .onReceive(NotificationCenter.default.publisher(for: UIApplication.didBecomeActiveNotification)) { _ in
                if ATTrackingManager.trackingAuthorizationStatus == .notDetermined {
                    ATTrackingManager.requestTrackingAuthorization { _ in
                        MobileAds.shared.start(completionHandler: nil)
                    }
                } else {
                    MobileAds.shared.start(completionHandler: nil)
                }
            }
        }
    }
}
