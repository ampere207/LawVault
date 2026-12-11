'use strict';

// GetEvidence (evaluate, no ordering) on items this worker registered.
const { Timed, registered } = require('./common');

let i = 0;

class Query extends Timed {
  async submitTransaction() {
    if (!registered.length)
      throw new Error('no registered item to query: run the register rounds first');
    i = (i + 1) % registered.length;
    await this.send({
      contractFunction: 'GetEvidence',
      contractArguments: [registered[i]],
      readOnly: true,
    });
  }
}

module.exports.createWorkloadModule = () => new Query();
