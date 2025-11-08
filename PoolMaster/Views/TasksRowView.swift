import SwiftUI

struct TaskRowView: View {
    var task: ScheduledTask
    var onDone: () -> Void

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 6) {
                Text(task.title).font(.headline)
                if let details = task.details {
                    Text(details).font(.caption).foregroundColor(.secondary)
                } else if let action = task.recommendedAction {
                    Text(action).font(.caption).foregroundColor(.secondary)
                }
                Text(DateFormatter.localizedString(from: task.date, dateStyle: .short, timeStyle: .none))
                    .font(.caption2).foregroundColor(.gray)
            }
            Spacer()
            Button(action: onDone) {
                Image(systemName: "checkmark.circle.fill")
                    .font(.title2)
                    .foregroundStyle(.green)
            }
            .buttonStyle(.plain)
        }
        .padding(.vertical, 8)
    }
}
