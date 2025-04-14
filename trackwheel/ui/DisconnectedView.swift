//
//  DisconnectedView.swift
//  trackwheel
//
//  Created by Lucas Monteiro on 13/04/25.
//

import SwiftUI

struct DisconnectedView: View {
    var body: some View {
        VStack {
            Image(systemName: "wifi.exclamationmark.circle.fill")
                .resizable()
                .scaledToFit()
                .frame(width: 50, height: 50)

            Text("The phone is not currently connected to the Wheelchair's Wi-Fi network. Please re-connect before continuing.")
                .padding()
        }
    }
}

#Preview {
    DisconnectedView()
}
