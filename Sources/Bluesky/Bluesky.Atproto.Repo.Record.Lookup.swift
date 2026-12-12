import Coder_Macros
public import Form
public import Form_Macros

extension Bluesky.Atproto.Repo.Record {
    @Form
    @frozen public struct Lookup: Form.Coded, Hashable, Sendable {
        public var repo: Bluesky.Atproto.DID
        public var collection: String
        @Named("rkey")
        public var key: Bluesky.Atproto.TID

        public init(repo: Bluesky.Atproto.DID, collection: String = Bluesky.App.Feed.Post.collection, key: Bluesky.Atproto.TID) {
            self.repo = repo
            self.collection = collection
            self.key = key
        }
    }
}

extension Bluesky.Atproto.Repo.Record.Lookup {
    public static let missing = "RecordNotFound"
}
