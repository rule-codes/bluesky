import Coder_Macros
public import JSON
public import JSON_Macros

extension Bluesky.App.Embed {
    @Coded
    @frozen public struct Aspect: JSON.Coded, Hashable, Sendable {
        public var width: Int
        public var height: Int

        public init(width: Int, height: Int) {
            self.width = width
            self.height = height
        }
    }
}
