


import { NFTService } from './nftService';
import { ethers } from 'ethers';

class SyncService {
  private nftService: NFTService;

  constructor() {
    this.nftService = new NFTService();
  }

  async syncNFT(nftId: string, metadata: any) {
    const ipfsHash = await this.nftService.uploadMetadata(metadata);
    // Call blockchain contract to update with ipfsHash
    const contract = new ethers.Contract(
      process.env.CONTRACT_ADDRESS,
      process.env.CONTRACT_ABI,
      new ethers.providers.JsonRpcProvider(process.env.RPC_URL)
    );
    await contract.updateNFT(nftId, ipfsHash);
  }

  async getNFTMetadata(nftId: string) {
    // Get IPFS hash from blockchain
    const contract = new ethers.Contract(
      process.env.CONTRACT_ADDRESS,
      process.env.CONTRACT_ABI,
      new ethers.providers.JsonRpcProvider(process.env.RPC_URL)
    );
    const ipfsHash = await contract.getNFTMetadata(nftId);
    return this.nftService.getMetadata(ipfsHash);
  }
}

export default SyncService;


