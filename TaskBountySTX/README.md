# TaskBounty STX

A decentralized freelance task management platform built on the Stacks blockchain. TaskBounty enables teams to create bounty pools, onboard contributors, and distribute rewards for completed tasks transparently.

##  Features

- **Bounty Pool Creation**: Launch dedicated pools for different projects or task categories
- **Contributor Management**: Onboard freelancers and track their participation
- **Reward Distribution**: Split task rewards between contributors automatically
- **Earnings Tracking**: Monitor cumulative earnings for each contributor in real-time

## 📋 Contract Functions

### Public Functions

#### `launch-bounty-pool`
```clarity
(launch-bounty-pool (title (string-ascii 50)))
```
Creates a new bounty pool for managing freelance tasks. The creator becomes the initiator with full control.

#### `onboard-contributor`
```clarity
(onboard-contributor (pool-id uint) (worker principal))
```
Adds a new freelancer to your bounty pool. Only the pool initiator can onboard contributors.

#### `distribute-reward`
```clarity
(distribute-reward (pool-id uint) (reward-amount uint) (recipient principal))
```
Distributes task rewards between two contributors. The reward is split evenly.

### Read-Only Functions

#### `fetch-pool`
```clarity
(fetch-pool (pool-id uint))
```
Retrieves bounty pool information including title, initiator, and status.

#### `fetch-earnings`
```clarity
(fetch-earnings (pool-id uint) (worker principal))
```
Returns the cumulative earnings for a specific contributor in a pool.

#### `fetch-pool-counter`
```clarity
(fetch-pool-counter)
```
Returns the total number of bounty pools created.

##  Getting Started

1. Deploy the contract to Stacks blockchain
2. Launch your first bounty pool with `launch-bounty-pool`
3. Onboard freelancers using `onboard-contributor`
4. Distribute rewards as tasks are completed

##  Use Cases

- **Development Teams**: Manage open-source contribution bounties
- **Content Creation**: Reward writers, designers, and creators
- **Bug Bounty Programs**: Track security researcher rewards
- **Micro-task Platforms**: Coordinate small task completions

## 📊 How Earnings Work

When you distribute a reward:
- **Distributor**: Gets credited (reward amount - their share)
- **Recipient**: Gets debited for their share
- Positive balance = money earned
- Negative balance = money owed to pool

Example: Alice distributes 1000 STX reward with Bob
- Alice earnings: +500 STX
- Bob earnings: -500 STX

##  Security

- Only pool initiators can add contributors
- All transactions are immutable and transparent
- No single point of failure
