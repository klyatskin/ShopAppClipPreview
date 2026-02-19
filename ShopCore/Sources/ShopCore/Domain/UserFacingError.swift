import Foundation

public struct UserFacingError: Error, Equatable {
    public let title: String
    public let message: String
    public let actionTitle: String

    public init(title: String, message: String, actionTitle: String) {
        self.title = title
        self.message = message
        self.actionTitle = actionTitle
    }
}
