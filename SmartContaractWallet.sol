// SPDX-License-Identifier: MIT
pragma solidity 0.8.31;

contract SmartContractWallet{

    address payable public owner;

    mapping(address => uint) public allowance;

    mapping(address => bool) public isAllowedToSend;

    mapping(address => bool) public guardians;
    address payable nextOwner;
    uint guardianResetCount;
    uint public constant conformationFromGuardianForReset = 3;

    mapping(address => mapping(address => bool)) nextOwnerGuardianVotedBool;

    constructor(){
        owner = payable (msg.sender);
    }

    function setGuardian(address _guardian, bool _isGuardian) public {
        require(owner == msg.sender, "You are not the owner, abprting!!!");
        guardians[_guardian] = _isGuardian;

    }

    function proposedNewOwner(address payable _newowner) public{
        require(guardians[msg.sender], "You are not a guarding, youre not allowed");
        require(nextOwnerGuardianVotedBool[_newowner][msg.sender] == false, "You have already voted");
        if(_newowner != nextOwner){
            nextOwner = _newowner;
            guardianResetCount = 0;
        }
        guardianResetCount++;

        if(guardianResetCount >= conformationFromGuardianForReset){
            owner = nextOwner;
            nextOwner = payable (address(0));
        }
    }

    function setAllowance(address _for, uint _ammount) public {
        require(owner == msg.sender, "You are not the owner, abprting!!!");
        allowance[_for] = _ammount;

        if(_ammount > 0 ){
            isAllowedToSend[_for] = true;
        }else{
            isAllowedToSend[_for] = false;
        }
    }

    function transfer(address payable _to, uint _amount, bytes memory _payload) public returns(bytes memory) {
        // require(owner == msg.sender, "You are not the Owner, aborting!!!");
        if(owner != msg.sender){
             require(isAllowedToSend[msg.sender], "You are not allowed to send anything from this smart contract wallet, aborting.");
            require(allowance[msg.sender] >= _amount, "You are trying to send more than youre allowed to, aborting.");

            allowance[msg.sender] -= _amount;
        }
       (bool success, bytes memory returnData ) =  _to.call{value: _amount}(_payload);
       require(success);
       return returnData;
    }

    receive() external payable { }
}

contract Consumer{

    function getBalance() public view returns(uint){
            return address(this).balance;
    }

    function deposit() payable public{}
}
