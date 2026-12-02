import SwiftUI

struct TerminalMonitorView: View {
    let monitor: TerminalMonitor

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Header: Executing Peer Info
            HStack {
                Circle()
                    .fill(monitor.isOnline ? Color.green : Color.red)
                    .frame(width: 8, height: 8)
                Text(monitor.displayName)
                    .font(.caption)
                    .fontWeight(.bold)
                Spacer()
                Text(monitor.isOnline ? "LIVE" : "OFFLINE")
                    .font(.system(size: 10, weight: .heavy))
                    .padding(.horizontal, 4)
                    .padding(.vertical, 2)
                    .background(monitor.isOnline ? Color.green.opacity(0.2) : Color.red.opacity(0.2))
                    .cornerRadius(4)
            }
            .padding(8)
            .background(Color(UIColor.secondarySystemBackground))

            if !monitor.isSupported {
                UnsupportedStateView()
            } else if !monitor.isOnline && monitor.logs.isEmpty {
                OfflineStateView()
            } else {
                // Terminal Output
                ScrollViewReader { proxy in
                    ScrollView {
                        VStack(alignment: .leading, spacing: 2) {
                            ForEach(0..<monitor.logs.count, id: \.self) { index in
                                Text(monitor.logs[index])
                                    .font(.system(.footnote, design: .monospaced))
                                    .foregroundColor(.primary)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                            }
                        }
                        .padding(8)
                    }
                    .background(Color.black)
                    .onAppear {
                        if let lastIndex = monitor.logs.indices.last {
                            proxy.scrollTo(lastIndex)
                        }
                    }
                }
            }
        }
        .cornerRadius(8)
        .overlay(
            RoundedRectangle(cornerRadius: 8)
                .stroke(Color.gray.opacity(0.3), lineWidth: 1)
        )
    }
}

struct OfflineStateView: View {
    var body: some View {
        VStack {
            Spacer()
            Image(systemName: "wifi.slash")
                .font(.largeTitle)
                .foregroundColor(.secondary)
            Text("Terminal Offline")
                .font(.headline)
            Text("Waiting for peer to connect...")
                .font(.subheadline)
                .foregroundColor(.secondary)
            Spacer()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.black.opacity(0.05))
    }
}

struct UnsupportedStateView: View {
    var body: some View {
        VStack {
            Spacer()
            Image(systemName: "exclamationmark.triangle")
                .font(.largeTitle)
                .foregroundColor(.orange)
            Text("Unsupported Client")
                .font(.headline)
            Text("This terminal view is not available on this version.")
                .font(.subheadline)
                .foregroundColor(.secondary)
            Spacer()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
