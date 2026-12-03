import { motion, useReducedMotion } from 'motion/react';
import { tokens } from '@lawvault/design-tokens';
import { cn } from '@/lib/cn';
import type { IntegrityState } from '@/lib/domain';

export const INTEGRITY_LABEL: Record<IntegrityState, string> = {
  VERIFIED: 'Verified — matches the registered hash',
  PENDING: 'Verification pending',
  MISMATCH: 'Hash mismatch — escalated',
  UNAVAILABLE: 'Storage unavailable — not checked',
  UNVERIFIED: 'Not yet verified',
};

const SHORT_LABEL: Record<IntegrityState, string> = {
  VERIFIED: 'Verified',
  PENDING: 'Pending',
  MISMATCH: 'Mismatch',
  UNAVAILABLE: 'Unavailable',
  UNVERIFIED: 'Unverified',
};

const SIZE_PX = { sm: 20, md: 32, lg: 64, xl: 120 } as const;
const EASE_OUT = tokens.motion.easing.out as unknown as [number, number, number, number];
const SEAL_MS = tokens.motion.duration.seal;

export interface IntegritySealProps {
  state: IntegrityState;
  size?: keyof typeof SIZE_PX;
  /** Play the 600 ms stamp when first shown as VERIFIED. */
  stamp?: boolean;
  /** Show the text label next to the seal. */
  withLabel?: boolean;
  className?: string;
}

/** Circular integrity seal (docs/design-system.md#integrityseal). Verified ≠ truthful: it means unchanged since registration. */
export function IntegritySeal({
  state,
  size = 'md',
  stamp = false,
  withLabel = false,
  className,
}: IntegritySealProps) {
  const reduce = useReducedMotion();
  const px = SIZE_PX[size];
  const play = stamp && state === 'VERIFIED';

  return (
    <span className={cn('inline-flex items-center gap-2', className)}>
      <svg
        role="img"
        aria-label={`Integrity: ${INTEGRITY_LABEL[state]}`}
        width={px}
        height={px}
        viewBox="0 0 100 100"
        className="shrink-0 overflow-visible"
        data-state={state}
      >
        <title>{INTEGRITY_LABEL[state]}</title>
        {play && !reduce && (
          <motion.circle
            cx="50"
            cy="50"
            r="46"
            fill="none"
            className="stroke-brand-brass"
            strokeWidth="3"
            initial={{ scale: 0.9, opacity: 0.8 }}
            animate={{ scale: 1.45, opacity: 0 }}
            transition={{
              duration: SEAL_MS / 1000,
              delay: (SEAL_MS * 0.55) / 1000,
              ease: EASE_OUT,
            }}
            style={{ transformOrigin: '50px 50px' }}
          />
        )}
        <motion.g
          initial={
            play ? (reduce ? { opacity: 0 } : { scale: 1.6, rotate: -14, opacity: 0 }) : false
          }
          animate={{ scale: 1, rotate: 0, opacity: 1 }}
          transition={{ duration: SEAL_MS / 1000, ease: EASE_OUT }}
          style={{ transformOrigin: '50px 50px' }}
        >
          <SealArt state={state} reduce={!!reduce} />
        </motion.g>
      </svg>
      {withLabel && (
        <span className="text-body-s font-medium text-text-primary">{SHORT_LABEL[state]}</span>
      )}
    </span>
  );
}

function Ticks({ r, count, className }: { r: number; count: number; className: string }) {
  return (
    <g className={className}>
      {Array.from({ length: count }, (_, i) => {
        const a = (i / count) * Math.PI * 2;
        const x1 = 50 + Math.cos(a) * (r - 3);
        const y1 = 50 + Math.sin(a) * (r - 3);
        const x2 = 50 + Math.cos(a) * r;
        const y2 = 50 + Math.sin(a) * r;
        return (
          <line key={i} x1={x1} y1={y1} x2={x2} y2={y2} strokeWidth="1.6" strokeLinecap="round" />
        );
      })}
    </g>
  );
}

function SealArt({ state, reduce }: { state: IntegrityState; reduce: boolean }) {
  switch (state) {
    case 'VERIFIED':
      return (
        <>
          <circle
            cx="50"
            cy="50"
            r="46"
            className="fill-bg-raised stroke-brand-brass"
            strokeWidth="6"
          />
          <circle
            cx="50"
            cy="50"
            r="46"
            fill="none"
            className="stroke-brand-brass-soft"
            strokeWidth="1.2"
            strokeDasharray="40 250"
            strokeDashoffset="-150"
            opacity="0.8"
          />
          <Ticks r={40} count={36} className="stroke-brand-brass" />
          <circle
            cx="50"
            cy="50"
            r="30"
            className="stroke-state-verified fill-state-verified/15"
            strokeWidth="2.5"
          />
          <path
            d="M37 51 L46 60 L64 40"
            fill="none"
            className="stroke-state-verified"
            strokeWidth="7"
            strokeLinecap="round"
            strokeLinejoin="round"
          />
          <path
            d="M37 49.5 L46 58.5 L64 38.5"
            fill="none"
            className="stroke-text-primary"
            strokeWidth="1.2"
            strokeLinecap="round"
            strokeLinejoin="round"
            opacity="0.35"
          />
        </>
      );
    case 'PENDING':
      return (
        <>
          <circle cx="50" cy="50" r="46" className="fill-bg-raised" />
          <g
            style={
              reduce
                ? undefined
                : { animation: 'lv-spin 2.4s linear infinite', transformOrigin: '50px 50px' }
            }
          >
            <circle
              cx="50"
              cy="50"
              r="46"
              fill="none"
              className="stroke-state-pending"
              strokeWidth="5"
              strokeDasharray="10 8"
              strokeLinecap="round"
            />
          </g>
          <circle
            cx="50"
            cy="50"
            r="30"
            fill="none"
            className="stroke-line-strong"
            strokeWidth="2"
          />
          {[38, 50, 62].map((x, i) => (
            <circle
              key={x}
              cx={x}
              cy="50"
              r="4.5"
              className="fill-state-pending"
              style={
                reduce ? undefined : { animation: `lv-pulse 1.2s ${i * 0.2}s ease-in-out infinite` }
              }
            />
          ))}
        </>
      );
    case 'MISMATCH':
      return (
        <>
          <circle
            cx="50"
            cy="50"
            r="46"
            className="fill-bg-raised stroke-state-mismatch"
            strokeWidth="6"
          />
          <circle
            cx="50"
            cy="50"
            r="30"
            className="stroke-state-mismatch fill-state-mismatch/15"
            strokeWidth="2.5"
          />
          <path
            d="M52 2 L44 24 L56 38 L42 56 L58 70 L48 98"
            fill="none"
            className="stroke-bg-base"
            strokeWidth="5"
            strokeLinejoin="bevel"
          />
          <path
            d="M52 2 L44 24 L56 38 L42 56 L58 70 L48 98"
            fill="none"
            className="stroke-state-mismatch"
            strokeWidth="1.2"
            strokeLinejoin="bevel"
          />
          <rect x="66" y="34" width="7" height="20" rx="3.5" className="fill-state-mismatch" />
          <circle cx="69.5" cy="63" r="4" className="fill-state-mismatch" />
        </>
      );
    case 'UNAVAILABLE':
      return (
        <>
          <circle
            cx="50"
            cy="50"
            r="46"
            className="fill-bg-raised stroke-state-unavailable"
            strokeWidth="4"
            strokeDasharray="1 7"
            strokeLinecap="round"
          />
          <path
            d="M33 62 h34 a10 10 0 0 0 0 -20 a14 14 0 0 0 -27 -3 a11 11 0 0 0 -7 23 z"
            fill="none"
            className="stroke-state-unavailable"
            strokeWidth="4"
            strokeLinejoin="round"
          />
          <line
            x1="28"
            y1="28"
            x2="72"
            y2="72"
            className="stroke-state-unavailable"
            strokeWidth="4"
            strokeLinecap="round"
          />
        </>
      );
    case 'UNVERIFIED':
      return (
        <>
          <circle
            cx="50"
            cy="50"
            r="46"
            fill="none"
            className="stroke-line-strong"
            strokeWidth="4"
          />
          <circle
            cx="50"
            cy="50"
            r="30"
            fill="none"
            className="stroke-line-strong"
            strokeWidth="2"
            strokeDasharray="4 5"
          />
          <line
            x1="40"
            y1="50"
            x2="60"
            y2="50"
            className="stroke-text-tertiary"
            strokeWidth="4"
            strokeLinecap="round"
          />
        </>
      );
  }
}
