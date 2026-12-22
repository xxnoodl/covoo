import Foundation

/// Tracks sender evidence and the receiver's finalized archive result.
struct TakeDelivery {
    private(set) var interrupted = false
    private(set) var sentFrames: UInt64 = 0
    private(set) var unconfirmedSentFrames: UInt64 = 0
    private(set) var segmentsStarted: UInt64 = 0
    private(set) var finalSegmentAcknowledged = false
    private(set) var receiverContinuityVerified: Bool?
    private var segmentFrames: UInt64 = 0

    mutating func startSegment() {
        segmentsStarted += 1
        segmentFrames = 0
        finalSegmentAcknowledged = false
        receiverContinuityVerified = nil
    }

    mutating func sent(frames: UInt64) {
        sentFrames += frames
        segmentFrames += frames
    }

    mutating func interrupt() {
        interrupted = true
        unconfirmedSentFrames += segmentFrames
        segmentFrames = 0
        finalSegmentAcknowledged = false
        receiverContinuityVerified = nil
    }

    mutating func acknowledgeFinalSegment(continuityVerified: Bool?) {
        finalSegmentAcknowledged = true
        receiverContinuityVerified = continuityVerified
        segmentFrames = 0
    }

    func completed(senderDroppedFrames: UInt64, sendErrors: UInt64) -> Bool {
        finalSegmentAcknowledged && receiverContinuityVerified == true && !interrupted
            && senderDroppedFrames == 0 && sendErrors == 0
    }
}
