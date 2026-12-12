public import JSON

extension Bluesky.App.Richtext.Facet {
    @frozen public enum Feature: Hashable, Sendable {
        case link(String)
        case mention(Bluesky.Atproto.DID)
        case tag(String)
    }
}

extension Bluesky.App.Richtext.Facet.Feature: JSON.Coded {
    public static var coder: Coder { .init() }
}
