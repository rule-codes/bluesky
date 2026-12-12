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
        public var size: Int
    }
}

extension Bluesky.Atproto.Repo.Blob {
    public init(link: String, type: String, size: Int) {
        self.init(kind: "blob", ref: Link(link: link), type: type, size: size)
    }

    public var link: String { ref.link }
}
