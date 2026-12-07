// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {LawVaultAnchor} from "../src/LawVaultAnchor.sol";

/// Foundry cheatcodes used here (a subset of forge-std Vm; no external dependency).
interface Vm {
    function prank(address) external;
    function expectRevert(bytes calldata) external;
    function expectEmit(bool, bool, bool, bool) external;
}

contract LawVaultAnchorTest {
    Vm constant vm = Vm(address(uint160(uint256(keccak256("hevm cheat code")))));
    LawVaultAnchor a;
    bytes32 constant ROOT = keccak256("root-1");

    event Anchored(uint64 indexed batchId, bytes32 indexed root, uint64 fromBlock, uint64 toBlock, uint64 eventCount);

    function setUp() public {
        a = new LawVaultAnchor();
    }

    function test_ownerIsDeployer() public view {
        require(a.owner() == address(this), "owner");
    }

    function test_anchorStoresRootAndEmits() public {
        vm.expectEmit(true, true, false, true);
        emit Anchored(1, ROOT, 10, 20, 7);
        a.anchor(1, ROOT, 10, 20, 7);
        require(a.roots(1) == ROOT, "root stored");
        require(a.roots(2) == bytes32(0), "other batch empty");
    }

    function test_onlyOwner() public {
        vm.prank(address(0xBEEF));
        vm.expectRevert(bytes("not owner"));
        a.anchor(1, ROOT, 1, 2, 1);
        require(a.roots(1) == bytes32(0), "nothing stored");
    }

    function test_noOverwrite() public {
        a.anchor(1, ROOT, 1, 2, 1);
        vm.expectRevert(bytes("exists"));
        a.anchor(1, keccak256("other"), 1, 2, 1);
        require(a.roots(1) == ROOT, "first root kept");
    }

    function test_emptyRootRefused() public {
        vm.expectRevert(bytes("empty root"));
        a.anchor(1, bytes32(0), 1, 2, 1);
    }
}
