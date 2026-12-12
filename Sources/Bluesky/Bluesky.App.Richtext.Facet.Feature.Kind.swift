import JSON

extension Bluesky.App.Richtext.Facet.Feature {
    enum Kind: String {
        case link = "app.bsky.richtext.facet#link"
        case mention = "app.bsky.richtext.facet#mention"
        case tag = "app.bsky.richtext.facet#tag"
    }
}
