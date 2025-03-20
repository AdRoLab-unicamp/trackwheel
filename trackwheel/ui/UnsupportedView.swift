//
//  UnsupportedView.swift
//  trackwheel
//
//  Created by Lucas Monteiro on 19/01/25.
//

import SwiftUI

struct UnsupportedView: View {
    var body: some View {
        VStack {
            Image(systemName: "exclamationmark.triangle.fill")
                .resizable()
                .scaledToFit()
                .frame(width: 50, height: 50)

            Text("This phone does not support all of the resources required by the app.")
                .padding()
        }
    }
}

#Preview {
    UnsupportedView()
}
