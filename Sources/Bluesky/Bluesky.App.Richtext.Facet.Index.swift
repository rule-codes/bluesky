import Coder_Macros
public import JSON
public import JSON_Macros

extension Bluesky.App.Richtext.Facet {
    @Coded
    @frozen public struct Index: JSON.Coded, Hashable, Sendable {
        @Named("byteStart")
        public var start: Cardinal
        @Named("byteEnd")
        public var end: Cardinal

        public init(start: Cardinal, end: Cardinal) {
            self.start = start
            self.end = end
        }
    }
}
