import Coder_Macros
public import JSON
public import JSON_Macros

extension Bluesky.App.Video.Parts {
    @Coded(nulls: .omitted)
    @frozen public struct Start: JSON.Coded, Hashable, Sendable {
        @Named("sizeBytes")
        public var size: Int
        @Named("mimeType")
        public var type: String
        public var name: String
        public var width: Int?
        public var height: Int?

        public init(size: Int, type: String = Bluesky.App.Embed.Video.type, name: String, width: Int? = nil, height: Int? = nil) {
            self.size = size
            self.type = type
            self.name = name
            self.width = width
            self.height = height
        }
    }
}
