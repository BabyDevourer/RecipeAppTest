import SwiftUI

struct MainTabView: View {
    @State private var selectedTab = 0
    
    var body: some View {
        ZStack(alignment: .bottom) {
            TabView(selection: $selectedTab) {
                DiscoverView()
                    .tag(0)
                    .toolbar(.hidden, for: .tabBar)
                
                MyKitchenView()
                    .tag(1)
                    .toolbar(.hidden, for: .tabBar)
            }
            .ignoresSafeArea(edges: .bottom)
            
            floatingTabBar
        }
    }
    
    private var floatingTabBar: some View {
        HStack {
            Spacer()
            
            Button {
                withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                    selectedTab = 0
                }
            } label: {
                VStack(spacing: 4) {
                    Image(systemName: selectedTab == 0 ? "globe.americas.fill" : "globe")
                        .font(.system(size: selectedTab == 0 ? 24 : 20))
                    Text("DISCOVER")
                        .font(.karla(size: 10, weight: .bold))
                }
                .foregroundColor(selectedTab == 0 ? Theme.primary : .gray)
            }
            
            Spacer()
            
            Button {
                withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                    selectedTab = 1
                }
            } label: {
                VStack(spacing: 4) {
                    Image(systemName: selectedTab == 1 ? "book.fill" : "book")
                        .font(.system(size: selectedTab == 1 ? 24 : 20))
                    Text("MY KITCHEN")
                        .font(.karla(size: 10, weight: .bold))
                }
                .foregroundColor(selectedTab == 1 ? Theme.primary : .gray)
            }
            
            Spacer()
        }
        .padding()
        .background(
            Capsule()
                .fill(.ultraThinMaterial)
                .shadow(color: .black.opacity(0.12), radius: 12, y: 5)
        )
        .padding(.horizontal, 60)
        .padding(.bottom, 20)
    }
}
