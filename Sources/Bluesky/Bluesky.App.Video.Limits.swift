import Coder_Macros
public import JSON
public import JSON_Macros

extension Bluesky.App.Video {
    @Coded(nulls: .omitted)
    @frozen public struct Limits: JSON.Coded, Hashable, Sendable {
        @Named("canUpload")
        public var allowed: Bool
        @Named("remainingDailyVideos")
        public var videos: Cardinal?
        @Named("remainingDailyBytes")
        public var bytes: Cardinal?
        public var message: String?
        public var error: String?

        public init(allowed: Bool, videos: Cardinal? = nil, bytes: Cardinal? = nil, message: String? = nil, error: String? = nil) {
            self.allowed = allowed
            self.videos = videos
            self.bytes = bytes
            self.message = message
            self.error = error
        }
    }
}

extension Bluesky.App.Video.Limits {
    public static let method = "app.bsky.video.getUploadLimits"
}
