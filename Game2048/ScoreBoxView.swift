import SwiftUI

struct ScoreBoxView: View {
    let title: String
    let value: Int
    let color: Color
    
    @AppStorage("isDarkMode") private var isDarkMode: Bool = false
    
    var body: some View {
        VStack(spacing: 4) {
            Text(title)
                .font(.caption)
                .fontWeight(.semibold)
                .foregroundColor(.gray)

            Text("\(value)")
                .font(.title3.bold())
                .foregroundColor(isDarkMode ? .white : .primary)
        }
        .frame(minWidth: 80)
        .padding(.vertical, 8)
        .padding(.horizontal, 12)
        .background(color.opacity(0.15))
        .cornerRadius(8)
    }
}

#Preview {
    ScoreBoxView(title: "TEST", value: 10, color: .red)
}
