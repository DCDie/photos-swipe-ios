import XCTest
@testable import PhotosSwipe

final class LocalizationTests: XCTestCase {
    private func bundle(_ language: String) throws -> Bundle {
        try XCTUnwrap(Bundle.main.path(forResource: language, ofType: "lproj").flatMap(Bundle.init(path:)))
    }

    func testKeysResolve() throws {
        let en = try bundle("en"), ru = try bundle("ru")
        XCTAssertEqual(String(localized: "Оставить", bundle: en), "Keep")
        XCTAssertEqual(String(localized: "Оставить", bundle: ru), "Оставить")
        XCTAssertEqual(String(localized: "\(5) в очереди", bundle: en), "5 left")
        XCTAssertEqual(String(localized: "\(5) в очереди", bundle: ru), "5 в очереди")
    }

    func testEnglishHasNoCyrillic() throws {
        let en = try bundle("en")
        for table in ["Localizable", "InfoPlist"] {
            let url = try XCTUnwrap(en.url(forResource: table, withExtension: "strings"))
            let strings = try XCTUnwrap(NSDictionary(contentsOf: url) as? [String: String])
            XCTAssertFalse(strings.isEmpty)
            for (key, value) in strings {
                XCTAssertNil(value.range(of: "\\p{Cyrillic}", options: .regularExpression), key)
            }
        }
    }
}
