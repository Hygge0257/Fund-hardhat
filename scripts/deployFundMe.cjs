
const { ethers } = require("hardhat")

async function main() {
    const FundMe = await ethers.getContractFactory("FundMe")
    console.log("Deploying FundMe...")
    const fundMe = await FundMe.deploy()
    await fundMe.waitForDeployment()
    console.log("FundMe deployed to:", fundMe.target)

    // console.log("Waitting for 5 confirmations");
    // const deployTx = fundMe.deploymentTransaction();
    // console.log("Deployment transaction hash:", deployTx.hash);
    // const txReceipt = await deployTx.wait(5); // 等待3个区块确认
    // console.log("Transaction confirmed in block:", txReceipt.blockNumber);
    // await verifyFundMe(fundMe.target, [10])

    // // Verify the deployment on Etherscan
    // await hre.run("verify:verify", {
    //     address: fundMe.target,
    // });
     if (network.name !== "hardhat" && process.env.ETHERSCAN_API_KEY) {
        console.log("Waiting for block confirmations before verification...");
        await fundMe.deployTransaction.wait(5); // wait a few blocks
        try {
            await hre.run("verify:verify", {
                address: fundMe.address,
                constructorArguments: [],
            });
            console.log("Verified on Etherscan");
        } catch (err) {
            console.log("Etherscan verification failed:", err.message || err);
        }
    }

}

main().then(() => process.exit(0)).catch((error) => {
    console.error(error)
    process.exit(1)
})