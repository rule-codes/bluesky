import Coder_Macros
public import JSON
public import JSON_Macros

extension Bluesky.Atproto.Server {
    @Coded
    @frozen public struct Token: JSON.Coded, Hashable, Sendable {
        public var token: String

        public init(token: String) {
            self.token = token
        }
    }
}
