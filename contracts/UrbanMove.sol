// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;
contract UrbanMove {
    enum State { Booked, Accepted, Started, Completed, Paid, Cancelled, Disputed }
    struct Ride { address passenger; address driver; uint deposit; uint fare; State state; }
    address public immutable owner = msg.sender;
    uint public nextId;
    mapping(address => bool) public verified;
    mapping(uint => Ride) public rides;
    mapping(address => uint) public credits;
    event Updated(uint indexed id, State state);
    event DriverVerified(address indexed driver, bool approved);
    event Withdrawal(address indexed account, uint amount);
    modifier admin() { require(msg.sender == owner, "Admin only"); _; }
    modifier exists(uint id) { require(id < nextId, "Unknown ride"); _; }
    function verifyDriver(address driver, bool approved) external admin {
        require(driver != address(0), "Invalid driver"); verified[driver] = approved; emit DriverVerified(driver, approved);
    }
    function book(address driver) external payable returns(uint id) {
        require(verified[driver] && driver != msg.sender, "Invalid driver");
        require(msg.value > 0, "Deposit required");
        id = nextId++; rides[id] = Ride(msg.sender, driver, msg.value, 0, State.Booked); emit Updated(id, State.Booked);
    }
    function accept(uint id) external exists(id) {
        Ride storage r = rides[id]; require(msg.sender == r.driver && verified[msg.sender] && r.state == State.Booked, "Cannot accept"); r.state = State.Accepted; emit Updated(id,r.state);
    }
    function start(uint id) external exists(id) {
        Ride storage r = rides[id]; require(msg.sender == r.driver && verified[msg.sender] && r.state == State.Accepted, "Cannot start"); r.state = State.Started; emit Updated(id,r.state);
    }
    function complete(uint id, uint fare) external exists(id) {
        Ride storage r = rides[id]; require(msg.sender == r.driver && r.state == State.Started, "Cannot complete"); require(fare > 0 && fare <= r.deposit, "Invalid fare"); r.fare = fare; r.state = State.Completed; emit Updated(id,r.state);
    }
    function settle(uint id, uint fare) private {
        Ride storage r = rides[id]; require(fare <= r.deposit, "Invalid settlement");
        credits[r.driver] += fare; credits[r.passenger] += r.deposit - fare; r.deposit = 0; r.fare = fare; r.state = fare == 0 ? State.Cancelled : State.Paid; emit Updated(id,r.state);
    }
    function confirm(uint id) external exists(id) {
        Ride storage r = rides[id]; require(msg.sender == r.passenger && r.state == State.Completed, "Cannot confirm"); settle(id,r.fare);
    }
    function cancel(uint id) external exists(id) {
        Ride storage r = rides[id]; require(msg.sender == r.passenger || msg.sender == r.driver, "Not participant"); require(r.state == State.Booked || r.state == State.Accepted, "Cannot cancel"); settle(id,0);
    }
    function dispute(uint id) external exists(id) {
        Ride storage r = rides[id]; require(msg.sender == r.passenger || msg.sender == r.driver, "Not participant"); require(r.state == State.Started || r.state == State.Completed, "Cannot dispute"); r.state = State.Disputed; emit Updated(id,r.state);
    }
    function resolve(uint id, uint fare) external admin exists(id) {
        require(rides[id].state == State.Disputed, "Not disputed"); settle(id,fare);
    }
    function withdraw() external {
        uint amount = credits[msg.sender]; require(amount > 0, "No credit"); credits[msg.sender] = 0;
        (bool ok,) = payable(msg.sender).call{value: amount}(""); require(ok, "Transfer failed"); emit Withdrawal(msg.sender,amount);
    }
}
