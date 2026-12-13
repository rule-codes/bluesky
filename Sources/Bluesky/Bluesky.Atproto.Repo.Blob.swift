import Coder_Macros
public import JSON
public import JSON_Macros

extension Bluesky.Atproto.Repo {
    @Coded
    @frozen public struct Blob: JSON.Coded, Hashable, Sendable {
        @Named("$type")
        @Absent("blob")
        public var kind: String
        public var ref: Link
        @Named("mimeType")
        public var type: String
        public var size: Cardinal
    }
}

extension Bluesky.Atproto.Repo.Blob {
    public init(link: Bluesky.Atproto.CID, type: String, size: Cardinal) {
        self.init(kind: "blob", ref: Link(link: link), type: type, size: size)
    }

    public var link: Bluesky.Atproto.CID { ref.link }
}
