import SwiftUI

@main
struct ShiftTrackerApp: App {
    @StateObject private var shiftStore: ShiftStore
    @StateObject private var dutyStore: DutyStore
    @StateObject private var galleryStore = GalleryStore()

    init() {
        let shiftStore = ShiftStore()
        _shiftStore = StateObject(wrappedValue: shiftStore)
        _dutyStore = StateObject(wrappedValue: DutyStore(shiftStore: shiftStore))
        NotificationManager.requestAuthorizationIfNeeded()
    }

    var body: some Scene {
        WindowGroup {
            SplashView()
                .environmentObject(shiftStore)
                .environmentObject(dutyStore)
                .environmentObject(galleryStore)
        }
    }
}
