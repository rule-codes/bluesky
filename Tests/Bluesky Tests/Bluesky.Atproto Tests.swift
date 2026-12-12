import Bluesky
import JSON
import Testing

extension Bluesky.Atproto {
    @Suite
    struct Test {
        @Suite
        struct Unit {}
    }
}

extension Bluesky.Atproto.Test.Unit {
    @Test
    func `a TID is 13 characters of base32-sortable: zero, a known moment, and the specification's examples`() {
        #expect(Bluesky.Atproto.TID(microseconds: 0, clock: 0).description == "2222222222222")
        #expect(Bluesky.Atproto.TID(microseconds: 1, clock: 0).description == "2222222222322")
        #expect(Bluesky.Atproto.TID(microseconds: (1 << 53) - 1, clock: 1023).description == "bzzzzzzzzzzzz")
        let moment = Bluesky.Atproto.TID(microseconds: 1_795_000_000_000_000, clock: 7)
        #expect(Bluesky.Atproto.TID(moment.description) == moment)
        #expect(moment.description < Bluesky.Atproto.TID(microseconds: 1_795_000_000_000_001, clock: 7).description)
        for valid in ["3jzfcijpj2z2a", "7777777777777", "3zzzzzzzzzzzz", "2222222222222"] {
            #expect(Bluesky.Atproto.TID(valid) != nil)
        }
        for invalid in ["3jzfcijpj2z21", "0000000000000", "3JZFCIJPJ2Z2A", "3jzfcijpj2z2aa", "3jzfcijpj2z2", "222", "3jzf-cij-pj2z-2a", "zzzzzzzzzzzzz", "kjzfcijpj2z2a"] {
            #expect(Bluesky.Atproto.TID(invalid) == nil)
        }
    }

    @Test
    func `a DID is did, a lowercase method and an identifier`() {
        #expect(Bluesky.Atproto.DID("did:plc:z72i7hdynmk6r22z27h6tvur")?.description == "did:plc:z72i7hdynmk6r22z27h6tvur")
        #expect(Bluesky.Atproto.DID("did:web:blueskyweb.xyz") != nil)
        for invalid in ["did:METHOD:val", "did:m123:val", "DID:method:val", "did:method:", "did:method:val/two", "did:method:val%", "plain", "did:method"] {
            #expect(Bluesky.Atproto.DID(invalid) == nil)
        }
    }

    @Test
    func `a session reads the account's own server from its DID document, whatever else the document holds`() throws {
        let reply = #"""
            {"accessJwt":"access","refreshJwt":"refresh","handle":"lantern.example","did":"did:plc:invented","emailConfirmed":true,
             "didDoc":{"@context":["https://www.w3.org/ns/did/v1"],"id":"did:plc:invented","alsoKnownAs":["at://lantern.example"],
             "service":[{"id":"#other","type":"X","serviceEndpoint":{"uri":"https://other.example"}},
             {"id":"#atproto_pds","type":"AtprotoPersonalDataServer","serviceEndpoint":"https://pds.example/"}]},"active":true}
            """#
        let session = try Bluesky.Atproto.Server.Session.coder.parse(reply)
        let did = Bluesky.Atproto.DID(unchecked: "did:plc:invented")
        #expect(session == .init(did: did, handle: "lantern.example", access: "access", refresh: "refresh", confirmed: true, server: "https://pds.example/"))
        #expect(session.origin.value == "https://pds.example")
        #expect(session.audience?.rawValue == "did:web:pds.example")
        let bare = try Bluesky.Atproto.Server.Session.coder.parse(#"{"accessJwt":"a","refreshJwt":"r","handle":"h.example","did":"did:plc:invented"}"#)
        #expect(bare.server == nil && bare.confirmed == nil)
        #expect(bare.origin == Bluesky.Atproto.Server.entry && bare.audience?.rawValue == "did:web:bsky.social")
        #expect(throws: JSON.Error.self) { try Bluesky.Atproto.Server.Session.coder.parse(#"{"refreshJwt":"r","handle":"h","did":"did:plc:x"}"#) }
    }

    @Test
    func `a blob reads from and writes to the JSON a record holds`() throws {
        var bytes: [UInt8] = []
        try Bluesky.Atproto.Repo.Blob.coder.serialize(blob, into: &bytes)
        let written = #"{"$type":"blob","ref":{"$link":"bafkreiinvented"},"mimeType":"video/mp4","size":4}"#
        #expect(String(decoding: bytes, as: UTF8.self) == written)
        #expect(try Bluesky.Atproto.Repo.Blob.coder.parse(written) == blob)
        #expect(try Bluesky.Atproto.Repo.Blob.coder.parse(#"{"ref":{"$link":"bafkreiinvented"},"mimeType":"video/mp4","size":4}"#) == blob)
    }

    @Test
    func `a DID document writes its server as the service the account's server reads`() throws {
        let coder = Bluesky.Atproto.Server.Session.Document.coder
        var bytes: [UInt8] = []
        try coder.serialize(.init(server: "https://pds.example/"), into: &bytes)
        let written = ##"{"service":[{"id":"#atproto_pds","type":"AtprotoPersonalDataServer","serviceEndpoint":"https://pds.example/"}]}"##
        #expect(String(decoding: bytes, as: UTF8.self) == written)
        #expect(try coder.parse(written) == .init(server: "https://pds.example/"))
        bytes = []
        try coder.serialize(.init(server: nil), into: &bytes)
        #expect(String(decoding: bytes, as: UTF8.self) == #"{"service":[]}"#)
        #expect(try coder.parse(##"{"service":[{"id":"#other","serviceEndpoint":"https://other.example"},1]}"##) == .init(server: nil))
        #expect(throws: JSON.Error.self) { try coder.parse("[]") }
    }
}
