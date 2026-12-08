// `make anchor-deploy`: deploys blockchain/anchor's LawVaultAnchor to Polygon Amoy with the wallet in infra/.env
// and writes the contract address to ANCHOR_CONTRACT there. The private key is read here and never printed.
// Refuses to deploy again while ANCHOR_CONTRACT is set (pass --force to replace it).
import { ContractFactory, JsonRpcProvider, Wallet, formatEther } from 'ethers';
import { readFileSync, writeFileSync } from 'node:fs';

const ENV = 'infra/.env';
const ARTIFACT = 'blockchain/anchor/out/LawVaultAnchor.sol/LawVaultAnchor.json';
const CHAIN_ID = 80002;

function envValue(text: string, key: string) {
  return new RegExp(`^${key}=(.*)$`, 'm')
    .exec(text)?.[1]
    ?.trim()
    .replace(/^["']|["']$/g, '');
}

async function main() {
  const text = readFileSync(ENV, 'utf8');
  const rpc = envValue(text, 'AMOY_RPC_URL');
  const key = envValue(text, 'ANCHOR_PRIVATE_KEY');
  const existing = envValue(text, 'ANCHOR_CONTRACT');
  if (!rpc || !key)
    throw new Error('AMOY_RPC_URL and ANCHOR_PRIVATE_KEY must be set in infra/.env');
  if (existing && !process.argv.includes('--force'))
    throw new Error(
      `ANCHOR_CONTRACT is already set (${existing}); pass --force to deploy a new one`,
    );
  const art = JSON.parse(readFileSync(ARTIFACT, 'utf8')) as {
    abi: unknown[];
    bytecode: { object: string };
  };
  const provider = new JsonRpcProvider(rpc, CHAIN_ID, { staticNetwork: true });
  const wallet = new Wallet(key.startsWith('0x') ? key : `0x${key}`, provider);
  const balance = await provider.getBalance(wallet.address);
  console.log(`deployer ${wallet.address}, balance ${formatEther(balance)} POL (Amoy testnet)`);
  if (balance === 0n) throw new Error('the deployer has no test POL; use the Amoy faucet');
  const factory = new ContractFactory(art.abi as never, art.bytecode.object, wallet);
  const c = await factory.deploy();
  const tx = c.deploymentTransaction();
  console.log(`deploy tx ${tx?.hash ?? '?'}; waiting for 2 confirmations…`);
  await tx?.wait(2);
  const address = (await c.getAddress()).toLowerCase();
  const owner = String(await c.getFunction('owner')()).toLowerCase();
  if (owner !== wallet.address.toLowerCase())
    throw new Error('deployed contract has an unexpected owner');
  const next = /^ANCHOR_CONTRACT=.*$/m.test(text)
    ? text.replace(/^ANCHOR_CONTRACT=.*$/m, `ANCHOR_CONTRACT=${address}`)
    : `${text.replace(/\n?$/, '\n')}ANCHOR_CONTRACT=${address}\n`;
  writeFileSync(ENV, next);
  console.log(`LawVaultAnchor deployed at ${address}`);
  console.log(`explorer: https://amoy.polygonscan.com/address/${address}`);
  console.log('ANCHOR_CONTRACT written to infra/.env; restart the API (make up) to use it.');
}

main().catch((e: unknown) => {
  // Error messages from ethers can include the request; keep only the first line, never the key.
  console.error(String((e as Error).message).split('\n')[0]);
  process.exit(1);
});
