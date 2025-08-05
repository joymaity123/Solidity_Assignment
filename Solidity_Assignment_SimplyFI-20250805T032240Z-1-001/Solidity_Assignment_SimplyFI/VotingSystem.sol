// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract VotingSystem {
    address public admin;
    uint public registrationDeadline = 1720915200; // 14 July 2024 00:00:00 GMT

    mapping(address => bool) public isRegistered;
    mapping(address => bool) public hasVoted;
    mapping(address => bool) public isBlacklisted;
    mapping(string => uint) public votes;

    mapping(address => string) public voterChoice;

    constructor() {
        admin = msg.sender;
    }

    modifier onlyBeforeDeadline() {
        require(block.timestamp < registrationDeadline, "Registration closed");
        _;
    }

    modifier notBlacklisted() {
        require(!isBlacklisted[msg.sender], "Blacklisted");
        _;
    }

    function register() external onlyBeforeDeadline {
        require(!isRegistered[msg.sender], "Already registered");
        isRegistered[msg.sender] = true;
    }

    function vote(string memory candidate) external notBlacklisted {
        require(isRegistered[msg.sender], "Not registered");

        if (hasVoted[msg.sender]) {
            string memory previousVote = voterChoice[msg.sender];
            votes[previousVote] -= 1;

            isBlacklisted[msg.sender] = true;
            hasVoted[msg.sender] = false;
        } else {
            votes[candidate] += 1;
            hasVoted[msg.sender] = true;
            voterChoice[msg.sender] = candidate;
        }
    }

    function getVotes(string memory candidate) external view returns (uint) {
        return votes[candidate];
    }

    function checkStatus(address voter) external view returns (
        bool registered,
        bool voted,
        bool blacklisted,
        string memory choice
    ) {
        return (
            isRegistered[voter],
            hasVoted[voter],
            isBlacklisted[voter],
            voterChoice[voter]
        );
    }
}