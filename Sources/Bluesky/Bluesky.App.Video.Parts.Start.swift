import Coder_Macros
public import JSON
public import JSON_Macros

extension Bluesky.App.Video.Parts {
    @Coded(nulls: .omitted)
    @frozen public struct Start: JSON.Coded, Hashable, Sendable {
        @Named("sizeBytes")
        public var size: Cardinal
        @Named("mimeType")
        public var type: String
        public var name: String
        public var width: Cardinal?
        public var height: Cardinal?

        public init(size: Cardinal, type: String = Bluesky.App.Embed.Video.type, name: String, width: Cardinal? = nil, height: Cardinal? = nil) {
            self.size = size
            self.type = type
            self.name = name
            self.width = width
            self.height = height
        }
    }
}
