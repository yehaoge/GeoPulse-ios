// AppConfiguration.swift
// Extracted from GeoPulse.swift: lines 2561-3092
// Module: 应用入口与语言配置

import SwiftUI
#if canImport(ActivityKit)
import ActivityKit
#endif
import AudioToolbox
import AVFoundation
import UIKit
import Network
import CoreTelephony
import CoreLocation
import CoreMotion
import Compression
import Foundation
import Darwin
import CoreFoundation
import SafariServices
import MapKit
import Speech
import MessageUI
import ContactsUI
import UserNotifications

class AppDelegate: NSObject, UIApplicationDelegate { static var mask: UIInterfaceOrientationMask = .portrait; func application(_ application: UIApplication, supportedInterfaceOrientationsFor window: UIWindow?) -> UIInterfaceOrientationMask { AppDelegate.mask } }
@main
struct GeoPulseApp: App { @UIApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    init() {
        if UserDefaults.standard.object(forKey: "feature.lockScreen") == nil { UserDefaults.standard.set(true, forKey: "feature.lockScreen") }; UserDefaults.standard.set(UserDefaults.standard.bool(forKey: "feature.lockScreen"), forKey: "feature.dynamicIsland"); DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
            print("GeoPulse startup: compass")
            CM7.shared.start()
            print("GeoPulse startup: island")
            CM7.shared.pushIsland()
            print("GeoPulse startup: track")
            _ = MT7.shared
            print("GeoPulse startup: done")
        }
        NotificationCenter.default.addObserver(forName: UIApplication.willTerminateNotification, object: nil, queue: .main) { _ in
            if #available(iOS 16.2, *) { let sem = DispatchSemaphore(value: 0); Task { for a in Activity<CompassAttributes>.activities { await a.end(nil, dismissalPolicy: .immediate) }; sem.signal() }; _ = sem.wait(timeout: .now() + 2) }
        }
        let appearance = UINavigationBarAppearance()
        appearance.configureWithTransparentBackground()
        appearance.largeTitleTextAttributes = [.foregroundColor: UIColor.white]
        appearance.titleTextAttributes = [.foregroundColor: UIColor.white]
        UINavigationBar.appearance().standardAppearance = appearance
        UINavigationBar.appearance().scrollEdgeAppearance = appearance
        UINavigationBar.appearance().compactAppearance = appearance
    }
    var body: some Scene {
        WindowGroup { ContentView() }
    }
}
