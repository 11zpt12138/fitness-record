import SwiftUI

struct ContentView: View {
    @EnvironmentObject var data: DataStore
    @EnvironmentObject var purchase: StoreManager

    @State private var tab = DataStore.isDemoLaunch ? 1 : 0
    @State private var showPaywall = false

    var body: some View {
        TabView(selection: $tab) {
            TodayView(tab: $tab, showPaywall: $showPaywall)
                .tabItem {
                    Label("今日", systemImage: "calendar")
                }
                .tag(0)

            TrainingView()
                .tabItem {
                    Label("训练中", systemImage: "dumbbell.fill")
                }
                .tag(1)

            HistoryView(showPaywall: $showPaywall)
                .tabItem {
                    Label("历史", systemImage: "clock.arrow.circlepath")
                }
                .tag(2)
        }
        .sheet(isPresented: $showPaywall) {
            PaywallView()
        }
        .accentColor(Color("AccentColor"))
    }
}
