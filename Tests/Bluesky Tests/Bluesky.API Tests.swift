import Bluesky
import Bluesky_Test_Support
import Byte
import HTTP
import HTTP_Router
import HTTP_Router_Interface
import IETF_RFC_9110
import Interface
import Interface_Test_Support
import Testing

extension Bluesky.API {
    @Suite
    struct Test {
        @Suite
        struct Unit {}

        @Suite
        struct Integration {}
    }
}

extension Bluesky.API.Test.Unit {
    static let did = Bluesky.Atproto.DID(unchecked: "did:plc:invented")

    @Test
    func `a session is opened with the identifier and the password as JSON`() throws {
        let call = Bluesky.API.Call.server(.session(.init(identifier: "lantern.example", password: "abcd-efgh-ijkl-mnop")))
        let request = try Bluesky.API.router.request(for: call)

        #expect(request.method == .post)
        #expect(request.target.reference == "/xrpc/com.atproto.server.createSession")
        #expect(text(request.content) == #"{"identifier":"lantern.example","password":"abcd-efgh-ijkl-mnop"}"#)
        #expect(try Bluesky.API.Laws.reads(call))
    }

    @Test
    func `a token is asked with its audience, its end and its method in the query`() throws {
        let audience = Bluesky.Atproto.DID(unchecked: "did:web:pds.example")
        let call = Bluesky.API.Call.server(.token(.init(audience: audience, expiry: 1_795_001_800, method: Bluesky.App.Video.bound)))
        let request = try Bluesky.API.router.request(for: call)

        #expect(request.method == .get)
        #expect(request.target.reference == "/xrpc/com.atproto.server.getServiceAuth?aud=did:web:pds.example&exp=1795001800&lxm=com.atproto.repo.uploadBlob")
        #expect(try Bluesky.API.Laws.reads(call))
        #expect(try Bluesky.API.Laws.reads(.server(.token(.init(audience: audience)))))
    }

    @Test
    func `a post is created at its key with its record as JSON`() throws {
        let post = try #require(Bluesky.App.Feed.Post(text: "A lantern.", created: try moment))
        let call = Bluesky.API.Call.repo(.create(.init(repo: Self.did, key: key, record: post)))
        let request = try Bluesky.API.router.request(for: call)

        #expect(request.method == .post)
        #expect(request.target.reference == "/xrpc/com.atproto.repo.createRecord")
        #expect(
            text(request.content)
                == #"{"repo":"did:plc:invented","collection":"app.bsky.feed.post","rkey":"\#(key)","#
                + #""record":{"$type":"app.bsky.feed.post","text":"A lantern.","createdAt":"2026-12-09T17:56:40Z"}}"#
        )
        #expect(try Bluesky.API.Laws.reads(call))
    }

    @Test
    func `a record is found by its repository, collection and key in the query`() throws {
        let call = Bluesky.API.Call.repo(.find(.init(repo: Self.did, key: key)))
        let request = try Bluesky.API.router.request(for: call)

        #expect(request.method == .get)
        #expect(request.target.reference == "/xrpc/com.atproto.repo.getRecord?repo=did:plc:invented&collection=app.bsky.feed.post&rkey=\(key)")
        #expect(try Bluesky.API.Laws.reads(call))
    }

    @Test
    func `the video service is asked for the limits, and a whole video goes as mp4 with the account and its name in the query`() throws {
        let limits = try Bluesky.API.router.request(for: .video(.limits()))
        #expect(limits.method == .get && limits.target.reference == "/xrpc/app.bsky.video.getUploadLimits")
        #expect(try Bluesky.API.Laws.reads(.video(.limits())))

        let call = Bluesky.API.Call.video(.upload(.init(did: Self.did, name: "film (9-16).mp4"), [1, 2, 3].map(Byte.init(bitPattern:))))
        let request = try Bluesky.API.router.request(for: call)
        #expect(request.method == .post)
        #expect(request.target.reference?.hasPrefix("/xrpc/app.bsky.video.uploadVideo?did=did:plc:invented&name=film") == true)
        #expect(request.headers[.contentType].first?.text == "video/mp4")
        #expect(request.content == [1, 2, 3].map(Byte.init(bitPattern:)))
        #expect(try Bluesky.API.Laws.reads(call))
    }

    @Test
    func `an upload in parts starts with the file as JSON, sends each part as octets, and ends by its id`() throws {
        let start = Bluesky.API.Call.video(.start(.init(size: 4, name: "film.mp4", width: 1080, height: 1920)))
        let started = try Bluesky.API.router.request(for: start)
        #expect(started.target.reference == "/xrpc/app.bsky.video.startUpload")
        #expect(text(started.content) == #"{"sizeBytes":4,"mimeType":"video/mp4","name":"film.mp4","width":1080,"height":1920}"#)
        #expect(try Bluesky.API.Laws.reads(start))

        let part = Bluesky.API.Call.video(.send(.init(id: "u1", number: 2), [3, 4].map(Byte.init(bitPattern:))))
        let sent = try Bluesky.API.router.request(for: part)
        #expect(sent.method == .post && sent.target.reference == "/xrpc/app.bsky.video.uploadPart?jobId=u1&partNumber=2")
        #expect(sent.headers[.contentType].first?.text == "application/octet-stream")
        #expect(try Bluesky.API.Laws.reads(part))

        for (call, method) in [(Bluesky.API.Call.video(.finish(.init(id: "u1"))), "finishUpload"), (.video(.abort(.init(id: "u1"))), "abortUpload")] {
            let request = try Bluesky.API.router.request(for: call)
            #expect(request.method == .post && request.target.reference == "/xrpc/app.bsky.video.\(method)")
            #expect(text(request.content) == #"{"jobId":"u1"}"#)
            #expect(try Bluesky.API.Laws.reads(call))
        }

        let job = Bluesky.API.Call.video(.job(.init(id: "j1")))
        #expect(try Bluesky.API.router.request(for: job).target.reference == "/xrpc/app.bsky.video.getJobStatus?jobId=j1")
        #expect(try Bluesky.API.Laws.reads(job))
    }
}

extension Bluesky.API.Test.Integration {
    static let session = Bluesky.Atproto.Server.Session.invented

    @Test
    func `the root built over the served fake opens a session, sends a video in parts and posts it once`() async throws {
        let bluesky = Bluesky.API(sending: Bluesky.API.served(.holding(Self.session, password: "secret", part: 2)))

        #expect(try await bluesky.server.session(.init(identifier: "invented.example", password: "secret")) == Self.session)
        await #expect(throws: Bluesky.Failure.refused(.authentication, .unauthorized)) {
            try await bluesky.server.session(.init(identifier: "invented.example", password: "wrong"))
        }
        let parts = try await bluesky.video.start(.init(size: 3, name: "film.mp4"))
        #expect(parts.count == 2 && parts.size == 2)
        try await bluesky.video.send(.init(id: parts.id, number: 1), [1, 2].map(Byte.init(bitPattern:)))
        try await bluesky.video.send(.init(id: parts.id, number: 2), [3].map(Byte.init(bitPattern:)))
        let finished = try await bluesky.video.finish(.init(id: parts.id)).job
        #expect(finished.state == .created && finished.blob == nil)
        let prepared = try await bluesky.video.job(.init(id: finished.id)).job
        let video = try #require(prepared.blob)
        #expect(prepared.state == .completed && video.size == 3)

        let post = try #require(Bluesky.App.Feed.Post(text: "A film.", created: try moment, video: .init(video: video)))
        await #expect(throws: Bluesky.Failure.refused(.missing, .badRequest)) {
            try await bluesky.repo.find(.init(repo: Self.session.did, key: key))
        }
        let record = try await bluesky.repo.create(.init(repo: Self.session.did, key: key, record: post))
        #expect(record.uri == "at://did:plc:invented/app.bsky.feed.post/\(key)")
        #expect(try await bluesky.repo.find(.init(repo: Self.session.did, key: key)) == record)
        await #expect(throws: Bluesky.Failure.refused(.invalid("Record already exists"), .badRequest)) {
            try await bluesky.repo.create(.init(repo: Self.session.did, key: key, record: post))
        }
    }

    @Test
    func `a refusal without JSON keeps its status, and a part that does not fit the plan is refused`() async throws {
        let gateway = Bluesky.API(sending: { _ in HTTP.Router.Response(status: .badGateway, headers: [], content: Array("down".utf8).map(Byte.init(bitPattern:))) })
        await #expect(throws: Bluesky.Failure.refused(Bluesky.Error(), .badGateway)) {
            try await gateway.video.limits()
        }
        let bluesky = Bluesky.API(sending: Bluesky.API.served(.holding(Self.session, password: "secret", part: 2)))
        let parts = try await bluesky.video.start(.init(size: 3, name: "film.mp4"))
        await #expect(throws: Bluesky.Failure.self) {
            try await bluesky.video.send(.init(id: parts.id, number: 2), [3, 4].map(Byte.init(bitPattern:)))
        }
        try await bluesky.video.abort(.init(id: parts.id))
        await #expect(throws: Bluesky.Failure.self) {
            try await bluesky.video.finish(.init(id: parts.id))
        }
    }

    @Test
    func `a call sent through the answer equals the implementation called directly`() async {
        let bluesky = Bluesky.API.holding(Self.session, password: "secret")
        let server = Interface.Path<Bluesky.API, Bluesky.API>.root.appending(Bluesky.API.Structure.server.self)
        let repo = Interface.Path<Bluesky.API, Bluesky.API>.root.appending(Bluesky.API.Structure.repo.self)

        #expect(await Bluesky.API.Laws.answers(Bluesky.Atproto.Server.API.Session.self, .init(.init(identifier: "invented.example", password: "secret")), at: server, as: bluesky))
        #expect(await Bluesky.API.Laws.answers(Bluesky.Atproto.Server.API.Session.self, .init(.init(identifier: "invented.example", password: "no")), at: server, as: bluesky))
        #expect(await Bluesky.API.Laws.answers(Bluesky.Atproto.Repo.API.Find.self, .init(.init(repo: Self.session.did, key: key)), at: repo, as: bluesky))
    }

    @Test
    func `the recording double of the root records each call as the root's call`() async throws {
        let recording = Interface.Recording<Bluesky.API.Call>()
        let bluesky = Bluesky.API(answering: Interface.Recorded(Bluesky.API.holding(Self.session, password: "secret"), in: recording))

        _ = try await bluesky.video.limits()
        _ = try await bluesky.server.session(.init(identifier: "invented.example", password: "secret"))

        #expect(recording.calls == [.video(.limits()), .server(.session(.init(identifier: "invented.example", password: "secret")))])
    }
}
