

import { IPFS } from 'ipfs-http-client';

class NFTService {
  private ipfs: IPFS;

  constructor() {
    this.ipfs = new IPFS({
      host: 'ipfs.io',
      port: 5001,
      protocol: 'https',
    });
  }

  async uploadMetadata(metadata: any): Promise<string> {
    const result = await this.ipfs.add(JSON.stringify(metadata));
    return result.path;
  }

  async getMetadata(ipfsHash: string): Promise<any> {
    const result = await this.ipfs.cat(ipfsHash);
    return JSON.parse(result);
  }
}

export default NFTService;

