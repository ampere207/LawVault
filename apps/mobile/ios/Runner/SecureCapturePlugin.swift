import Flutter
import Foundation
import Security

/// Secure capture signing key (spec §12.1, P2.1): a non-exportable P-256 key in the Secure Enclave. The simulator has
/// no Secure Enclave, so there the key is a Keychain software key and is reported as SOFTWARE. Signatures are DER
/// ECDSA over SHA-256 (X9.62), the same format as Android. iOS gives no attestation chain here (App Attest is separate).
final class SecureCapturePlugin: NSObject, FlutterPlugin {
  static let channelName = "org.lawvault/secure_capture"
  static let defaultAlias = "lawvault-capture-p256"

  static func register(with registrar: FlutterPluginRegistrar) {
    let channel = FlutterMethodChannel(name: channelName, binaryMessenger: registrar.messenger())
    registrar.addMethodCallDelegate(SecureCapturePlugin(), channel: channel)
  }

  func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    let args = call.arguments as? [String: Any] ?? [:]
    let alias = args["alias"] as? String ?? Self.defaultAlias
    do {
      switch call.method {
      case "generateKey":
        try deleteKey(alias)
        let level = try generate(alias)
        result(try describe(alias, level: level))
      case "getPublicKey":
        result(findKey(alias) == nil ? nil : try describe(alias, level: storedLevel(alias)))
      case "getAttestationChain":
        result([String]())
      case "sign":
        guard let data = (args["data"] as? FlutterStandardTypedData)?.data else {
          return result(FlutterError(code: "BAD_ARGS", message: "data is required", details: nil))
        }
        guard let key = findKey(alias) else {
          return result(FlutterError(code: "NO_KEY", message: "No signing key; enrol this phone first.", details: nil))
        }
        var error: Unmanaged<CFError>?
        guard let sig = SecKeyCreateSignature(key, .ecdsaSignatureMessageX962SHA256, data as CFData, &error) else {
          throw error!.takeRetainedValue() as Error
        }
        result(FlutterStandardTypedData(bytes: sig as Data))
      case "deleteKey":
        try deleteKey(alias)
        result(nil)
      default:
        result(FlutterMethodNotImplemented)
      }
    } catch {
      result(FlutterError(code: "KEYCHAIN", message: error.localizedDescription, details: nil))
    }
  }

  private func tag(_ alias: String) -> Data { Data("org.lawvault.\(alias)".utf8) }

  private func generate(_ alias: String) throws -> String {
    var error: Unmanaged<CFError>?
    #if targetEnvironment(simulator)
      let enclave = false
    #else
      let enclave = true
    #endif
    var flags: SecAccessControlCreateFlags = []
    if enclave { flags.insert(.privateKeyUsage) }
    guard
      let access = SecAccessControlCreateWithFlags(
        kCFAllocatorDefault, kSecAttrAccessibleWhenUnlockedThisDeviceOnly, flags, &error)
    else { throw error!.takeRetainedValue() as Error }
    var attrs: [String: Any] = [
      kSecAttrKeyType as String: kSecAttrKeyTypeECSECPrimeRandom,
      kSecAttrKeySizeInBits as String: 256,
      kSecPrivateKeyAttrs as String: [
        kSecAttrIsPermanent as String: true,
        kSecAttrApplicationTag as String: tag(alias),
        kSecAttrAccessControl as String: access,
      ],
    ]
    if enclave { attrs[kSecAttrTokenID as String] = kSecAttrTokenIDSecureEnclave }
    guard SecKeyCreateRandomKey(attrs as CFDictionary, &error) != nil else {
      throw error!.takeRetainedValue() as Error
    }
    let level = enclave ? "SECURE_ENCLAVE" : "SOFTWARE"
    UserDefaults.standard.set(level, forKey: "lv.securityLevel.\(alias)")
    return level
  }

  private func storedLevel(_ alias: String) -> String {
    UserDefaults.standard.string(forKey: "lv.securityLevel.\(alias)") ?? "SOFTWARE"
  }

  private func findKey(_ alias: String) -> SecKey? {
    let query: [String: Any] = [
      kSecClass as String: kSecClassKey,
      kSecAttrApplicationTag as String: tag(alias),
      kSecAttrKeyType as String: kSecAttrKeyTypeECSECPrimeRandom,
      kSecReturnRef as String: true,
    ]
    var item: CFTypeRef?
    guard SecItemCopyMatching(query as CFDictionary, &item) == errSecSuccess, let item else { return nil }
    return (item as! SecKey)  // swiftlint:disable:this force_cast
  }

  private func deleteKey(_ alias: String) throws {
    let query: [String: Any] = [kSecClass as String: kSecClassKey, kSecAttrApplicationTag as String: tag(alias)]
    let status = SecItemDelete(query as CFDictionary)
    guard status == errSecSuccess || status == errSecItemNotFound else {
      throw NSError(domain: NSOSStatusErrorDomain, code: Int(status))
    }
  }

  /// SPKI PEM: the fixed ASN.1 prefix for an uncompressed P-256 point, then the 65-byte X9.63 key.
  private func describe(_ alias: String, level: String) throws -> [String: Any] {
    guard let key = findKey(alias), let pub = SecKeyCopyPublicKey(key) else {
      throw NSError(domain: "SecureCapture", code: 1, userInfo: [NSLocalizedDescriptionKey: "key not found"])
    }
    var error: Unmanaged<CFError>?
    guard let raw = SecKeyCopyExternalRepresentation(pub, &error) as Data? else {
      throw error!.takeRetainedValue() as Error
    }
    let prefix: [UInt8] = [
      0x30, 0x59, 0x30, 0x13, 0x06, 0x07, 0x2A, 0x86, 0x48, 0xCE, 0x3D, 0x02, 0x01,
      0x06, 0x08, 0x2A, 0x86, 0x48, 0xCE, 0x3D, 0x03, 0x01, 0x07, 0x03, 0x42, 0x00,
    ]
    let b64 = (Data(prefix) + raw).base64EncodedString(options: [.lineLength64Characters, .endLineWithLineFeed])
    return [
      "publicKeyPem": "-----BEGIN PUBLIC KEY-----\n\(b64)\n-----END PUBLIC KEY-----\n",
      "securityLevel": level,
      "attestationChain": [String](),
    ]
  }
}
