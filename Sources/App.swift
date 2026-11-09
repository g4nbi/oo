import SwiftUI
import UserNotifications

final class NotifDelegate: NSObject, UNUserNotificationCenterDelegate {
    func userNotificationCenter(_ center: UNUserNotificationCenter,
                                willPresent notification: UNNotification,
                                withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
        completionHandler([.banner, .list, .sound])
    }
}

let notifDelegate = NotifDelegate()

@main
struct PSNotifApp: App {
    init() {
        UNUserNotificationCenter.current().delegate = notifDelegate
    }
    var body: some Scene {
        WindowGroup { ContentView() }
    }
}

struct ContentView: View {
    @State private var title = "From PlayStation"
    @State private var message = "Grand Theft Auto VI arrives on 19 November | Is your PS5 console ready for preload?"
    @State private var minutes = 0
    @State private var seconds = 10
    @State private var fireDate: Date? = nil
    @State private var now = Date()
    @State private var info = ""

    private let tick = Timer.publish(every: 0.5, on: .main, in: .common).autoconnect()

    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Teks notifikasi")) {
                    TextField("Judul", text: $title)
                    TextField("Isi", text: $message, axis: .vertical)
                        .lineLimit(2...5)
                }

                Section(header: Text("Muncul dalam")) {
                    HStack(spacing: 0) {
                        VStack {
                            Text("Menit").font(.caption).foregroundColor(.secondary)
                            Picker("Menit", selection: $minutes) {
                                ForEach(0..<60, id: \.self) { Text("\($0)").tag($0) }
                            }
                            .pickerStyle(.wheel)
                            .frame(height: 110)
                            .clipped()
                        }
                        VStack {
                            Text("Detik").font(.caption).foregroundColor(.secondary)
                            Picker("Detik", selection: $seconds) {
                                ForEach(0..<60, id: \.self) { Text("\($0)").tag($0) }
                            }
                            .pickerStyle(.wheel)
                            .frame(height: 110)
                            .clipped()
                        }
                    }
                }

                Section {
                    if let f = fireDate {
                        let left = max(0, Int(ceil(f.timeIntervalSince(now))))
                        HStack {
                            Text("Notif muncul dalam")
                            Spacer()
                            Text(String(format: "%02d:%02d", left / 60, left % 60))
                                .monospacedDigit()
                                .foregroundColor(.secondary)
                        }
                        Button("Batalkan", role: .destructive) { cancel() }
                    }
                    if !info.isEmpty {
                        Text(info).font(.footnote).foregroundColor(.red)
                    }
                    Button(action: schedule) {
                        Text("Done")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                    .listRowBackground(Color.clear)
                }
            }
            .navigationTitle("PS Notif")
        }
        .navigationViewStyle(.stack)
        .onReceive(tick) { d in
            now = d
            if let f = fireDate, f <= d { fireDate = nil }
        }
    }

    func schedule() {
        let center = UNUserNotificationCenter.current()
        center.requestAuthorization(options: [.alert, .sound, .badge]) { granted, _ in
            DispatchQueue.main.async {
                guard granted else {
                    info = "Izin notifikasi ditolak. Aktifkan di Pengaturan > PS Notif."
                    return
                }
                let total = max(1, minutes * 60 + seconds)
                let content = UNMutableNotificationContent()
                content.title = title
                content.body = message
                content.sound = .default
                let trigger = UNTimeIntervalNotificationTrigger(timeInterval: TimeInterval(total), repeats: false)
                let req = UNNotificationRequest(identifier: UUID().uuidString, content: content, trigger: trigger)
                center.removeAllPendingNotificationRequests()
                center.add(req) { err in
                    DispatchQueue.main.async {
                        if let err = err {
                            info = err.localizedDescription
                        } else {
                            info = ""
                            fireDate = Date().addingTimeInterval(TimeInterval(total))
                        }
                    }
                }
            }
        }
    }

    func cancel() {
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
        fireDate = nil
    }
}
