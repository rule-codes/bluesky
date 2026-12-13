public import Bluesky
import IETF_RFC_9110

extension Bluesky.App.Video.API {
    public static func holding(of did: Bluesky.Atproto.DID, part: Cardinal = 5_242_880) -> Self {
        let memory = Bluesky.App.Video.Memory()
        return Self(
            limits: { _ throws(Bluesky.Failure) in
                Bluesky.App.Video.Limits(allowed: true, videos: 25, bytes: 10_737_418_240)
            },
            upload: { input throws(Bluesky.Failure) in
                guard input.upload.did == did else { throw .refused(.invalid("the token is not for \(input.upload.did)"), .unauthorized) }
                return await memory.prepared(size: Cardinal(UInt(input.video.count)))
            },
            start: { input throws(Bluesky.Failure) in
                let start = input.start
                guard start.size >= 1, start.size <= Bluesky.App.Embed.Video.limit else {
                    throw .refused(.invalid("the video is of \(start.size) bytes"), .badRequest)
                }
                let size = max(part, .one)
                return await memory.open(start.size, size)
            },
            send: { input throws(Bluesky.Failure) in
                try await memory.take(input.part, Cardinal(UInt(input.bytes.count)))
            },
            finish: { input throws(Bluesky.Failure) in
                try await memory.finish(input.end.id)
            },
            abort: { input throws(Bluesky.Failure) in
                await memory.abort(input.end.id)
            },
            job: { input throws(Bluesky.Failure) in
                try await memory.job(input.lookup.id)
            }
        )
    }
}
