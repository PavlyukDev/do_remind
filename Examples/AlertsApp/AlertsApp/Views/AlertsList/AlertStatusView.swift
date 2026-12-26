//
//  AlertStatusView.swift
//  AlertsApp
//
//  Created by Vitalii Pavliuk on 26.12.26.
//

import SwiftUI

struct AlertStatusView: View {
  let status: Alert.Status

  var body: some View {
    Text(status.value)
      .font(.system(.subheadline, design: .monospaced, weight: .bold))
      .foregroundStyle(Color(red: 0.08, green: 0.50, blue: 0.24))
      .padding(.horizontal, 8)
      .padding(.vertical, 6)
      .background(
        Color(red: 0.90, green: 0.96, blue: 0.91),
        in: Capsule()
      )
  }
}
