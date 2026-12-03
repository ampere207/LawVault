import { createFileRoute } from '@tanstack/react-router';
import { PageHeader } from '@/components/layout/PageHeader';
import { hasRole, useSession } from '@/features/auth/session';
import { DevicesSection, EnrollCodeDialog } from '@/features/devices/DevicesPanel';

export const Route = createFileRoute('/_app/devices')({ component: Page });

function Page() {
  const user = useSession((s) => s.user);
  const supervisor = hasRole(user, 'SUPERVISOR');
  return (
    <>
      <div className="flex flex-wrap items-end justify-between gap-4">
        <PageHeader eyebrow="Secure capture" title="Capture phones">
          {supervisor
            ? 'Phones enrolled by officers of your organisation. Each signs captures with a key held in its secure hardware.'
            : 'Your enrolled phones. A supervisor issues enrolment codes.'}
        </PageHeader>
        {supervisor && <EnrollCodeDialog />}
      </div>
      <DevicesSection />
    </>
  );
}
