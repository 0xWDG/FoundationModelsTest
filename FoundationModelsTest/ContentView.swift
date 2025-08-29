//
//  ContentView.swift
//  FoundationModelsTest
//
//  Created by Wesley de Groot on 29/08/2025.
//

import SwiftUI

struct ContentView: View {
    var body: some View {
        TabView {
            ComedianView()
                .tabItem {
                    Text("Comedian")
                }

            StateListerView()
                .tabItem {
                    Text("State lister")
                }

            HashtagGeneratorView()
                .tabItem {
                    Text("Hashtag generator")
                }
        }
    }
}

#Preview {
    ContentView()
}
