//
//  LoadingView.swift
//  AlertsApp
//
//  Created by Vitalii Pavliuk on 25.12.26.
//

import SwiftUI

struct LoadingView: View {
  var body: some View {
    ZStack {
      Color(.systemBackground.withAlphaComponent(0.4))
        .ignoresSafeArea()
      ProgressView()
        .progressViewStyle(.circular)
        .scaleEffect(2)
    }
  }
}


#Preview {
  LoadingView()
}
