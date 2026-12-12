import Coder_Macros
public import JSON
public import JSON_Macros

extension Bluesky.Atproto.Repo.Record {
    @Coded(nulls: .omitted)
    @frozen public struct Creation: JSON.Coded, Hashable, Sendable {
        public var repo: Bluesky.Atproto.DID
        public var collection: String
        @Named("rkey")
        public var key: Bluesky.Atproto.TID?
        public var record: Bluesky.App.Feed.Post

        public init(
            repo: Bluesky.Atproto.DID,
            collection: String = Bluesky.App.Feed.Post.collection,
            key: Bluesky.Atproto.TID? = nil,
            record: Bluesky.App.Feed.Post
        ) {
            self.repo = repo
            self.collection = collection
            self.key = key
            self.record = record
        }
    }
}
