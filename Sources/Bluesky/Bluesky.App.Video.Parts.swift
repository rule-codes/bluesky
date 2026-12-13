import Coder_Macros
public import JSON
public import JSON_Macros

extension Bluesky.App.Video {
    @Coded
    @frozen public struct Parts: JSON.Coded, Hashable, Sendable {
        @Named("jobId")
        public var id: String
        @Named("partSizeBytes")
        public var size: Cardinal
        @Named("partCount")
        public var count: Cardinal

        public init(id: String, size: Cardinal, count: Cardinal) {
            self.id = id
            self.size = size
            self.count = count
        }
    }
}

extension Bluesky.App.Video.Parts {
    public func offset(of number: Cardinal) -> Cardinal {
        Cardinal(UInt(number.subtract.saturating(.one)) * UInt(size))
    }

    public func length(of number: Cardinal, in total: Cardinal) -> Cardinal {
        Swift.min(size, total.subtract.saturating(offset(of: number)))
    }
}
