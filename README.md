# Stacks Multi-Signature Vault

Enterprise-grade treasury management system with multi-signature approval requirements. Secure large fund holdings with distributed authorization to prevent single points of failure.

## Features

- Multi-Signature Security: Requires multiple approvals for withdrawals
- Flexible Threshold: Configurable approval requirements
- Signer Management: Add/remove authorized signers dynamically
- Proposal System: Democratic decision-making for fund allocation
- Audit Trail: Complete on-chain history of all proposals and approvals

## Architecture

The vault operates on a proposal-approval-execution workflow:
1. Authorized signers create withdrawal proposals
2. Other signers review and approve proposals
3. Once threshold is met, any signer can execute the proposal
4. Funds are transferred and proposal marked as executed

## Smart Contract Functions

### Administrative Functions
- `add-signer(signer)` - Add authorized signer (owner only)
- `remove-signer(signer)` - Remove signer (owner only)
- `set-threshold(new-threshold)` - Update approval threshold (owner only)

### Public Functions
- `deposit(amount)` - Deposit STX into vault
- `propose-withdrawal(recipient, amount, description)` - Create withdrawal proposal
- `approve-proposal(proposal-id)` - Approve existing proposal
- `execute-proposal(proposal-id)` - Execute approved proposal

### Read-Only Functions
- `get-proposal(proposal-id)` - Get proposal details
- `is-signer(address)` - Check if address is authorized signer
- `get-vault-balance()` - Get current vault balance
- `get-threshold()` - Get current approval threshold
- `has-approved(proposal-id, signer)` - Check if signer approved proposal

## Installation & Testing
```bash
git clone <repository>
cd stacks-multisig-vault
clarinet check
clarinet test
```

## Use Cases

- Corporate treasury management
- DAO fund management
- Partnership account control
- Investment fund operations
- Compliance-required multi-party approval

## License

MIT Licen