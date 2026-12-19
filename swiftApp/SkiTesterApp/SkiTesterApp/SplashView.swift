//
//  SplashView.swift
//  SkiTesterApp
//
//  Created by Reetu Inkilä on 20.2.2026.
//

import SwiftUI

struct AppLogo: View {
    var body: some View {
        Image(systemName: "snowflake")
            .resizable()
            .scaledToFit()
            .frame(width: 120, height: 120)
            .foregroundColor(.accentColor)
        Text("SkiTest")
            .font(.largeTitle).bold()
            .foregroundColor(.primary)
    }
}

struct SplashView: View {
    var body: some View {
        VStack {
            Spacer()
            AppLogo()
            Spacer()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.white)
        .ignoresSafeArea()
    }
}
