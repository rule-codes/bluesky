import Coder_Macros
public import JSON
public import JSON_Macros

extension Bluesky.Atproto.Repo.Blob {
    @Coded
    @frozen public struct Link: JSON.Coded, Hashable, Sendable {
        @Named("$link")
        public var link: String

        public init(link: String) {
            self.link = link
        }
    }
}
