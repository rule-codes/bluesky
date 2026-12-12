import Coder_Macros
public import JSON
public import JSON_Macros

extension Bluesky.Atproto.Server.Session {
    @Coded
    @frozen public struct Creation: JSON.Coded, Hashable, Sendable {
        public var identifier: String
        public var password: String

        public init(identifier: String, password: String) {
            self.identifier = identifier
            self.password = password
        }
    }
}
