import Coder_Macros
public import JSON
public import JSON_Macros

extension Bluesky.App.Embed {
    @Coded(nulls: .omitted)
    @frozen public struct Video: JSON.Coded, Hashable, Sendable {
        @Named("$type")
        @Absent("app.bsky.embed.video")
        public var kind: String
        public var video: Bluesky.Atproto.Repo.Blob
        public var alt: String?
        @Named("aspectRatio")
        public var aspect: Aspect?
    }
}

extension Bluesky.App.Embed.Video {
    public init(video: Bluesky.Atproto.Repo.Blob, aspect: Bluesky.App.Embed.Aspect? = nil, alt: String? = nil) {
        self.init(kind: Self.kind, video: video, alt: alt, aspect: aspect)
    }

    public static let kind = "app.bsky.embed.video"

    public static let type = "video/mp4"

    public static let limit: Cardinal = 300_000_000
}
