import Coder_Macros
public import JSON
public import JSON_Macros

extension Bluesky.App.Richtext {
    @Coded
    @frozen public struct Facet: JSON.Coded, Hashable, Sendable {
        public var index: Index
        public var features: [Feature]
    }
}

extension Bluesky.App.Richtext.Facet {
    public init(start: Cardinal, end: Cardinal, features: [Feature]) {
        self.init(index: Index(start: start, end: end), features: features)
    }

    public var start: Cardinal { index.start }

    public var end: Cardinal { index.end }
}
