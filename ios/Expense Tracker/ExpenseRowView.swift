import SwiftUI

struct ExpenseRowView: View {

    var icon: String
    var title: String
    var category: String
    var amount: Double
    var date: Date
    var isExpanded: Bool = false

    var formattedDate: String {

        if Calendar.current.isDateInToday(date) {
            return "Today"
        }

        if Calendar.current.isDateInYesterday(date) {
            return "Yesterday"
        }

        let formatter = DateFormatter()
        formatter.dateFormat = "dd MMM yyyy"

        return formatter.string(from: date)
    }

    var body: some View {

        HStack(alignment: .top, spacing: 16) {

            // Icon

            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(.white)
                .frame(width: 52, height: 52)
                .background(
                    LinearGradient(
                        colors: [.green, .mint],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .clipShape(Circle())

            // Title & Subtitle

            VStack(alignment: .leading, spacing: 6) {

                Text(title)
                    .font(.headline)
                    .fontWeight(.semibold)
                    .lineLimit(1)

                Text("\(category) • \(formattedDate)")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .lineLimit(1)
                    .truncationMode(.tail)

            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .layoutPriority(1)

    

            // Amount

            VStack(alignment: .trailing, spacing: 8) {

                Text("₹\(Int(amount))")
                    .font(.title3)
                    .fontWeight(.bold)
                    .foregroundColor(.green)
                    .lineLimit(1)
                    .minimumScaleFactor(0.75)

                Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                    .font(.caption)
                    .foregroundColor(.gray)

            }
            .frame(width: 110, alignment: .trailing)
        }
        .padding(18)
        .background(Color(.systemBackground))
        .cornerRadius(22)
        .shadow(
            color: .black.opacity(0.08),
            radius: 8,
            x: 0,
            y: 4
        )
        .overlay(
            RoundedRectangle(cornerRadius: 22)
                .stroke(Color.gray.opacity(0.12), lineWidth: 1)
        )

    }
}

#Preview {
    ExpenseRowView(
        icon: "cart.fill",
        title: "Groceries",
        category: "Shopping",
        amount: 720,
        date: Date()
    )
}
