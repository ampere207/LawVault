// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

/// @title LawVault public anchor (spec §9.8)
/// @notice Stores the Merkle root of each batch of LawVault ledger events, so anyone can check an inclusion proof
///         against a public chain. A root shows the events existed when it was anchored; it says nothing about
///         whether evidence content is true.
contract LawVaultAnchor {
    address public immutable owner;

    event Anchored(uint64 indexed batchId, bytes32 indexed root, uint64 fromBlock, uint64 toBlock, uint64 eventCount);

    mapping(uint64 => bytes32) public roots;

    constructor() {
        owner = msg.sender;
    }

    /// @notice Write-once: a batch id can be anchored exactly once, by the owner.
    function anchor(uint64 batchId, bytes32 root, uint64 fromBlock, uint64 toBlock, uint64 eventCount) external {
        require(msg.sender == owner, "not owner");
        require(roots[batchId] == bytes32(0), "exists");
        require(root != bytes32(0), "empty root");
        roots[batchId] = root;
        emit Anchored(batchId, root, fromBlock, toBlock, eventCount);
    }
}
