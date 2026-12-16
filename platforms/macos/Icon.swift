import Foundation
import CoreGraphics
import ImageIO
import UniformTypeIdentifiers

func chunk(_ type: String, _ payload: Data) -> Data {
    var length = UInt32(payload.count + 8).bigEndian
    return Data(type.utf8) + withUnsafeBytes(of: &length) { Data($0) } + payload
}
var payload = Data()
for (n,tags) in [(16,["icp4","ic11"]),(32,["icp5","ic12"]),(128,["ic07","ic13"]),(256,["ic08","ic14"]),(512,["ic09","ic10"])] {
    for scale in [1,2] {
        let size = n * scale
        let ctx = CGContext(data:nil,width:size,height:size,bitsPerComponent:8,bytesPerRow:0,
            space:CGColorSpaceCreateDeviceRGB(),bitmapInfo:CGImageAlphaInfo.premultipliedLast.rawValue)!
        let factor = CGFloat(size)/48
        ctx.scaleBy(x:factor,y:factor)
        ctx.setFillColor(CGColor(red:0.19,green:0.31,blue:0.91,alpha:1))
        ctx.addPath(CGPath(roundedRect:CGRect(x:4,y:4,width:40,height:40),cornerWidth:10,cornerHeight:10,transform:nil))
        ctx.fillPath()
        ctx.setFillColor(CGColor(gray:1,alpha:1))
        for shape in [[[9,34],[21,13],[28,13],[16,34]],[[20,34],[26,24],[32,34]],[[28,21],[31,15],[40,34],[34,34]]] {
            ctx.addLines(between:shape.map { CGPoint(x:$0[0],y:48-$0[1]) })
            ctx.fillPath()
        }
        let image = NSMutableData()
        let file = CGImageDestinationCreateWithData(image, UTType.png.identifier as CFString,1,nil)!
        CGImageDestinationAddImage(file,ctx.makeImage()!,nil)
        precondition(CGImageDestinationFinalize(file))
        payload.append(chunk(tags[scale-1],image as Data))
    }
}
try chunk("icns",payload).write(to:URL(fileURLWithPath:CommandLine.arguments[1]))
