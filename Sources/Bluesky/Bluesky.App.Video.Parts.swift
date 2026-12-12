import Coder_Macros
public import JSON
public import JSON_Macros

extension Bluesky.App.Video {
    @Coded
    @frozen public struct Parts: JSON.Coded, Hashable, Sendable {
        @Named("jobId")
        public var id: String
        @Named("partSizeBytes")
        public var size: Int
        @Named("partCount")
        public var count: Int

        public init(id: String, size: Int, count: Int) {
            self.id = id
            self.size = size
            self.count = count
        }
    }
}

extension Bluesky.App.Video.Parts {
    public func offset(of number: Int) -> Int {
        (number - 1) * size
    }

    public func length(of number: Int, in total: Int) -> Int {
        Swift.max(0, Swift.min(size, total - offset(of: number)))
    }
}
