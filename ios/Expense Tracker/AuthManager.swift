import Foundation
import SwiftUI
import Combine

class AuthManager: ObservableObject {
    
    @Published var currentUser: User?
    
    private let usersKey = "SavedUsers"
    private let currentUserKey = "CurrentUser"
    
    init() {
        loadCurrentUser()
    }
    
    // MARK: - Register
    
    func register(
        username: String,
        email: String,
        password: String
    ) -> Bool {
        
        var users = getUsers()
        
        let trimmedUsername = username.trimmingCharacters(
            in: .whitespacesAndNewlines
        )
        
        let trimmedEmail = email.trimmingCharacters(
            in: .whitespacesAndNewlines
        )
        
        if users.contains(where: {
            $0.username.lowercased() == trimmedUsername.lowercased()
        }) {
            return false
        }
        
        let newUser = User(
            username: trimmedUsername,
            email: trimmedEmail,
            password: password
        )
        
        users.append(newUser)
        saveUsers(users)
        
        return true
    }
    // MARK: - Login
    
    func login(username: String, password: String) -> Bool {
        
        let trimmedUsername = username.trimmingCharacters(
            in: .whitespacesAndNewlines
        )
        
        let users = getUsers()
        
        guard let user = users.first(where: {
            $0.username
                .trimmingCharacters(in: .whitespacesAndNewlines)
                .lowercased() == trimmedUsername.lowercased()
            &&
            $0.password == password
        }) else {
            return false
        }
        
        currentUser = user
        
        UserDefaults.standard.set(
            user.username,
            forKey: currentUserKey
        )
        
        UserDefaults.standard.set(
            user.id.uuidString,
            forKey: "CurrentUserID"
        )
        
        print("✅ Logged in as: \(user.username)")
        print("🆔 User ID: \(user.id.uuidString)")
        
        NotificationCenter.default.post(
            name: Notification.Name("UserDidLogin"),
            object: nil
        )
        
        return true
    }
    
    // MARK: - Logout
    
    func logout() {
        
        currentUser = nil
        
        UserDefaults.standard.removeObject(
            forKey: currentUserKey
        )
        
        UserDefaults.standard.removeObject(
            forKey: "CurrentUserID"
        )
    }
    // MARK: - Update Profile
    
    func updateUsername(_ username: String) -> Bool {
        
        let trimmedUsername = username.trimmingCharacters(
            in: .whitespacesAndNewlines
        )
        
        guard !trimmedUsername.isEmpty else {
            return false
        }
        
        guard let currentUser = currentUser else {
            return false
        }
        
        var users = getUsers()
        
        // Prevent using another user's username
        guard !users.contains(where: {
            $0.id != currentUser.id &&
            $0.username.lowercased() == trimmedUsername.lowercased()
        }) else {
            return false
        }
        
        guard let index = users.firstIndex(where: {
            $0.id == currentUser.id
        }) else {
            return false
        }
        
        users[index].username = trimmedUsername
        
        saveUsers(users)
        
        self.currentUser = users[index]
        
        UserDefaults.standard.set(
            trimmedUsername,
            forKey: currentUserKey
        )
        
        return true
    }
    
    // MARK: - Change Password
    
    func changePassword(
        currentPassword: String,
        newPassword: String
    ) -> Bool {
        
        guard let currentUser = currentUser else {
            return false
        }
        
        guard currentUser.password == currentPassword else {
            return false
        }
        
        var users = getUsers()
        
        guard let index = users.firstIndex(where: {
            $0.id == currentUser.id
        }) else {
            return false
        }
        
        users[index].password = newPassword
        
        saveUsers(users)
        
        self.currentUser = users[index]
        
        return true
    }
    // MARK: - Helpers

    private func getUsers() -> [User] {

        guard let data = UserDefaults.standard.data(forKey: usersKey) else {
            return []
        }

        do {

            return try JSONDecoder().decode(
                [User].self,
                from: data
            )

        } catch {

            print("❌ Failed to decode users: \(error)")
            return []

        }
    }

    private func saveUsers(_ users: [User]) {

        do {

            let data = try JSONEncoder().encode(users)

            UserDefaults.standard.set(
                data,
                forKey: usersKey
            )

        } catch {

            print("❌ Failed to save users: \(error)")

        }
    }

    private func loadCurrentUser() {

        guard let username = UserDefaults.standard.string(
            forKey: currentUserKey
        ) else {
            return
        }

        let users = getUsers()

        currentUser = users.first {
            $0.username == username
        }
    }
}
