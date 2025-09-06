//
//  ContentView.swift
//  EcoTrack-Swift
//
//  Created by Arthur Cavalcanti Granja on 06/09/25.
//

import SwiftUI

struct ContentView: View {
    var body: some View {
        NavigationView {
            DashboardView()
        }
        #if !os(macOS)
        .navigationViewStyle(StackNavigationViewStyle()) // Force single view on iPad
        #endif
    }
}

#if DEBUG
struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
            .preferredColorScheme(.light)
    }
}
#endif
