


const hre = require("hardhat");

async function main() {
  const marketplace = await hre.ethers.getContractAt("Marketplace", process.env.MARKETPLACE_ADDRESS);

  await hre.run("verify:address", {
    address: process.env.MARKETPLACE_ADDRESS,
    contract: "Marketplace",
  });
}

main()
  .then(() => process.exit(0))
  .catch((error) => {
    console.error(error);
    process.exit(1);
  });


