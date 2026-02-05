## Foundry

**Foundry is a blazing fast, portable and modular toolkit for Ethereum application development written in Rust.**

Foundry consists of:

-   **Forge**: Ethereum testing framework (like Truffle, Hardhat and DappTools).
-   **Cast**: Swiss army knife for interacting with EVM smart contracts, sending transactions and getting chain data.
-   **Anvil**: Local Ethereum node, akin to Ganache, Hardhat Network.
-   **Chisel**: Fast, utilitarian, and verbose solidity REPL.

## Documentation

https://book.getfoundry.sh/

## Usage

### Build

```shell
$ forge build
```

### Test

```shell
$ forge test
```

### Format

```shell
$ forge fmt
```

### Gas Snapshots

```shell
$ forge snapshot
```

### Anvil

```shell
$ anvil
```

### Deploy

```shell
$ forge script script/Counter.s.sol:CounterScript --rpc-url <your_rpc_url> --private-key <your_private_key>
```

### Cast

```shell
$ cast <subcommand>
```

### Help

```shell
$ forge --help
$ anvil --help
$ cast --help
```

CredChain — On-Chain Credibility, Off-Chain Intelligence

CredChain is a blockchain-based credibility and rewards system that transforms off-chain user behavior into a privacy-preserving on-chain credibility score, enabling transparent, tamper-proof rewards across Web3 platforms.

Built for PayLoad’26 – OnChain Rewards (Ethereum Track).

 Problem Statement

Traditional financial credibility systems:

Rely on centralized authorities

Exclude students, first-time users, and digitally active individuals

Expose sensitive user data

Are slow, opaque, and non-portable

There is no trust-minimized, on-chain credibility layer that:

Preserves privacy

Works across platforms

Enables real-time rewards

 Solution Overview

CredChain introduces a decentralized credibility layer where:

User behavior is analyzed off-chain

A credibility score is generated and cryptographically signed

Only the final score is stored on-chain

Smart contracts enforce reward eligibility

This ensures:

Privacy

Transparency

Tamper-resistance

Instant reward validation

System Architecture
User Wallet Activity & Behavior (Off-chain)
        ↓
AI / Rule-Based Scoring Engine
        ↓ (Signed Message)
CredScore Smart Contract (Ethereum / Sepolia)
        ↓
On-Chain Credibility Score
        ↓
Rewards & Benefits Unlock

Why this design?

Raw user data is never stored on-chain

Blockchain guarantees trust and immutability

Off-chain intelligence allows scalability and flexibility

 Privacy-First Design

No personal or behavioral data stored on-chain

Only signed credibility scores are recorded

Prevents data leakage and profiling

Complies with real-world data protection expectations

Smart Contract Design
Core Contract: CredScore.sol

Responsibilities:

Store credibility scores per address

Verify authorized score updates

Enforce trust boundaries (oracle/issuer-based)

Key features:

Immutable credibility history

Only authorized entities can update scores

Fully transparent and verifiable on-chain

 Rewards Logic

Credibility scores map directly to reward tiers:

Score Range	Tier	Rewards Access
80 – 100	Gold	Premium perks
60 – 79	Silver	Standard perks
< 60	Basic	No rewards

Smart contracts ensure:

Automatic enforcement

No manual intervention

No favoritism

Frontend (User Interface)

The CredChain UI allows users to:

Connect their wallet

View their on-chain credibility score

Simulate behavior-based score updates

See real-time reward eligibility

The UI interacts directly with deployed smart contracts on Sepolia.

Demo Flow (Hackathon)

User connects wallet

Initial credibility score is fetched from blockchain

Off-chain behavior analysis is simulated

Signed score update is submitted

Smart contract updates score

Rewards eligibility updates instantly

This demo simulates real-world AI/oracle behavior while showcasing the complete trust flow.

Tech Stack
Blockchain

Solidity

Foundry

Ethereum (Sepolia testnet)

Frontend

React.js

Ethers.js

MetaMask

Off-Chain (Conceptual)

AI / Rule-based scoring engine

Signed message verification

 Why Blockchain?

CredChain uses blockchain to:

Ensure credibility scores cannot be tampered with

Provide transparent verification for partners

Enable cross-platform trust portability

Remove centralized control over reputation systems


Real-World Use Cases:

DeFi lending platforms

Gaming & betting ecosystems

Fintech reward programs

Web3 identity & reputation systems

Student & first-time user onboarding

Future Scope

Integration with decentralized oracles (Chainlink)

Multi-chain support (L2s, EVM chains)

Zero-knowledge proofs for enhanced privacy

Partner-based reward redemption APIs

DAO-governed credibility parameters

Conclusion

CredChain demonstrates how off-chain intelligence + on-chain trust can create a fair, transparent, and privacy-preserving credibility system.

It lays the foundation for a universal Web3 reputation layer.

 Author

Shiva Nageshwar
Blockchain Developer | Aspiring Smart Contract Engineer
B.Tech Student | Web3 Enthusiast