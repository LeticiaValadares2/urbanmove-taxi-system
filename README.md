# UrbanMove Taxi Booking — educational prototype
Start Ganache GUI (RPC http://127.0.0.1:7545, at least four unlocked test accounts). Run `bash run.sh` in Git Bash or WSL on Windows (or Linux/macOS). Internet is required for dependencies and solc. Never use real funds or real personal data.

## Remix and MetaMask
1. Add Ganache as a custom network in MetaMask using the RPC URL and actual chain ID displayed by Ganache (often 1337). Import three disposable Ganache test keys for admin, passenger and driver; never reuse these keys elsewhere.
2. Open https://remix.ethereum.org, create UrbanMove.sol and paste the contract. Compile with Solidity 0.8.24 and Paris EVM target. Select Injected Provider / Browser Extension in Deploy & Run, confirm the Ganache network and deploy as admin.
3. As admin call verifyDriver(driver address,true). Switch to passenger; set Value to 1 ether and call book(driver address). Reset Value to 0 for all nonpayable functions. First ride ID is 0.
4. Switch to driver: accept(0), start(0), complete(0,600000000000000000). Switch to passenger: confirm(0). Read credits for both accounts. Withdraw separately as driver and passenger.
5. Create ride 1 and cancel before start. Create ride 2, accept and start, dispute as passenger, resolve as admin with a justified amount in wei. Withdraw credits. Check rides(id) and transaction logs after each operation.
6. Capture actual screenshots of compilation, deployment, verification, each state, credits, withdrawals, cancellation, dispute, resolution and rejected operations. Use a fresh deployment for the scripted tests; IDs may differ otherwise.

State codes: 0 Booked, 1 Accepted, 2 Started, 3 Completed, 4 Paid (credited), 5 Cancelled, 6 Disputed. Payment is credited automatically and withdrawn separately. Python uses unlocked local accounts, not MetaMask. The Remix demonstration uses MetaMask independently.

Limitations: no real taximeter integration, fiat conversion, production licence verification, timeouts, automated dispute adjudication, audited deployment or GDPR compliance guarantee. Ganache is a local simulator, not a decentralised production network. The admin can resolve disputes and must be governed. Test ether is not a real taxi fare. A production system requires regulated fare and payment integration, privacy review and independent security audit.
