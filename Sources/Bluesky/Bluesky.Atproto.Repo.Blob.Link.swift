import Coder_Macros
public import JSON
public import JSON_Macros

extension Bluesky.Atproto.Repo.Blob {
    @Coded
    @frozen public struct Link: JSON.Coded, Hashable, Sendable {
        @Named("$link")
        public var link: Bluesky.Atproto.CID

        public init(link: Bluesky.Atproto.CID) {
            self.link = link
        }
    }
}
