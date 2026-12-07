
 // SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract UrbanMoveTaxi {

    enum Status {
        Pending,
        Accepted,
        Completed,
        Cancelled
    }

    struct Booking {
        uint256 id;
        address payable passenger;
        address payable driver;
        uint256 fare;
        Status status;
    }

    uint256 public nextBookingId;

    mapping(uint256 => Booking) public bookings;

    event TaxiBooked(
        uint256 indexed bookingId,
        address indexed passenger,
        address indexed driver,
        uint256 fare
    );

    event BookingAccepted(uint256 indexed bookingId);
    event JourneyCompleted(uint256 indexed bookingId);
    event PaymentReleased(uint256 indexed bookingId, uint256 amount);
    event BookingCancelled(uint256 indexed bookingId);
    event PassengerRefunded(uint256 indexed bookingId, uint256 amount);

    function bookTaxi(address payable driver)
        external
        payable
        returns (uint256)
    {
        require(driver != address(0), "Invalid driver");
        require(driver != msg.sender, "Passenger cannot be driver");
        require(msg.value > 0, "Fare must be greater than zero");

        uint256 id = nextBookingId++;

        bookings[id] = Booking(
            id,
            payable(msg.sender),
            driver,
            msg.value,
            Status.Pending
        );

        emit TaxiBooked(id, msg.sender, driver, msg.value);

        return id;
    }

    function acceptBooking(uint256 id) external {
        Booking storage b = bookings[id];

        require(b.passenger != address(0), "Booking not found");
        require(msg.sender == b.driver, "Only driver can accept");
        require(b.status == Status.Pending, "Invalid status");

        b.status = Status.Accepted;

        emit BookingAccepted(id);
    }

    function completeJourney(uint256 id) external {
        Booking storage b = bookings[id];

        require(b.passenger != address(0), "Booking not found");
        require(msg.sender == b.driver, "Only driver can complete");
        require(b.status == Status.Accepted, "Booking not accepted");

        b.status = Status.Completed;

        uint256 amount = b.fare;
        b.fare = 0;

        (bool success, ) = b.driver.call{value: amount}("");
        require(success, "Payment failed");

        emit JourneyCompleted(id);
        emit PaymentReleased(id, amount);
    }

    function cancelBooking(uint256 id) external {
        Booking storage b = bookings[id];

        require(b.passenger != address(0), "Booking not found");
        require(msg.sender == b.passenger, "Only passenger can cancel");
        require(b.status == Status.Pending, "Cannot cancel now");

        b.status = Status.Cancelled;

        uint256 amount = b.fare;
        b.fare = 0;

        (bool success, ) = b.passenger.call{value: amount}("");
        require(success, "Refund failed");

        emit BookingCancelled(id);
        emit PassengerRefunded(id, amount);
    }

    function getBooking(uint256 id)
        external
        view
        returns (
            uint256,
            address,
            address,
            uint256,
            Status
        )
    {
        Booking storage b = bookings[id];

        require(b.passenger != address(0), "Booking not found");

        return (
            b.id,
            b.passenger,
            b.driver,
            b.fare,
            b.status
        );
    }

    function getContractBalance()
        external
        view
        returns (uint256)
    {
        return address(this).balance;
    }
}
