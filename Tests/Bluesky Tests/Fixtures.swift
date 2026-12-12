import Bluesky
import Byte

func text(_ bytes: [Byte]?) -> String {
    String(decoding: (bytes ?? []).map(\.bitPattern), as: UTF8.self)
}

var moment: IETF.RFC.`3339`.DateTime {
    get throws(IETF.RFC.`3339`.DateTime.Error) { try IETF.RFC.`3339`.DateTime("2026-12-09T17:56:40Z") }
}

let blob = Bluesky.Atproto.Repo.Blob(link: "bafkreiinvented", type: "video/mp4", size: 4)

let key = Bluesky.Atproto.TID(microseconds: 1_796_838_700_000_000, clock: 5)
