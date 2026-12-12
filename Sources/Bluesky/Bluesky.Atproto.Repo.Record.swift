import Coder_Macros
public import JSON
public import JSON_Macros

extension Bluesky.Atproto.Repo {
    @Coded
    @frozen public struct Record: JSON.Coded, Hashable, Sendable {
        public var uri: String
        public var cid: String

        public init(uri: String, cid: String) {
            self.uri = uri
            self.cid = cid
        }
    }
}

extension Bluesky.Atproto.Repo.Record {
    public init(did: Bluesky.Atproto.DID, collection: String, key: Bluesky.Atproto.TID, cid: String) {
        self.init(uri: "at://\(did)/\(collection)/\(key)", cid: cid)
    }
}
