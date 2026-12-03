import * as grpc from '@grpc/grpc-js';
import { connect, hash, signers, type Contract, type Gateway } from '@hyperledger/fabric-gateway';
import { createPrivateKey } from 'node:crypto';
import { readdirSync, readFileSync } from 'node:fs';
import { join } from 'node:path';
import type { OrgCode } from '../../generated/prisma/client';
import { LedgerPort, LedgerUnavailable, ruleErrorIn, type Submitted } from './ports';

const MSP: Record<OrgCode, string> = { POLICE: 'PoliceMSP', FSL: 'FSLMSP', COURT: 'CourtMSP' };
const DOMAIN: Record<OrgCode, string> = {
  POLICE: 'police.lawvault.local',
  FSL: 'fsl.lawvault.local',
  COURT: 'court.lawvault.local',
};

export interface FabricOptions {
  cryptoDir: string;
  channel: string;
  chaincode: string;
  peers: Record<OrgCode, string>;
}

/**
 * Fabric Gateway client: one gRPC connection and app identity (User1, from cryptogen) per org, so a user's action is
 * submitted as their org (spec §9.2). Connections open lazily.
 */
export class FabricLedger extends LedgerPort {
  private readonly open = new Map<
    OrgCode,
    { client: grpc.Client; gateway: Gateway; contract: Contract }
  >();

  constructor(private readonly o: FabricOptions) {
    super();
  }

  private contract(org: OrgCode): Contract {
    const existing = this.open.get(org);
    if (existing) return existing.contract;
    const base = join(this.o.cryptoDir, 'peerOrganizations', DOMAIN[org]);
    const peer = `peer0.${DOMAIN[org]}`;
    const tlsCa = readFileSync(join(base, 'peers', peer, 'tls', 'ca.crt'));
    const user = join(base, 'users', `User1@${DOMAIN[org]}`, 'msp');
    const certDir = join(user, 'signcerts');
    const keyDir = join(user, 'keystore');
    const certFile = readdirSync(certDir)[0];
    const keyFile = readdirSync(keyDir)[0];
    if (!certFile || !keyFile) throw new LedgerUnavailable(`no app identity for ${org}`);
    const client = new grpc.Client(this.o.peers[org], grpc.credentials.createSsl(tlsCa), {
      'grpc.ssl_target_name_override': peer,
    });
    const gateway = connect({
      client,
      identity: { mspId: MSP[org], credentials: readFileSync(join(certDir, certFile)) },
      signer: signers.newPrivateKeySigner(createPrivateKey(readFileSync(join(keyDir, keyFile)))),
      hash: hash.sha256,
      evaluateOptions: () => ({ deadline: Date.now() + 5_000 }),
      endorseOptions: () => ({ deadline: Date.now() + 15_000 }),
      submitOptions: () => ({ deadline: Date.now() + 5_000 }),
      commitStatusOptions: () => ({ deadline: Date.now() + 60_000 }),
    });
    const contract = gateway.getNetwork(this.o.channel).getContract(this.o.chaincode);
    this.open.set(org, { client, gateway, contract });
    return contract;
  }

  private static translate(e: unknown): Error {
    const err = e as Error & { details?: Array<{ message?: string }> };
    const text = [err.message, ...(err.details ?? []).map((d) => d.message ?? '')].join('\n');
    return ruleErrorIn(text) ?? new LedgerUnavailable(err.message);
  }

  async submit(org: OrgCode, fn: string, arg: string): Promise<Submitted> {
    let contract: Contract;
    try {
      contract = this.contract(org);
    } catch (e) {
      throw new LedgerUnavailable((e as Error).message);
    }
    try {
      const commit = await contract.submitAsync(fn, { arguments: [arg] });
      const status = await commit.getStatus();
      if (!status.successful)
        throw new LedgerUnavailable(
          `transaction ${status.transactionId} failed validation (code ${status.code})`,
        );
      return {
        payload: Buffer.from(commit.getResult()).toString('utf8'),
        txId: status.transactionId,
        blockNumber: status.blockNumber,
      };
    } catch (e) {
      throw e instanceof LedgerUnavailable ? e : FabricLedger.translate(e);
    }
  }

  async evaluate(org: OrgCode, fn: string, arg: string): Promise<string> {
    try {
      const out = await this.contract(org).evaluateTransaction(fn, arg);
      return Buffer.from(out).toString('utf8');
    } catch (e) {
      throw FabricLedger.translate(e);
    }
  }

  override close(): Promise<void> {
    for (const { gateway, client } of this.open.values()) {
      gateway.close();
      client.close();
    }
    this.open.clear();
    return Promise.resolve();
  }
}
