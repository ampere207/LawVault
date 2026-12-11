'use strict';

// RegisterEvidence: one new synthetic item per transaction (hashes are random, no content exists).
const { Timed, registered, hex, randomUUID, CASE_CODE, ACTOR_OFFICER } = require('./common');

let counter = 0;

class Register extends Timed {
  async submitTransaction() {
    counter += 1;
    const id = randomUUID();
    // Evidence codes LV-EV-9999-<worker><pid-derived><counter>: unique per run, never issued by the API.
    const code = `LV-EV-9999-${String(this.workerIndex)}${String(process.pid % 1000).padStart(3, '0')}${String(counter).padStart(6, '0')}`;
    const req = {
      idempotencyKey: `e4-reg-${id}`,
      actor: ACTOR_OFFICER,
      id,
      code,
      caseCode: CASE_CODE,
      sha256: hex(),
      ciphertextSha256: hex(),
      locators: [`e4://synthetic/${id}`],
      mediaType: 'DOCUMENT',
      mimeType: 'application/octet-stream',
      sizeBytes: 1024,
      source: 'WEB_UPLOAD',
    };
    const r = await this.send({
      contractFunction: 'RegisterEvidence',
      contractArguments: [JSON.stringify(req)],
      readOnly: false,
    });
    if (r.IsCommitted()) registered.push(id);
  }
}

module.exports.createWorkloadModule = () => new Register();
