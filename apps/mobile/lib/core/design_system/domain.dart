// Presentation-level types for design-system components (spec §8). API models arrive from the generated
// Dart client (openapi-generator dart-dio) from P1.1 — never hand-write DTOs.

enum TimeSource { device, server, tsa, ledger, exif, manual, external }

/// A time is a claim with a source and uncertainty (spec §8.3). [value] is null when missing.
class TimeClaim {
  const TimeClaim({
    required this.value,
    required this.source,
    this.uncertaintySec,
    this.note,
  });

  final DateTime? value;
  final TimeSource source;
  final double? uncertaintySec;
  final String? note;
}

enum IntegrityState { verified, pending, mismatch, unavailable, unverified }

enum OrgCode { police, fsl, court }

enum SecurityLevel { strongBox, tee, secureEnclave, software }

sealed class Provenance {
  const Provenance();
}

class DeviceSigned extends Provenance {
  const DeviceSigned(this.securityLevel);
  final SecurityLevel securityLevel;
}

class WebUpload extends Provenance {
  const WebUpload();
}

class Derived extends Provenance {
  const Derived(this.fromCode);
  final String fromCode;
}

class Imported extends Provenance {
  const Imported();
}

enum Sensitivity { normal, restricted, sealed }

enum MediaType { image, video, audio, document, log, iot, other }

enum TruthLevel { observed, suggested, confirmed, rejected, missing }
