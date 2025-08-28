

import { ethers } from 'ethers';

const config = {
  network: process.env.BLOCKCHAIN_NETWORK || 'mainnet',
  rpcUrl: process.env.BLOCKCHAIN_RPC_URL || 'https://mainnet.infura.io/v3/your-project-id',
  privateKey: process.env.BLOCKCHAIN_PRIVATE_KEY,
  contractAddress: process.env.BLOCKCHAIN_CONTRACT_ADDRESS,
};

export default config;

