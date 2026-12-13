import Coder_Macros
public import JSON
public import JSON_Macros

extension Bluesky.App.Embed {
    @Coded
    @frozen public struct Aspect: JSON.Coded, Hashable, Sendable {
        public var width: Cardinal
        public var height: Cardinal

        public init(width: Cardinal, height: Cardinal) {
            self.width = width
            self.height = height
        }
    }
}
