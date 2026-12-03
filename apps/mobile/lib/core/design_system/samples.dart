// Clearly fictional sample data for the /dev/gallery route and golden tests only (spec §3.3 personas).
// Mirrors apps/web/src/lib/fixtures.ts so both galleries show the same items.
import 'package:lawvault_mobile/core/design_system/components/custody_chain.dart';
import 'package:lawvault_mobile/core/design_system/components/evidence_card.dart';
import 'package:lawvault_mobile/core/design_system/domain.dart';

const sampleHashA =
    '9f3a6b0c2d41e8f7a5c3b2e1d0f9a8b7c6d5e4f3a2b1c0d9e8f7a6b5c4d3c21e';
const sampleHashB =
    '9f3a6b0c2d41e8f7a5c3b2e1d0f9a8b7c6d5e4f3a2b1c0d9e8f7a6b5c4d3c21f';
const sampleHashC =
    '04d1e9b7aa6c3f5028e4b19d7c6a5f3e2d1c0b9a8f7e6d5c4b3a29180f7e6d5c';

TimeClaim at(String iso, TimeSource s, [double? unc]) =>
    TimeClaim(value: DateTime.parse(iso), source: s, uncertaintySec: unc);

final sampleEvidence = <EvidenceSummary>[
  EvidenceSummary(
    code: 'LV-EV-2026-000123',
    title: 'Toll plaza CCTV, lane 3 — 14:00–14:20',
    mediaType: MediaType.video,
    sha256: sampleHashA,
    integrity: IntegrityState.verified,
    provenance: const DeviceSigned(SecurityLevel.strongBox),
    capturedAt: at('2026-03-14T08:33:22Z', TimeSource.device, 2),
    holderOrg: OrgCode.fsl,
    sensitivity: Sensitivity.normal,
  ),
  const EvidenceSummary(
    code: 'LV-EV-2026-000124',
    title: 'Witness phone photo — skid marks',
    mediaType: MediaType.image,
    sha256: sampleHashB,
    integrity: IntegrityState.mismatch,
    provenance: WebUpload(),
    capturedAt: TimeClaim(value: null, source: TimeSource.exif),
    holderOrg: OrgCode.police,
    sensitivity: Sensitivity.restricted,
  ),
  EvidenceSummary(
    code: 'LV-EV-2026-000125',
    title: '112 call audio — first report',
    mediaType: MediaType.audio,
    sha256: sampleHashC,
    integrity: IntegrityState.pending,
    provenance: const Imported(),
    capturedAt: at('2026-03-14T08:41:05Z', TimeSource.external, 45),
    holderOrg: OrgCode.police,
    sensitivity: Sensitivity.sealed,
  ),
  EvidenceSummary(
    code: 'LV-EV-2026-000123-D01',
    title: 'Keyframe 00:12:41 — number plate',
    mediaType: MediaType.image,
    sha256: sampleHashC,
    integrity: IntegrityState.unavailable,
    provenance: const Derived('LV-EV-2026-000123'),
    capturedAt: at('2026-03-15T05:10:00Z', TimeSource.server, 0),
    holderOrg: OrgCode.court,
    sensitivity: Sensitivity.normal,
  ),
];

final sampleCustody = <CustodyItem>[
  CustodyLink(
    id: '1',
    type: 'REGISTERED',
    actorName: 'SI Ravi Kumar',
    actorOrg: OrgCode.police,
    at: at('2026-03-14T08:51:10Z', TimeSource.ledger),
    txId: '7c1e0b2a9f4d3e6a8b5c2d1e0f9a8b7c6d5e4f3a2b1c0d9e8f7a6b5c4d3e2f1a',
    summary: 'Captured on device LV-DEV-1a2b3c4d5e6f, hash verified on upload.',
  ),
  CustodyLink(
    id: '2',
    type: 'TRANSFER_INITIATED',
    actorName: 'Inspector Meera Rao',
    actorOrg: OrgCode.police,
    at: at('2026-03-14T11:02:44Z', TimeSource.ledger),
    txId: 'a41f9e2c7b3d5e8f0a1b2c3d4e5f60718293a4b5c6d7e8f9a0b1c2d3e4f5a6b7',
    summary: 'To FSL Mysuru for number-plate examination.',
    correction: (
      txId: 'c0ffee2c7b3d5e8f0a1b2c3d4e5f60718293a4b5c6d7e8f9a0b1c2d3e4f5a6b7',
      reason: 'recipient lab corrected from FSL Bengaluru',
    ),
  ),
  const CustodyGap(
    id: 'g1',
    between: 'between 14 Mar 2026, 16:32 IST and 15 Mar 2026, 09:05 IST',
  ),
  CustodyLink(
    id: '3',
    type: 'TRANSFER_ACCEPTED',
    actorName: 'Arjun Shetty',
    actorOrg: OrgCode.fsl,
    at: at('2026-03-15T03:35:19Z', TimeSource.ledger),
    txId: 'e9d8c7b6a5f4e3d2c1b0a9f8e7d6c5b4a3f2e1d0c9b8a7f6e5d4c3b2a1f0e9d8',
  ),
  CustodyLink(
    id: '4',
    type: 'COURT_ACKNOWLEDGED',
    actorName: 'Priya Menon',
    actorOrg: OrgCode.court,
    at: at('2026-04-02T06:15:00Z', TimeSource.ledger),
    txId: '0b1c2d3e4f5a6b7c8d9e0f1a2b3c4d5e6f7a8b9c0d1e2f3a4b5c6d7e8f9a0b1c',
  ),
];
