import SwiftUI

struct ContentView: View {
    @State private var count = 0

    var body: some View {
        VStack(spacing: 24) {
            Text("Hello from CI")
                .font(.largeTitle.bold())
            Text("build: \(count)")
                .foregroundStyle(.secondary)
            Button("Tap") { count += 1 }
                .buttonStyle(.borderedProminent)
        }
        .padding()
    }
}

#Preview {
    ContentView()
}
