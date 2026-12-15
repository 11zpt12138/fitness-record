import SwiftUI

@main
struct FitnessRecordApp: App {
    @StateObject private var data = DataStore()
    @StateObject private var purchase = StoreManager()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(data)
                .environmentObject(purchase)
        }
    }
}
