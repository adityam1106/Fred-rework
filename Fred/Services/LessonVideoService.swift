import AVFoundation
import Foundation

protocol LessonVideoServicing {
    func makePlayer(for lesson: MoneyLesson) -> AVPlayer?
}

struct LessonVideoService: LessonVideoServicing {
    func makePlayer(for lesson: MoneyLesson) -> AVPlayer? {
        _ = lesson
        return nil
    }
}
