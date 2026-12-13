import Bluesky
import JSON
import Testing

extension Bluesky.App {
    @Suite
    struct Test {
        @Suite
        struct Unit {}
    }
}

extension Bluesky.App.Test.Unit {
    func written(_ post: Bluesky.App.Feed.Post) throws -> String {
        var bytes: [UInt8] = []
        try Bluesky.App.Feed.Post.coder.serialize(post, into: &bytes)
        return String(decoding: bytes, as: UTF8.self)
    }

    @Test
    func `a post's record names its type, text and moment, and leaves out what it does not carry`() throws {
        let plain = try #require(Bluesky.App.Feed.Post(text: "A lantern in the fog.", created: try moment))
        #expect(try written(plain) == #"{"$type":"app.bsky.feed.post","text":"A lantern in the fog.","createdAt":"2026-12-09T17:56:40Z"}"#)
        #expect(try Bluesky.App.Feed.Post.coder.parse(try written(plain)) == plain)
    }

    @Test
    func `a post with a link and a video carries the facet over the link's bytes and the video embed`() throws {
        let text = "Café: https://lantern.example/a"
        let facets = Bluesky.App.Richtext.Facet.links(in: text)
        #expect(facets == [Bluesky.App.Richtext.Facet(start: 7, end: 32, features: [.link("https://lantern.example/a")])])
        let video = Bluesky.App.Embed.Video(video: blob, aspect: Bluesky.App.Embed.Aspect(width: 1080, height: 1920), alt: "A lantern.")
        let post = try #require(Bluesky.App.Feed.Post(text: text, created: try moment, languages: ["nl"], facets: facets, video: video))
        let expected =
            #"{"$type":"app.bsky.feed.post","text":"Café: https://lantern.example/a","createdAt":"2026-12-09T17:56:40Z","langs":["nl"],"#
            + #""facets":[{"index":{"byteStart":7,"byteEnd":32},"features":[{"$type":"app.bsky.richtext.facet#link","uri":"https://lantern.example/a"}]}],"#
            + #""embed":{"$type":"app.bsky.embed.video","video":{"$type":"blob","ref":{"$link":"bafkreiinvented"},"mimeType":"video/mp4","size":4},"#
            + #""alt":"A lantern.","aspectRatio":{"width":1080,"height":1920}}}"#
        #expect(try written(post) == expected)
        #expect(try Bluesky.App.Feed.Post.coder.parse(expected) == post)
    }

    @Test
    func `a post is refused past 300 graphemes, past 3000 bytes, and past 3 languages`() throws {
        #expect(Bluesky.App.Feed.Post(text: String(repeating: "a", count: 300), created: try moment) != nil)
        #expect(Bluesky.App.Feed.Post(text: String(repeating: "a", count: 301), created: try moment) == nil)
        #expect(Bluesky.App.Feed.Post(text: String(repeating: "👩‍👩‍👧‍👦", count: 121), created: try moment) == nil)
        #expect(Bluesky.App.Feed.Post(text: "a", created: try moment, languages: ["nl", "en", "de", "fr"]) == nil)
    }

    @Test
    func `a mention and a tag are features of their own`() throws {
        let did = Bluesky.Atproto.DID(unchecked: "did:plc:invented")
        let features: [Bluesky.App.Richtext.Facet.Feature] = [.mention(did), .tag("law")]
        var bytes: [UInt8] = []
        try JSON.Array(Bluesky.App.Richtext.Facet.Feature.coder).serialize(features, into: &bytes)
        let written = #"[{"$type":"app.bsky.richtext.facet#mention","did":"did:plc:invented"},{"$type":"app.bsky.richtext.facet#tag","tag":"law"}]"#
        #expect(String(decoding: bytes, as: UTF8.self) == written)
        #expect(try JSON.Array(Bluesky.App.Richtext.Facet.Feature.coder).parse(written) == features)
    }

    @Test
    func `every address in a text gets a link facet over its own bytes, without the marks that close a sentence`() {
        func links(_ text: String) -> [String] {
            Bluesky.App.Richtext.Facet.links(in: text).map { facet in
                let bytes = Array(text.utf8)[Int(clamping: facet.start)..<Int(clamping: facet.end)]
                #expect(facet.features == [.link(String(decoding: bytes, as: UTF8.self))])
                return String(decoding: bytes, as: UTF8.self)
            }
        }
        #expect(links("Lees het hier: https://lantern.example/a?b=1.") == ["https://lantern.example/a?b=1"])
        #expect(links("Café ☕ https://lantern.example/é, en http://two.example!") == ["https://lantern.example/é", "http://two.example"])
        #expect(Bluesky.App.Richtext.Facet.links(in: "Café ☕ https://a.example").first?.start == 10)
        #expect(links("(zie https://lantern.example/wiki_(law)) en (https://lantern.example)") == ["https://lantern.example/wiki_(law)", "https://lantern.example"])
        #expect(links("geen link: https:// of xhttps://a.example of lantern.example") == [])
        #expect(links("https://a.example\nhttps://b.example") == ["https://a.example", "https://b.example"])
    }

    @Test
    func `a job reads from the service's answer, and the parts of an upload lie end to end in the file`() throws {
        let status = try Bluesky.App.Video.Job.Status.coder.parse(
            #"{"jobStatus":{"jobId":"j1","did":"did:plc:invented","state":"JOB_STATE_COMPLETED","blob":{"$type":"blob","ref":{"$link":"bafkreiinvented"},"mimeType":"video/mp4","size":4}}}"#
        )
        #expect(status.job == Bluesky.App.Video.Job(id: "j1", state: .completed, blob: blob))
        let parts = Bluesky.App.Video.Parts(id: "u1", size: 4, count: 3)
        #expect(([1, 2, 3] as [Cardinal]).map { parts.offset(of: $0) } == [0, 4, 8])
        #expect(([1, 2, 3] as [Cardinal]).map { parts.length(of: $0, in: 10) } == [4, 4, 2])
        #expect(Bluesky.App.Feed.Post.address(of: key, by: Bluesky.Atproto.DID(unchecked: "did:plc:invented")) == "https://bsky.app/profile/did:plc:invented/post/\(key)")
    }
}
