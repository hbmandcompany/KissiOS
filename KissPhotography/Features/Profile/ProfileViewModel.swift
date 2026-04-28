import Foundation
import Combine
import UIKit

@MainActor
final class ProfileViewModel: ObservableObject {
    @Published var showSignOutConfirm = false

    func copySupportEmail() {
        UIPasteboard.general.string = "concierge@kiss.photography"
    }
}
