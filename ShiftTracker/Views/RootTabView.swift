import SwiftUI
import UIKit

struct RootTabView: View {
    init() {
        let appearance = UITabBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = UIColor(Theme.cream)
        UITabBar.appearance().standardAppearance = appearance
        UITabBar.appearance().scrollEdgeAppearance = appearance
    }

    var body: some View {
        TabView {
            CalendarView()
                .tabItem { Label("Calendar", systemImage: "calendar") }

            SummaryView()
                .tabItem { Label("Summary", systemImage: "chart.pie.fill") }

            GalleryView()
                .tabItem { Label("Gallery", systemImage: "photo.on.rectangle.angled") }
        }
        .tint(Theme.blushDeep)
    }
}
