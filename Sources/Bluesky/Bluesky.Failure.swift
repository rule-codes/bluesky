public import IETF_RFC_9110

extension Bluesky {
    @frozen public enum Failure: Swift.Error, Hashable, Sendable {
        case refused(Bluesky.Error, IETF.RFC.`9110`.Status)
        case unreachable
        case unreadable
    }
}
