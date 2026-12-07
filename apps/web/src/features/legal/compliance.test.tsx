import type { ComplianceReport, Sec63Certificate } from '@lawvault/api-client-ts';
import { QueryClient, QueryClientProvider } from '@tanstack/react-query';
import { render, screen, within } from '@testing-library/react';
import userEvent from '@testing-library/user-event';
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest';
import { installApiAuth, useSession } from '@/features/auth/session';
import { AUTH_USER, mockApi } from '@/test-utils/api';
import { CompliancePanel } from './CompliancePanel';
import { Sec63Panel } from './Sec63Panel';

const CASE = '0193a1b2-0000-7000-8000-0000000000c1';
const EV = '0193a1b2-0000-7000-8000-0000000000e1';
const TASK = '0193a1b2-0000-7000-8000-0000000000a1';

function wrap(ui: React.ReactNode) {
  const client = new QueryClient({
    defaultOptions: { mutations: { retry: false }, queries: { retry: false } },
  });
  render(<QueryClientProvider client={client}>{ui}</QueryClientProvider>);
  return userEvent.setup();
}

beforeEach(() => {
  installApiAuth();
  useSession.setState({ status: 'signedIn', accessToken: 'access-1', user: AUTH_USER });
});
afterEach(() => vi.unstubAllGlobals());

const REPORT: ComplianceReport = {
  caseId: CASE,
  ruleSet: 'compliance-2026.12.1',
  evaluatedAt: '2026-12-08T09:00:00Z',
  summary: { blockers: 0, warnings: 1, info: 0, notEvaluated: 1, passed: 1 },
  notice: 'Procedural flags for review.',
  results: [
    {
      ruleId: 'R-BNSS105',
      title: 'Audio-video recording of search and seizure',
      severity: 'WARN',
      status: 'FLAG',
      legalRef: {
        citation: 'BNSS §105',
        act: 'BNSS',
        section: '105',
        subsection: null,
        title: 'Recording of search and seizure through audio-video electronic means',
        inCorpus: true,
        sourceKey: 'bnss-2023',
        versionNote: 'As enacted',
      },
      message: 'Completed search/seizure tasks with no video item linked as the recording.',
      remediation: 'Link the recording to the task.',
      findings: [
        {
          evidenceIds: [],
          taskIds: [TASK],
          detail: 'Task "Search the godown": 1 item(s) linked, none of them video',
        },
      ],
      verifiedByCounsel: false,
    },
    {
      ruleId: 'R-BNSS176',
      title: 'Forensic scene visit and videography',
      severity: 'INFO',
      status: 'NOT_EVALUATED',
      legalRef: {
        citation: 'BNSS §176(3)',
        act: 'BNSS',
        section: '176',
        subsection: '3',
        title: null,
        inCorpus: false,
        sourceKey: null,
        versionNote: null,
      },
      message: 'Needs a person to decide.',
      remediation: 'Decide whether it applies.',
      findings: [],
      verifiedByCounsel: false,
    },
    {
      ruleId: 'R-INT-FAIL',
      title: 'Failed integrity checks',
      severity: 'BLOCKER',
      status: 'PASS',
      legalRef: null,
      message: 'Items with a failed integrity check.',
      remediation: 'Escalate.',
      findings: [],
      verifiedByCounsel: false,
    },
  ],
};

describe('CompliancePanel', () => {
  it('shows the BNSS 105 warning with its task, the stored citation, and what to do', async () => {
    mockApi({ [`GET /cases/${CASE}/compliance`]: { status: 200, body: REPORT } });
    wrap(<CompliancePanel caseId={CASE} />);
    const row = (await screen.findByText('Audio-video recording of search and seizure')).closest(
      'li',
    );
    const r = within(row as HTMLElement);
    expect(r.getByText('Warning')).toBeInTheDocument();
    expect(r.getByText(/BNSS §105/)).toHaveTextContent('bnss-2023');
    expect(r.getByText(/Search the godown/)).toBeInTheDocument();
    expect(r.getByText(/rule not reviewed by counsel/)).toBeInTheDocument();
    expect(r.getByText('Link the recording to the task.')).toBeInTheDocument();
    // A rule the system cannot decide says so; a citation missing from the corpus is never filled in.
    expect(screen.getByText('Needs a person to decide')).toBeInTheDocument();
    expect(screen.getByText(/not in the loaded legal corpus/)).toBeInTheDocument();
    expect(screen.getByText('1 rule passed')).toBeInTheDocument();
  });
});

const CERT: Sec63Certificate = {
  evidenceId: EV,
  evidenceCode: 'LV-EV-2026-000001',
  part: 'A',
  template: {
    version: 'sec63-schedule-2023.1',
    reference: 'BSA 2023, THE SCHEDULE',
    sourceKey: 'bsa-2023',
    sourceSha256: 'a'.repeat(64),
    heading: ['THE SCHEDULE', 'CERTIFICATE'],
    title: 'PART A',
    filledBy: '(To be filled by the Party)',
    lines: ['I, {name} (Name), at {place}', '{hashAlgorithms}', 'HASH {hashValue}'],
  },
  fields: [
    {
      key: 'name',
      label: 'Name',
      type: 'text',
      required: true,
      options: null,
      requiredWhen: null,
      suggested: { text: 'Meera Iyer', ticks: null, source: 'Your LawVault account' },
    },
    {
      key: 'place',
      label: 'Place',
      type: 'text',
      required: true,
      options: null,
      requiredWhen: null,
      suggested: null,
    },
    {
      key: 'hashAlgorithms',
      label: 'Algorithm',
      type: 'multi',
      required: true,
      options: ['SHA1', 'SHA256'],
      requiredWhen: null,
      suggested: { text: null, ticks: ['SHA256'], source: 'LawVault hashes with SHA-256' },
    },
    {
      key: 'hashValue',
      label: 'HASH value/s',
      type: 'text',
      required: true,
      options: null,
      requiredWhen: null,
      suggested: { text: 'f'.repeat(64), ticks: null, source: 'Evidence register' },
    },
  ],
  context: [{ label: 'Capture time', value: 'Not recorded', source: 'Missing' }],
  latest: null,
  history: [],
  canEdit: true,
  notice: 'LawVault never signs.',
};

describe('Sec63Panel', () => {
  it('starts from the suggestions, holds back FINAL until required blanks are filled, then saves', async () => {
    const { calls } = mockApi({
      [`GET /evidence/${EV}/sec63/A`]: { status: 200, body: CERT },
      [`POST /evidence/${EV}/sec63/A`]: { status: 201, body: CERT },
    });
    const user = wrap(<Sec63Panel evidenceId={EV} />);
    expect(await screen.findByLabelText('Name')).toHaveValue('Meera Iyer');
    expect(screen.getByLabelText('SHA256')).toBeChecked();
    expect(
      screen.getByText(/Still needed before it can be marked ready to sign: Place/),
    ).toBeInTheDocument();
    const final = screen.getByRole('button', { name: 'Mark ready to sign' });
    expect(final).toBeDisabled();

    await user.type(screen.getByLabelText('Place'), 'Mysuru');
    expect(final).toBeEnabled();
    await user.click(final);
    const post = calls.find((c) => c.method === 'POST');
    expect(post?.headers.get('Idempotency-Key')).toBeTruthy();
    expect(post?.body).toEqual({
      fields: {
        text: { name: 'Meera Iyer', place: 'Mysuru', hashValue: 'f'.repeat(64) },
        ticks: { hashAlgorithms: ['SHA256'] },
      },
      status: 'FINAL',
      baseVersion: 0,
    });
  });

  it('is read-only for someone who cannot fill that part', async () => {
    mockApi({
      [`GET /evidence/${EV}/sec63/A`]: { status: 200, body: { ...CERT, canEdit: false } },
    });
    wrap(<Sec63Panel evidenceId={EV} />);
    expect(await screen.findByText(/You can read it but not change it/)).toBeInTheDocument();
    expect(screen.queryByRole('button', { name: 'Save draft' })).not.toBeInTheDocument();
    expect(screen.getByLabelText('SHA256')).toBeDisabled();
  });
});
