import Coder_Macros
public import JSON
public import JSON_Macros

extension Bluesky.Atproto.Server {
    @Coded(nulls: .omitted)
    @frozen public struct Session: JSON.Coded, Hashable, Sendable {
        public var did: Bluesky.Atproto.DID
        public var handle: String
        @Named("accessJwt")
        public var access: String
        @Named("refreshJwt")
        public var refresh: String
        @Named("emailConfirmed")
        public var confirmed: Bool?
        @Named("didDoc")
        public var document: Document?
    }
}

extension Bluesky.Atproto.Server.Session {
    public init(
        did: Bluesky.Atproto.DID,
        handle: String,
        access: String,
        refresh: String,
        confirmed: Bool? = nil,
        server: String? = nil
    ) {
        self.init(
            did: did,
            handle: handle,
            access: access,
            refresh: refresh,
            confirmed: confirmed,
            document: server.map(Document.init(server:))
        )
    }

    public var server: String? { document?.server }
}
