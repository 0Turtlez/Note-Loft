#if os(iOS)
import UIKit
import UserNotifications

// Create a class to act as our App Delegate
class AppDelegate: NSObject, UIApplicationDelegate, UNUserNotificationCenterDelegate {
    
    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey : Any]? = nil) -> Bool {
        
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
                application.registerForRemoteNotifications()
            }
        }
        
        return true
    }
    
    // Success: The app successfully registered with APNs
    func application(_ application: UIApplication, didRegisterForRemoteNotificationsWithDeviceToken deviceToken: Data) {
        let tokenParts = deviceToken.map { data in String(format: "%02.2hhx", data) }
        let token = tokenParts.joined()
        print("Device Token: \(token)")
        
        // **IMPORTANT**: Send this token to your server.
    }
    
    // Failure: The app failed to register with APNs
    func application(_ application: UIApplication, didFailToRegisterForRemoteNotificationsWithError error: Error) {
        print("Failed to register for remote notifications: \(error.localizedDescription)")
    }
    
    // This function is called when a notification is delivered to a foreground app.
    func userNotificationCenter(_ center: UNUserNotificationCenter,
                                willPresent notification: UNNotification,
                                withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
        // Show the notification alert, play a sound, and update the badge
        completionHandler([.banner, .sound, .badge])
    }
    
    // --- NEWLY ADDED CODE ---
    
    /**
     * This delegate method is called when your app receives a remote notification
     * with the "content-available": 1 flag, waking it up in the background.
     */
    func application(_ application: UIApplication,
                     didReceiveRemoteNotification userInfo: [AnyHashable : Any],
                     fetchCompletionHandler completionHandler: @escaping (UIBackgroundFetchResult) -> Void) {
        
        print("Received a silent push notification in the background.")
        
        // Check for specific data in the payload
        if let dataID = userInfo["data-id"] as? Int {
            print("Processing data with ID: \(dataID)")
            // Perform your background task here, like syncing data.
            // You have about 30 seconds to complete this task.
        }
        
        // **IMPORTANT**: You MUST call the completion handler when your task is done.
        // Let the system know if you fetched new data, no new data, or if it failed.
        completionHandler(.newData)
    }
}
#endif
