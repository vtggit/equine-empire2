

import { expect } from 'chai';
import { ethers } from 'hardhat';

describe('Marketplace', function () {
  let marketplace: any;
  let owner: any;

  beforeEach(async function () {
    [owner] = await ethers.getSigners();
    const Marketplace = await ethers.getContractFactory('Marketplace');
    marketplace = await Marketplace.deploy();
    await marketplace.waitForDeployment();
  });

  it('should add balance', async function () {
    const amount = 100;
    await marketplace.connect(owner).addBalance(owner, amount);
    expect(await marketplace.getBalance(owner)).to.equal(amount);
  });
});

