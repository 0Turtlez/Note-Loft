#if os(macOS) // Ensure this file is only used for macOS
import AppKit
import UserNotifications

class NSAppDelegate: NSObject, NSApplicationDelegate, UNUserNotificationCenterDelegate {
    
    func applicationDidFinishLaunching(_ aNotification: Notification) {
        // Set this class as the delegate for user notifications
        UNUserNotificationCenter.current().delegate = self
        
        // Request permission from the user to send notifications
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { granted, error in
            if let error = error {
                print("Error requesting authorization: \(error)")
                return
            }
            guard granted else {
                print("Permission for notifications not granted.")
                return
            }
            
            print("Permission granted. Registering for remote notifications...")
            // Get the device token on the main thread
            DispatchQueue.main.async {
                NSApplication.shared.registerForRemoteNotifications()
            }
        }
    }
    
    func application(_ application: NSApplication, didRegisterForRemoteNotificationsWithDeviceToken deviceToken: Data) {
        let tokenParts = deviceToken.map { data in String(format: "%02.2hhx", data) }
        let token = tokenParts.joined()
        print("Device Token (macOS): \(token)")
    }
    
    func application(_ application: NSApplication, didFailToRegisterForRemoteNotificationsWithError error: Error) {
        print("Failed to register for remote notifications (macOS): \(error.localizedDescription)")
    }
    
    // This function is called when a notification is delivered to a foreground app.
    func userNotificationCenter(_ center: UNUserNotificationCenter,
                                willPresent notification: UNNotification,
                                withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
        // On macOS, you might want to show notifications even if the app is in the foreground.
        completionHandler([.banner, .sound, .badge])
    }
}
#endif
