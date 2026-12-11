'use strict';

// InitiateTransfer Police -> FSL by a supervisor (no approval needed, spec §11.3) on items this worker registered
// in the earlier rounds. Each item is transferred at most once; the transfer stays pending (nobody accepts).
const { Timed, registered, ACTOR_SUPERVISOR } = require('./common');

class Transfer extends Timed {
  async submitTransaction() {
    const id = registered.shift();
    if (!id) throw new Error('no registered item left to transfer: run the register rounds first');
    const req = {
      idempotencyKey: `e4-tr-${id}`,
      actor: ACTOR_SUPERVISOR,
      evidenceId: id,
      toOrg: 'FSL',
      reason: 'E4 synthetic load test',
    };
    await this.send({
      contractFunction: 'InitiateTransfer',
      contractArguments: [JSON.stringify(req)],
      readOnly: false,
    });
    this.done = this.done || [];
    this.done.push(id);
  }

  async cleanupWorkloadModule() {
    // Transferred items stay readable for the query rounds.
    registered.push(...(this.done || []));
    await super.cleanupWorkloadModule();
  }
}

module.exports.createWorkloadModule = () => new Transfer();
