//
//  LocalImageView.swift
//  Lesfreres
//

import SwiftUI

struct LocalImageView: View {
    let name: String
    let subdirectory: String?

    var body: some View {
        ImageLoader.loadImage(named: name, subdirectory: subdirectory)
            .resizable()
            .scaledToFit()
    }
}
