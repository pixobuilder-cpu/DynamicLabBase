import { createPublicClient, createWalletClient, http, parseEther, parseAbi } from "viem";
import { privateKeyToAccount } from "viem/accounts";
import { base } from "viem/chains";

const CONTRACT = "0xe0E0b0636E191888ebDCC97cA49554252F74FC43";
const SEAPORT_1_6 = "0x0000000000000068F116a894984e2DB1123eB395";
const OPENSEA_CONDUIT = "0x1E0049783F008A0085193E00003D00cd54003c71";
const OPENSEA_CONDUIT_KEY = "0x0000007b02230091a7ed01230072f7006a004d60a8d4e71d599b8104250f0000";
const FEE_RECIPIENT = "0x0000a26b00c1F0DF003000390027140000fAa719";
const ZONE_BASE = "0x000056f7000000ece9003ca63978907a00ffd100";
const ZERO_ADDRESS = "0x0000000000000000000000000000000000000000";
const ZERO_BYTES32 = "0x0000000000000000000000000000000000000000000000000000000000000000";
const API_HOST = ["api", "opensea", "io"].join(".");

const account = privateKeyToAccount(process.env.PRIVATE_KEY);
const transport = http(process.env.BASE_RPC);
const publicClient = createPublicClient({ chain: base, transport });
const walletClient = createWalletClient({ account, chain: base, transport });

// 1. Approbation du Conduit officiel OpenSea
const nftAbi = parseAbi([
  "function isApprovedForAll(address owner, address operator) view returns (bool)",
  "function setApprovalForAll(address operator, bool approved)"
]);

if (!(await publicClient.readContract({
  address: CONTRACT,
  abi: nftAbi,
  functionName: "isApprovedForAll",
  args: [account.address, OPENSEA_CONDUIT]
}))) {
  console.log("Approbation du Conduit OpenSea en cours...");
  const hash = await walletClient.writeContract({
    address: CONTRACT,
    abi: nftAbi,
    functionName: "setApprovalForAll",
    args: [OPENSEA_CONDUIT, true]
  });
  await publicClient.waitForTransactionReceipt({ hash });
  console.log("Conduit OpenSea approuve !");
}

// 2. Recuperer le compteur Seaport du wallet
const seaportAbi = parseAbi(["function getCounter(address offerer) view returns (uint256)"]);
const counter = await publicClient.readContract({
  address: SEAPORT_1_6,
  abi: seaportAbi,
  functionName: "getCounter",
  args: [account.address]
});

// 3. Typage EIP-712 officiel Seaport 1.6
const domain = {
  name: "Seaport",
  version: "1.6",
  chainId: 8453,
  verifyingContract: SEAPORT_1_6
};

const types = {
  OrderComponents: [
    { name: "offerer", type: "address" },
    { name: "zone", type: "address" },
    { name: "offer", type: "OfferItem[]" },
    { name: "consideration", type: "ConsiderationItem[]" },
    { name: "orderType", type: "uint8" },
    { name: "startTime", type: "uint256" },
    { name: "endTime", type: "uint256" },
    { name: "zoneHash", type: "bytes32" },
    { name: "salt", type: "uint256" },
    { name: "conduitKey", type: "bytes32" },
    { name: "counter", type: "uint256" }
  ],
  OfferItem: [
    { name: "itemType", type: "uint8" },
    { name: "token", type: "address" },
    { name: "identifierOrCriteria", type: "uint256" },
    { name: "startAmount", type: "uint256" },
    { name: "endAmount", type: "uint256" }
  ],
  ConsiderationItem: [
    { name: "itemType", type: "uint8" },
    { name: "token", type: "address" },
    { name: "identifierOrCriteria", type: "uint256" },
    { name: "startAmount", type: "uint256" },
    { name: "endAmount", type: "uint256" },
    { name: "recipient", type: "address" }
  ]
};

const totalWei = parseEther("0.005");
const feeWei = (totalWei * 100n) / 10000n;
const sellerWei = totalWei - feeWei;
const startTime = BigInt(Math.floor(Date.now() / 1000) - 60);
const endTime = BigInt(Math.floor(Date.now() / 1000) + 30 * 86400);

// 4. Signer et poster les 50 listings sur OpenSea
for (let tokenId = 1; tokenId <= 50; tokenId++) {
  const salt = BigInt("0x" + crypto.randomUUID().replace(/-/g, ""));
  const message = {
    offerer: account.address,
    zone: ZONE_BASE,
    offer: [{
      itemType: 2,
      token: CONTRACT,
      identifierOrCriteria: BigInt(tokenId),
      startAmount: 1n,
      endAmount: 1n
    }],
    consideration: [
      {
        itemType: 0,
        token: ZERO_ADDRESS,
        identifierOrCriteria: 0n,
        startAmount: sellerWei,
        endAmount: sellerWei,
        recipient: account.address
      },
      {
        itemType: 0,
        token: ZERO_ADDRESS,
        identifierOrCriteria: 0n,
        startAmount: feeWei,
        endAmount: feeWei,
        recipient: FEE_RECIPIENT
      }
    ],
    orderType: 2,
    startTime,
    endTime,
    zoneHash: ZERO_BYTES32,
    salt,
    conduitKey: OPENSEA_CONDUIT_KEY,
    counter
  };

  const signature = await walletClient.signTypedData({
    domain,
    types,
    primaryType: "OrderComponents",
    message
  });

  const payload = {
    parameters: {
      ...message,
      offer: message.offer.map(o => ({
        ...o,
        identifierOrCriteria: o.identifierOrCriteria.toString(),
        startAmount: o.startAmount.toString(),
        endAmount: o.endAmount.toString()
      })),
      consideration: message.consideration.map(c => ({
        ...c,
        identifierOrCriteria: c.identifierOrCriteria.toString(),
        startAmount: c.startAmount.toString(),
        endAmount: c.endAmount.toString()
      })),
      startTime: startTime.toString(),
      endTime: endTime.toString(),
      salt: salt.toString(),
      counter: counter.toString()
    },
    signature,
    protocol_address: SEAPORT_1_6
  };

  const res = await fetch(`https://${API_HOST}/api/v2/orders/base/seaport/listings`, {
    method: "POST",
    headers: {
      "Content-Type": "application/json",
      "x-api-key": process.env.OPENSEA_API_KEY
    },
    body: JSON.stringify(payload)
  });

  if (res.ok) {
    console.log(`#${tokenId} / 50 liste a 0.005 ETH !`);
  } else {
    console.error(`Erreur #${tokenId}:`, await res.text());
    break;
  }
  await new Promise(r => setTimeout(r, 600));
}
