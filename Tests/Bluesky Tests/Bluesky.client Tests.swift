#if HTTPClient
    import Bluesky
    import Bluesky_HTTP_Client
    import Bluesky_Test_Support
    import HTTP
    import HTTP_Client
    import HTTP_Client_Interface
    import HTTP_Router
    import HTTP_Router_Interface
    import IETF_RFC_9110
    import Synchronization
    import Testing

    extension Bluesky.Atproto.Server.Session {
        @Suite
        struct Test {
            @Suite
            struct Integration {}
        }
    }

    extension Bluesky.Atproto.Server.Session.Test.Integration {
        @Test
        func `a session opens at the entry, the account's calls go to its own server with the access token, and the video's to the service with its token`() async throws {
            let asked = Mutex<[HTTP.Router.Request]>([])
            let fake = Bluesky.API.served(.holding(.invented, password: "secret"))
            let network = HTTP.Client.answered { request in
                asked.withLock { $0.append(request) }
                return await fake(request)
            }
            let session = try await Bluesky.API(over: Bluesky.client(over: network)).server.session(.init(identifier: "invented.example", password: "secret"))
            let account = Bluesky.API(over: try Bluesky.client(session: session, over: network))
            let audience = try #require(session.audience)
            let token = try await account.server.token(.init(audience: audience, method: Bluesky.App.Video.bound))
            let service = Bluesky.API(over: try Bluesky.client(video: token, over: network))
            _ = try await service.video.limits()

            let requests = asked.withLock { $0 }
            #expect(
                requests.map { $0.target.reference ?? "" } == [
                    "https://bsky.social/xrpc/com.atproto.server.createSession",
                    "https://pds.example/xrpc/com.atproto.server.getServiceAuth?aud=did:web:pds.example&lxm=com.atproto.repo.uploadBlob",
                    "https://video.bsky.app/xrpc/app.bsky.video.getUploadLimits",
                ]
            )
            #expect(requests.map { $0.headers[.authorization].first?.text } == [nil, "Bearer access", "Bearer \(token.token)"])
        }
    }
#endif
