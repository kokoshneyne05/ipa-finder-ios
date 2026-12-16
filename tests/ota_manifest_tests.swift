import Foundation

// No account, network or iPhone needed. From the upstream/v3+v4 checkout:
// swiftc ios/Sources/Models/TrustedOTAManifest.swift /path/to/ota_manifest_tests.swift -o /tmp/test-ota
// /tmp/test-ota
@main
private enum OTAUnitTests {
    static func main() throws {
        let direct = "https://iosapps.vercel.app/api/manifest?url=https%3A%2F%2Fexample.com%2Ftest.ipa%3Fkey%3Ddemo%252B%2526&id=com.example.Test&title=A%2BB&ver=1.0"
        let source = try TrustedOTAManifest.manifestURL(from: " \n\(direct)\n")
        precondition(source.absoluteString == direct, "Vercel manifest parameters changed")
        let installer = try TrustedOTAManifest.installerURL(for: source)
        let reposted = try TrustedOTAManifest.manifestURL(from: installer.absoluteString)
        precondition(reposted.absoluteString == direct, "nested URL query did not round-trip")
        let installerComponents = URLComponents(url: installer, resolvingAgainstBaseURL: false)!
        precondition(installerComponents.scheme == "itms-services")
        precondition(installerComponents.queryItems?.count == 2)

        for bad in [
            "",
            "http://example.com/manifest.plist",
            "https://example.com/archive.ipa",
            "https://alice:secret@example.com/manifest",
            "https://example.com/manifest#part",
            "https://127.0.0.1/manifest",
            "https://0x7f.0x0.0x0.0x1/manifest",
            "https://example.local/manifest",
            "https://[::1]/manifest",
            "https://example.com/a b",
            "file:///tmp/manifest.plist",
            "itms-services://bad.example?action=download-manifest&url=https%3A%2F%2Fexample.com%2Fmanifest",
            "itms-services://?action=install&url=https%3A%2F%2Fexample.com%2Fmanifest",
            "itms-services://?action=download-manifest&url=http%3A%2F%2Fexample.com%2Fmanifest",
            "itms-services://?action=download-manifest&url=https%3A%2F%2Fexample.com%2Fmanifest&url=https%3A%2F%2Fother.example%2Fmanifest",
            "https://example.com/manifest?x=\(String(repeating: "a", count: 8_192))",
        ] {
            requireRejection("manifest URL") { _ = try TrustedOTAManifest.manifestURL(from: bad) }
        }

        let alternateSource = try TrustedOTAManifest.manifestURL(from: "https://server.example.ts.net/verify")
        precondition(alternateSource.host == "server.example.ts.net")

        let package = "https://example.com/test.ipa?key=demo%2B%26"
        let preview = try TrustedOTAManifest.preview(fixture(package: package), from: source)
        precondition(preview.manifestHost == "iosapps.vercel.app")
        precondition(preview.packageHost == "example.com")
        precondition(preview.title == "OTA 测试")
        precondition(preview.bundleIdentifier == "com.example.Test")
        precondition(preview.installURL == installer)

        for plist in [
            Data(),
            Data("<html>redirect</html>".utf8),
            Data("<!DOCTYPE plist [<!ENTITY ext SYSTEM 'file:///tmp/fake'>]>".utf8),
            Data(repeating: 0x41, count: 65_537),
            try fixture(package: "http://example.com/test.ipa"),
            try fixture(package: "https://name:secret@example.com/test.ipa"),
            try fixture(package: package, bundleID: "com.example.Test\n"),
            try fixture(package: package, icon: "http://example.com/icon.png"),
            try fixture(package: package, extraPackage: true),
            try fixture(package: package, extraApp: true),
        ] {
            requireRejection("manifest content") { _ = try TrustedOTAManifest.preview(plist, from: source) }
        }
        print("OTA URL, XML and privacy preconditions passed.")
    }

    private static func requireRejection(_ label: String, _ operation: () throws -> Void) {
        do {
            try operation()
            preconditionFailure("Accepted an invalid \(label)")
        } catch is TrustedOTAManifest.Problem {
            return
        } catch {
            preconditionFailure("Unexpected error from \(label): \(error)")
        }
    }

    private static func fixture(
        package: String,
        bundleID: String = "com.example.Test",
        icon: String = "https://example.com/icon.png",
        extraPackage: Bool = false,
        extraApp: Bool = false
    ) throws -> Data {
        var assets = [
            ["kind": "software-package", "url": package],
            ["kind": "display-image", "url": icon],
        ]
        if extraPackage {
            assets.append(["kind": "software-package", "url": package])
        }
        let item: [String: Any] = [
            "assets": assets,
            "metadata": ["kind": "software", "title": "OTA 测试", "bundle-identifier": bundleID],
        ]
        return try PropertyListSerialization.data(
            fromPropertyList: ["items": extraApp ? [item, item] : [item]],
            format: .xml,
            options: 0
        )
    }
}
