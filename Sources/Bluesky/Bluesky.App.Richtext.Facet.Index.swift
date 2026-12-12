import Coder_Macros
public import JSON
public import JSON_Macros

extension Bluesky.App.Richtext.Facet {
    @Coded
    @frozen public struct Index: JSON.Coded, Hashable, Sendable {
        @Named("byteStart")
        public var start: Int
        @Named("byteEnd")
        public var end: Int

        public init(start: Int, end: Int) {
            self.start = start
            self.end = end
        }
    }
}
