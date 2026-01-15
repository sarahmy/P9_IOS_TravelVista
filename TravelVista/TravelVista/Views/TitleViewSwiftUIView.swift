//
//  TitleViewSwiftUIView.swift
//  TravelVista
//
//  Created by Sarah Maimoun on 09/01/2026.
//
import SwiftUI

struct TitleViewSwiftUI: View {
    let countryName: String
    let capitalName: String
    let rate: Int

    var body: some View {
        HStack {

            VStack(alignment: .leading, spacing: 1) {
                Text(countryName)
                    .font(.title2.weight(.bold)) // ✅ proche UILabel style iOS
                    .foregroundStyle(.blue)

                Text(capitalName)
                    .font(.body)
                    .foregroundStyle(.primary)
            }

            Spacer()

            HStack(spacing: 2) {
                ForEach(0..<max(rate, 0), id: \.self) { _ in
                    Image(systemName: "star.fill")
                        .font(.system(size: 18)) // ✅ un cran en dessous
                        .foregroundStyle(.orange)
                }
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 6)
    }
}
