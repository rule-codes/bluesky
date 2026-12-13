public import Bluesky
import IETF_RFC_9110
import Synchronization

extension Bluesky.App.Video.API {
    public static func holding(of did: Bluesky.Atproto.DID, part: Cardinal = 5_242_880) -> Self {
        let held = Bluesky.Held(Bluesky.App.Video.Memory())
        return Self(
            limits: { _ throws(Bluesky.Failure) in
                Bluesky.App.Video.Limits(allowed: true, videos: 25, bytes: 10_737_418_240)
            },
            upload: { input throws(Bluesky.Failure) in
                guard input.upload.did == did else { throw .refused(.invalid("the token is not for \(input.upload.did)"), .unauthorized) }
                return held.value.withLock { held in held.prepared(size: Cardinal(UInt(input.video.count))) }
            },
            start: { input throws(Bluesky.Failure) in
                let start = input.start
                guard start.size >= 1, start.size <= Bluesky.App.Embed.Video.limit else {
                    throw .refused(.invalid("the video is of \(start.size) bytes"), .badRequest)
                }
                let size = max(part, .one)
                return held.value.withLock { held in held.open(start.size, size) }
            },
            send: { input throws(Bluesky.Failure) in
                try held.value.withLock { held throws(Bluesky.Failure) in try held.take(input.part, Cardinal(UInt(input.bytes.count))) }
            },
            finish: { input throws(Bluesky.Failure) in
                try held.value.withLock { held throws(Bluesky.Failure) in try held.finish(input.end.id) }
            },
            abort: { input throws(Bluesky.Failure) in
                held.value.withLock { held in held.uploads[input.end.id] = nil }
            },
            job: { input throws(Bluesky.Failure) in
                try held.value.withLock { held throws(Bluesky.Failure) in try held.job(input.lookup.id) }
            }
        )
    }
}
