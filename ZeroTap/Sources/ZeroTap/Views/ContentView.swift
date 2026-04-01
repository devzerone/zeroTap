import SwiftUI

struct ContentView: View {
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "app.dashed")
                .font(.system(size: 64))
                .foregroundStyle(.secondary)

            Text("ZeroTap")
                .font(.largeTitle)
                .fontWeight(.bold)

            Text("macOS 스트림덱 컨트롤러")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .frame(minWidth: 400, minHeight: 300)
    }
}

#Preview {
    ContentView()
}
