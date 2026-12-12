public import HTTP
public import HTTP_Router_Interface
public import Interface

extension Bluesky {
    @Interface
    @frozen public struct API: API.Interface, Sendable {
        public protocol Interface {
            var server: Bluesky.Atproto.Server.API { get }
            var repo: Bluesky.Atproto.Repo.API { get }
            var video: Bluesky.App.Video.API { get }
        }
    }
}

extension Bluesky.API: HTTP.Interface {}
