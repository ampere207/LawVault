package org.lawvault.lawvault_mobile

import android.os.Build
import android.security.keystore.KeyGenParameterSpec
import android.security.keystore.KeyInfo
import android.security.keystore.KeyProperties
import android.util.Base64
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.security.KeyFactory
import java.security.KeyPairGenerator
import java.security.KeyStore
import java.security.PrivateKey
import java.security.Signature
import java.security.cert.Certificate
import java.security.spec.ECGenParameterSpec

/**
 * Secure capture signing key (spec §12.1, P2.1): a non-exportable EC P-256 key in the Android Keystore, in StrongBox
 * when the phone has one, otherwise in the TEE. Dart only ever sees the public key, the attestation chain and
 * signatures. Signatures are DER-encoded ECDSA over SHA-256.
 */
class SecureCapturePlugin : FlutterPlugin, MethodChannel.MethodCallHandler {
    private lateinit var channel: MethodChannel
    private val keyStore: KeyStore by lazy { KeyStore.getInstance(STORE).apply { load(null) } }

    override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        channel = MethodChannel(binding.binaryMessenger, CHANNEL)
        channel.setMethodCallHandler(this)
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        channel.setMethodCallHandler(null)
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        try {
            val alias = call.argument<String>("alias") ?: DEFAULT_ALIAS
            when (call.method) {
                "generateKey" -> {
                    val challenge = call.argument<ByteArray>("challenge") ?: ByteArray(0)
                    generate(alias, challenge)
                    result.success(describe(alias))
                }
                "getPublicKey" -> result.success(if (keyStore.containsAlias(alias)) describe(alias) else null)
                "getAttestationChain" -> result.success(chainPem(alias))
                "sign" -> {
                    val data = call.argument<ByteArray>("data")
                        ?: return result.error("BAD_ARGS", "data is required", null)
                    val key = keyStore.getKey(alias, null) as? PrivateKey
                        ?: return result.error("NO_KEY", "No signing key; enrol this phone first.", null)
                    val s = Signature.getInstance("SHA256withECDSA")
                    s.initSign(key)
                    s.update(data)
                    result.success(s.sign())
                }
                "deleteKey" -> {
                    if (keyStore.containsAlias(alias)) keyStore.deleteEntry(alias)
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        } catch (e: Exception) {
            result.error("KEYSTORE", e.message ?: e.javaClass.simpleName, null)
        }
    }

    private fun spec(alias: String, challenge: ByteArray, strongBox: Boolean): KeyGenParameterSpec {
        val b = KeyGenParameterSpec.Builder(alias, KeyProperties.PURPOSE_SIGN)
            .setAlgorithmParameterSpec(ECGenParameterSpec("secp256r1"))
            .setDigests(KeyProperties.DIGEST_SHA256)
        if (challenge.isNotEmpty()) b.setAttestationChallenge(challenge)
        if (strongBox && Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) b.setIsStrongBoxBacked(true)
        return b.build()
    }

    private fun generate(alias: String, challenge: ByteArray) {
        if (keyStore.containsAlias(alias)) keyStore.deleteEntry(alias)
        val gen = KeyPairGenerator.getInstance(KeyProperties.KEY_ALGORITHM_EC, STORE)
        try {
            gen.initialize(spec(alias, challenge, strongBox = true))
            gen.generateKeyPair()
        } catch (e: Exception) {
            // No StrongBox on this phone (StrongBoxUnavailableException or a provider refusal): use the TEE. If the
            // TEE also fails, that error reaches Dart.
            if (keyStore.containsAlias(alias)) keyStore.deleteEntry(alias)
            gen.initialize(spec(alias, challenge, strongBox = false))
            gen.generateKeyPair()
        }
    }

    private fun securityLevel(alias: String): String {
        val key = keyStore.getKey(alias, null) as PrivateKey
        val info = KeyFactory.getInstance(key.algorithm, STORE).getKeySpec(key, KeyInfo::class.java)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            return when (info.securityLevel) {
                KeyProperties.SECURITY_LEVEL_STRONGBOX -> "STRONGBOX"
                KeyProperties.SECURITY_LEVEL_TRUSTED_ENVIRONMENT -> "TEE"
                else -> "SOFTWARE"
            }
        }
        @Suppress("DEPRECATION")
        return if (info.isInsideSecureHardware) "TEE" else "SOFTWARE"
    }

    private fun pem(type: String, der: ByteArray): String =
        "-----BEGIN $type-----\n" + Base64.encodeToString(der, Base64.NO_WRAP).chunked(64).joinToString("\n") +
            "\n-----END $type-----\n"

    private fun chainPem(alias: String): List<String> =
        (keyStore.getCertificateChain(alias) ?: emptyArray<Certificate>()).map { pem("CERTIFICATE", it.encoded) }

    private fun describe(alias: String): Map<String, Any> {
        val cert = keyStore.getCertificate(alias)
        return mapOf(
            "publicKeyPem" to pem("PUBLIC KEY", cert.publicKey.encoded),
            "securityLevel" to securityLevel(alias),
            "attestationChain" to chainPem(alias),
        )
    }

    companion object {
        const val CHANNEL = "org.lawvault/secure_capture"
        const val STORE = "AndroidKeyStore"
        const val DEFAULT_ALIAS = "lawvault-capture-p256"
    }
}
