## Signed arm64 APK

```text
$ keytool -printcert -jarfile releases/1.0.1+2/app-arm64-v8a-release.apk
Signer #1:

Certificate #1:
Owner: CN=Daniyal, O=Reading Tracker, C=KZ
Issuer: CN=Daniyal, O=Reading Tracker, C=KZ
Serial number: e07fd95523ec3dab
Valid from: Tue Dec 01 16:46:32 GMT+05:00 2026 until: Sat Apr 18 16:46:32 GMT+05:00 2054
Certificate fingerprints:
	 SHA1: B4:A8:BD:59:CA:7A:64:A6:53:E1:CE:05:16:9B:46:84:F5:36:BD:62
	 SHA256: DE:60:D1:B1:12:41:FB:7F:CB:5E:13:26:7D:DD:D2:8C:F0:E4:DE:0F:B4:D8:8D:A5:84:FC:8B:61:F0:10:B0:9F
Signature algorithm name: SHA384withRSA
Subject Public Key Algorithm: 2048-bit RSA key
Version: 3

$ apksigner verify --print-certs app-arm64-v8a-release.apk
Signer #1 certificate DN: CN=Daniyal, O=Reading Tracker, C=KZ
Signer #1 certificate SHA-256 digest: de60d1b11241fb7fcb5e13267dddd28cf0e4de0fb4d88da584fc8b61f010b09f
```

APK SHA-256: `cb13e201f6ee78b8286fe6f0466f4c5f10fc013758651cc7205a7dec6b6015ec`.
Size: 18048717 bytes; Dart symbols: `releases/1.0.1+2/symbols/`.
