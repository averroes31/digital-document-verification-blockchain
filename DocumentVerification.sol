// SPDX-License-Identifier: MIT
pragma solidity 0.8.24;

contract DocumentVerification {
    struct DocumentRecord {
        bytes32 docHash;
        address issuer;
        uint256 timestamp;
        bytes32 supersededBy;
        bool exists;
    }

    address public owner;
    mapping(address => bool) public authorizedIssuers;
    mapping(bytes32 => DocumentRecord) private documents;

    event IssuerUpdated(address indexed issuer, bool allowed);
    event DocumentRegistered(bytes32 indexed docHash, address indexed issuer, uint256 timestamp);
    event DocumentSuperseded(
        bytes32 indexed oldHash,
        bytes32 indexed newHash,
        address indexed issuer,
        uint256 timestamp
    );

    error Unauthorized();
    error InvalidAddress();
    error InvalidHash();
    error DocumentAlreadyExists();
    error DocumentNotFound();
    error AlreadySuperseded();

    modifier onlyOwner() {
        if (msg.sender != owner) revert Unauthorized();
        _;
    }

    modifier onlyIssuer() {
        if (!authorizedIssuers[msg.sender]) revert Unauthorized();
        _;
    }

    constructor() {
        owner = msg.sender;
        authorizedIssuers[msg.sender] = true;
        emit IssuerUpdated(msg.sender, true);
    }

    function setIssuer(address _issuer, bool _allowed) external onlyOwner {
        if (_issuer == address(0)) revert InvalidAddress();
        authorizedIssuers[_issuer] = _allowed;
        emit IssuerUpdated(_issuer, _allowed);
    }

    function register(bytes32 _docHash) external onlyIssuer {
        if (_docHash == bytes32(0)) revert InvalidHash();
        if (documents[_docHash].exists) revert DocumentAlreadyExists();

        documents[_docHash] = DocumentRecord({
            docHash: _docHash,
            issuer: msg.sender,
            timestamp: block.timestamp,
            supersededBy: bytes32(0),
            exists: true
        });

        emit DocumentRegistered(_docHash, msg.sender, block.timestamp);
    }

    function supersede(bytes32 _oldHash, bytes32 _newHash) external onlyIssuer {
        if (_oldHash == bytes32(0) || _newHash == bytes32(0) || _oldHash == _newHash) {
            revert InvalidHash();
        }
        if (!documents[_oldHash].exists) revert DocumentNotFound();
        if (documents[_oldHash].supersededBy != bytes32(0)) revert AlreadySuperseded();
        if (documents[_newHash].exists) revert DocumentAlreadyExists();

        documents[_oldHash].supersededBy = _newHash;
        documents[_newHash] = DocumentRecord({
            docHash: _newHash,
            issuer: msg.sender,
            timestamp: block.timestamp,
            supersededBy: bytes32(0),
            exists: true
        });

        emit DocumentSuperseded(_oldHash, _newHash, msg.sender, block.timestamp);
    }

    function verify(bytes32 _docHash)
        external
        view
        returns (
            bool exists,
            address issuer,
            uint256 timestamp,
            bytes32 supersededBy,
            bool isLatest
        )
    {
        DocumentRecord memory rec = documents[_docHash];
        return (
            rec.exists,
            rec.issuer,
            rec.timestamp,
            rec.supersededBy,
            rec.exists && rec.supersededBy == bytes32(0)
        );
    }
}