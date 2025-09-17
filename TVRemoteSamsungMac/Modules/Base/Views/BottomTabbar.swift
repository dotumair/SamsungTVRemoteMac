
import SwiftUI

// Main View hosting the Tab Bar
struct ContentView: View {
    var body: some View {
        // Example Screen Layout
        ZStack {
            // A background color for the screen
            Color(red: 0.1, green: 0.1, blue: 0.12)
                .ignoresSafeArea()

            VStack {
                Spacer()
                Text("Content Area")
                    .font(.largeTitle)
                    .foregroundColor(.white.opacity(0.8))
                Spacer()
                
                // The Custom Tab Bar
                CustomTabBar { _ in
                    
                }
            }
        }
    }
}

// Represents the different tabs
enum Tab: String, CaseIterable {
    case remote = "Remote"
    case apps = "Apps"
    case settings = "Settings"

    var systemImage: String {
        switch self {
        case .remote:
            return "ic_remote_tab" // A more fitting icon
        case .apps:
            return "ic_apps_tab"
        case .settings:
            return "ic_setting_tab"
        }
    }
}

// The Custom Tab Bar View
struct CustomTabBar: View {
    @State private var selectedTab: Tab = .remote
    
    // The single namespace for the sliding animation
    @Namespace private var animationNamespace
    
    let onTabSelected: (Tab) -> Void

    var body: some View {
        HStack(alignment: .center, spacing: 0) {
            // Loop through all available tabs
            ForEach(Tab.allCases, id: \.self) { tab in
                TabItem(
                    tab: tab,
                    isSelected: selectedTab == tab,
                    animationNamespace: animationNamespace
                ) {
                    // This closure is called when a tab is tapped
                    withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
                        selectedTab = tab
                        
                        // This sends the selected tab back to the ViewController.
                        onTabSelected(tab)
                    }
                }
                
                // Add a divider between tabs, but not after the last one
                if tab != Tab.allCases.last {
                    Divider()
                        .frame(height: 30)
                }
            }
        }
        .background(Color(uiColor: UIColor(hex: "#333336")))
        .cornerRadius(25)
//        .padding(.horizontal) // Add some padding on the sides
        .shadow(color: .black.opacity(0.4), radius: 10, y: 5)
    }
}

// A single tappable Tab Item (Updated for Mac Catalyst)
struct TabItem: View {
    let tab: Tab
    let isSelected: Bool
    let animationNamespace: Namespace.ID
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 8) {
                Image(tab.systemImage)
                    .resizable()
                    .frame(width: 24, height: 24)
                Text(tab.rawValue)
                    .font(Font.appFont(ofSize: 17, weight: .medium))
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity) // Make the VStack fill the space
            .contentShape(Rectangle()) // <-- FIX 1: Make the entire rectangle tappable
            .foregroundColor(isSelected ? .white : .gray)
            .background {
                if isSelected {
                    RoundedRectangle(cornerRadius: 18)
                        .fill(Color(uiColor: UIColor(hex: "#6B6B6F")))
                        .matchedGeometryEffect(id: "selected_tab", in: animationNamespace)
                        .padding(6)
                }
            }
        }
        .buttonStyle(.plain) // <-- FIX 2: Remove default macOS styling & fix animation
    }
}

// MARK: - Preview
//struct ContentView_Previews: PreviewProvider {
//    static var previews: some View {
//        ContentView()
//    }
//}
