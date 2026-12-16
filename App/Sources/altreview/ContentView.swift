import AltReviewKit
import SwiftUI

/// A placeholder root view for the altreview reader.
struct ContentView: View {
    /// The OpenReview server shown in the placeholder.
    private let server = OpenReviewServer.production

    /// The view's content.
    var body: some View {
        VStack(spacing: 12) {
            Text("altreview")
                .font(.largeTitle.bold())
            Text(server.displayName)
                .font(.footnote)
                .foregroundStyle(.secondary)
        }
        .padding()
    }
}

#Preview {
    ContentView()
}
