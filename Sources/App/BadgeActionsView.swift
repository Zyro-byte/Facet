// SPDX-License-Identifier: GPL-3.0-only
//
//  BadgeActionsView.swift
//  In-app replacements for the former Control Center widget actions.
//

import SwiftUI

struct BadgeActionsView: View {
    @State private var running = false
    @State private var message: String?

    var body: some View {
        List {
            Section {
                actionRow(
                    title: "Clear All App Badges",
                    detail: "Clear notification badges for all apps.",
                    symbol: "bell.slash"
                ) {
                    try await ClearAllBadgesIntent().perform()
                    message = "Badge-clearing action completed."
                }

                actionRow(
                    title: "Clear Badges & Respring",
                    detail: "Clear all app badges, then refresh SpringBoard.",
                    symbol: "bell.slash.circle"
                ) {
                    try await ClearBadgesAndRespringIntent().perform()
                    message = "Badge-clearing and refresh actions were requested."
                }

                actionRow(
                    title: "Refresh SpringBoard",
                    detail: "Request a SpringBoard refresh.",
                    symbol: "arrow.triangle.2.circlepath"
                ) {
                    try await RefreshSpringBoardIntent().perform()
                    message = "SpringBoard refresh was requested."
                }
            } footer: {
                Text("These actions run from inside Facet. They are not Control Center widgets.")
            }

            if let message {
                Section("Status") {
                    Text(message)
                        .foregroundStyle(.secondary)
                }
            }
        }
        .navigationTitle("Badge Actions")
        .overlay {
            if running {
                ProgressView()
                    .padding()
                    .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 12))
            }
        }
    }

    @ViewBuilder
    private func actionRow(
        title: String,
        detail: String,
        symbol: String,
        operation: @escaping () async throws -> Void
    ) -> some View {
        Button {
            guard !running else { return }
            running = true
            message = nil
            Task {
                defer { running = false }
                do {
                    try await operation()
                } catch {
                    message = "Action failed: \\(error.localizedDescription)"
                }
            }
        } label: {
            Label {
                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.body.weight(.semibold))
                    Text(detail)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            } icon: {
                Image(systemName: symbol)
                    .frame(width: 28)
            }
            .padding(.vertical, 6)
        }
        .disabled(running)
    }
}
