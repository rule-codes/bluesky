#if HTTPClient
    public import Bluesky
    public import HTTP
    public import HTTP_Client
    public import IETF_RFC_9110

    extension Bluesky {
        public static func client(over client: HTTP.Client) -> HTTP.Client {
            client.origin(Bluesky.Atproto.Server.entry)
        }

        public static func client(
            session: Bluesky.Atproto.Server.Session,
            over client: HTTP.Client
        ) throws(IETF.RFC.`9110`.Field.Error) -> HTTP.Client {
            try client.origin(session.origin).bearer(session.access)
        }

        public static func client(
            video token: Bluesky.Atproto.Server.Token,
            over client: HTTP.Client
        ) throws(IETF.RFC.`9110`.Field.Error) -> HTTP.Client {
            try client.origin(Bluesky.App.Video.origin).bearer(token.token)
        }

        public static func client(video client: HTTP.Client) -> HTTP.Client {
            client.origin(Bluesky.App.Video.origin)
        }
    }
#endif
