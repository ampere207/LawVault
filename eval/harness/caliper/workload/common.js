'use strict';

// Shared helpers for the E4 workloads. Every write uses synthetic ids and the reserved case code
// LV-CASE-9999-0004, so E4 transactions are easy to tell apart from application data on the ledger.
const { randomBytes, randomUUID } = require('node:crypto');
const fs = require('node:fs');
const path = require('node:path');
const { WorkloadModuleBase } = require('@hyperledger/caliper-core');

const CASE_CODE = 'LV-CASE-9999-0004';
const ACTOR_OFFICER = { userId: '00000000-0000-4000-8000-00000000e401', role: 'INVESTIGATOR' };
const ACTOR_SUPERVISOR = { userId: '00000000-0000-4000-8000-00000000e402', role: 'SUPERVISOR' };
const OUT = path.join(__dirname, '..', 'out');

/** Ids registered by this worker process, shared with later rounds of the same worker. */
const registered = [];

class Timed extends WorkloadModuleBase {
  async initializeWorkloadModule(
    workerIndex,
    totalWorkers,
    roundIndex,
    roundArguments,
    sutAdapter,
    sutContext,
  ) {
    await super.initializeWorkloadModule(
      workerIndex,
      totalWorkers,
      roundIndex,
      roundArguments,
      sutAdapter,
      sutContext,
    );
    this.samples = [];
    this.label = roundArguments.label;
  }

  /** Sends one request and keeps its latency and outcome for percentiles (Caliper reports only min/avg/max). */
  async send(request) {
    const res = await this.sutAdapter.sendRequests({
      invokerIdentity: 'police-user1',
      contractId: 'lawvault',
      ...request,
    });
    const r = Array.isArray(res) ? res[0] : res;
    this.samples.push({
      ok: r.IsCommitted() || (request.readOnly === true && r.GetStatus() === 'success'),
      ms: r.GetTimeFinal() - r.GetTimeCreate(),
      at: r.GetTimeCreate(),
    });
    return r;
  }

  async cleanupWorkloadModule() {
    fs.mkdirSync(OUT, { recursive: true });
    const file = path.join(OUT, `${this.label}-w${this.workerIndex}.json`);
    fs.writeFileSync(file, JSON.stringify(this.samples));
  }
}

const hex = () => randomBytes(32).toString('hex');

module.exports = {
  Timed,
  registered,
  hex,
  randomUUID,
  CASE_CODE,
  ACTOR_OFFICER,
  ACTOR_SUPERVISOR,
};
