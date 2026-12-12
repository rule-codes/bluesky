public import JSON

extension Bluesky.Atproto.Server.Session {
    @frozen public struct Document: Hashable, Sendable {
        public var server: String?

        public init(server: String?) {
            self.server = server
        }
    }
}

extension Bluesky.Atproto.Server.Session.Document {
    static let service = "#atproto_pds"
}

extension Bluesky.Atproto.Server.Session.Document: JSON.Coded {
    public static var coder: Coder { .init() }
}
