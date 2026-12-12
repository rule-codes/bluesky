import Coder_Macros
public import JSON
public import JSON_Macros

extension Bluesky.App.Feed {
    @Coded(nulls: .omitted)
    @frozen public struct Post: JSON.Coded, Hashable, Sendable {
        @Named("$type")
        @Absent("app.bsky.feed.post")
        public var kind: String
        public var text: String
        @Named("createdAt")
        public var created: IETF.RFC.`3339`.DateTime
        @Named("langs")
        public var languages: [String]?
        public var facets: [Bluesky.App.Richtext.Facet]?
        @Named("embed")
        public var video: Bluesky.App.Embed.Video?
    }
}

extension Bluesky.App.Feed.Post {
    public init?(
        text: String,
        created: IETF.RFC.`3339`.DateTime,
        languages: [String] = [],
        facets: [Bluesky.App.Richtext.Facet] = [],
        video: Bluesky.App.Embed.Video? = nil
    ) {
        guard text.count <= Self.graphemes, text.utf8.count <= Self.bytes, languages.count <= 3 else { return nil }
        self.init(
            kind: Self.collection,
            text: text,
            created: created,
            languages: languages.isEmpty ? nil : languages,
            facets: facets.isEmpty ? nil : facets,
            video: video
        )
    }

    public static let collection = "app.bsky.feed.post"

    public static let graphemes = 300

    public static let bytes = 3000

    public static func address(of key: Bluesky.Atproto.TID, by did: Bluesky.Atproto.DID) -> String {
        let profile = "https://bsky.app/profile/"
        let post = "/post/"
        var address = ""
        address.reserveCapacity(profile.utf8.count + did.description.utf8.count + post.utf8.count + key.description.utf8.count)
        address += profile
        address += did.description
        address += post
        address += key.description
        return address
    }
}
