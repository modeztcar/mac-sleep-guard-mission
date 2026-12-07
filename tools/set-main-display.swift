import CoreGraphics
import Foundation

// Make the first non-built-in online display the main one (origin 0,0),
// shifting every other display by the same offset to keep the arrangement.
var count: UInt32 = 0
CGGetOnlineDisplayList(0, nil, &count)
var ids = [CGDirectDisplayID](repeating: 0, count: Int(count))
CGGetOnlineDisplayList(count, &ids, &count)

for id in ids {
    print(id, CGDisplayIsBuiltin(id) != 0 ? "built-in" : "external",
          CGDisplayIsMain(id) != 0 ? "MAIN" : "", CGDisplayBounds(id))
}

guard let ext = ids.first(where: { CGDisplayIsBuiltin($0) == 0 }) else {
    print("no external display"); exit(1)
}
if CGDisplayIsMain(ext) != 0 { print("external already main"); exit(0) }

let o = CGDisplayBounds(ext).origin
var cfg: CGDisplayConfigRef?
CGBeginDisplayConfiguration(&cfg)
for id in ids {
    let b = CGDisplayBounds(id).origin
    CGConfigureDisplayOrigin(cfg, id, Int32(b.x - o.x), Int32(b.y - o.y))
}
let err = CGCompleteDisplayConfiguration(cfg, .permanently)
print("result:", err.rawValue)
for id in ids {
    print(id, CGDisplayIsMain(id) != 0 ? "MAIN" : "", CGDisplayBounds(id))
}
