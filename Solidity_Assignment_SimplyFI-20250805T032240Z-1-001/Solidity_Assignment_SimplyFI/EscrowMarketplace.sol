// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract EscrowMarketplace {
    address public admin;

    constructor() {
        admin = msg.sender;
    }

    struct Item {
        string name;
        address payable seller;
        address payable buyer;
        uint price;
        bool isSold;
        bool isConfirmed;
        bool disputed;
    }

    mapping(string => Item) public items;

    modifier onlyAdmin() {
        require(msg.sender == admin, "Only admin");
        _;
    }

    modifier onlyBuyer(string memory itemName) {
        require(items[itemName].buyer == msg.sender, "Only buyer can call");
        _;
    }

    modifier onlySeller(string memory itemName) {
        require(items[itemName].seller == msg.sender, "Only seller can call");
        _;
    }

    function listItem(string memory itemName, uint price) external {
        require(items[itemName].seller == address(0), "Item already listed");
        items[itemName] = Item({
            name: itemName,
            seller: payable(msg.sender),
            buyer: payable(address(0)),
            price: price,
            isSold: false,
            isConfirmed: false,
            disputed: false
        });
    }

    function buy(string memory itemName) external payable {
        Item storage item = items[itemName];
        require(item.seller != address(0), "Item not listed");
        require(!item.isSold, "Item already sold");
        require(msg.value == item.price, "Incorrect payment");

        item.buyer = payable(msg.sender);
        item.isSold = true;
    }

    function confirmReceipt(string memory itemName) external onlyBuyer(itemName) {
        Item storage item = items[itemName];
        require(item.isSold, "Item not sold");
        require(!item.isConfirmed, "Already confirmed");

        item.isConfirmed = true;
        item.seller.transfer(item.price);
    }

    function raiseDispute(string memory itemName) external onlyBuyer(itemName) {
        Item storage item = items[itemName];
        require(item.isSold, "Item not sold");
        item.disputed = true;
    }

    function refundBuyer(string memory itemName) external onlyAdmin {
        Item storage item = items[itemName];
        require(item.disputed, "No dispute");
        require(item.isSold && !item.isConfirmed, "Not refundable");

        item.buyer.transfer(item.price);
        item.isConfirmed = true;
    }

    function releaseToSeller(string memory itemName) external onlyAdmin {
        Item storage item = items[itemName];
        require(item.disputed, "No dispute");
        require(item.isSold && !item.isConfirmed, "Already released");

        item.seller.transfer(item.price);
        item.isConfirmed = true;
    }

    function getItemDetails(string memory itemName) external view returns (
        address seller,
        address buyer,
        uint price,
        bool isSold,
        bool isConfirmed,
        bool disputed
    ) {
        Item memory item = items[itemName];
        return (
            item.seller,
            item.buyer,
            item.price,
            item.isSold,
            item.isConfirmed,
            item.disputed
        );
    }
}