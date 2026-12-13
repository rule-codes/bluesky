import Coder_Macros
public import JSON
public import JSON_Macros

extension Bluesky.Atproto.Repo {
    @Coded
    @frozen public struct Record: JSON.Coded, Hashable, Sendable {
        // swift-linter:disable:next raw concept
        // REASON: an AT URI names a DID as its authority (at://did:plc:…), whose colons RFC 3986 does not admit there, so RFC_3986.URI refuses it.
        public var uri: String
        public var cid: Bluesky.Atproto.CID

        // swift-linter:disable:next raw concept
        // REASON: an AT URI names a DID as its authority (at://did:plc:…), whose colons RFC 3986 does not admit there, so RFC_3986.URI refuses it.
        public init(uri: String, cid: Bluesky.Atproto.CID) {
            self.uri = uri
            self.cid = cid
        }
    }
}

extension Bluesky.Atproto.Repo.Record {
    public init(did: Bluesky.Atproto.DID, collection: String, key: Bluesky.Atproto.TID, cid: Bluesky.Atproto.CID) {
        self.init(uri: "at://\(did)/\(collection)/\(key)", cid: cid)
    }
}
