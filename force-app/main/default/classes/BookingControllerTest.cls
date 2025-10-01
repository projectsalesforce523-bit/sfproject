@isTest
private class BookingControllerTest {
    
    @testSetup
    static void setupTestData() {
        Flight__c flight = new Flight__c();
        flight.Name = 'FL001';
        flight.Origin__c = 'New York';
        flight.Destination__c = 'Los Angeles';
        flight.Departure_Time__c = DateTime.now().addDays(1);
        flight.Arrival_Time__c = DateTime.now().addDays(1).addHours(5);
        flight.Status__c = 'Scheduled';
        flight.Capacity__c = 2;
        insert flight;
        
        Passenger__c passenger = new Passenger__c();
        passenger.Name = 'John Doe';
        passenger.Email__c = 'john@example.com';
        passenger.Phone__c = '1234567890';
        passenger.Passport_Number__c = 'AB123456';
        passenger.Date_of_Birth__c = Date.today().addYears(-30);
        insert passenger;
    }
    
    @isTest
    static void testCreateBooking() {
        Flight__c flight = [SELECT Id FROM Flight__c LIMIT 1];
        Passenger__c passenger = [SELECT Id FROM Passenger__c LIMIT 1];
        
        Test.startTest();
        Booking__c booking = BookingController.createBooking(
            passenger.Id, 
            flight.Id, 
            'Economy', 
            300, 
            '12A'
        );
        Test.stopTest();
        
        System.assertNotEquals(null, booking.Id, 'Booking should be created');
        System.assertEquals('Confirmed', booking.Booking_Status__c, 'Booking should be confirmed');
    }
    
    @isTest
    static void testOverbooking() {
        Flight__c flight = [SELECT Id FROM Flight__c LIMIT 1];
        Passenger__c passenger = [SELECT Id FROM Passenger__c LIMIT 1];
        
        BookingController.createBooking(passenger.Id, flight.Id, 'Economy', 300, '12A');
        BookingController.createBooking(passenger.Id, flight.Id, 'Economy', 300, '12B');
        
        Test.startTest();
        Booking__c overbooked = BookingController.createBooking(passenger.Id, flight.Id, 'Economy', 300, '12C');
        Test.stopTest();
        
        System.assertEquals('Waitlisted', overbooked.Booking_Status__c, 'Booking should be waitlisted');
    }
    
    @isTest
    static void testGetPassengerBookings() {
        Flight__c flight = [SELECT Id FROM Flight__c LIMIT 1];
        Passenger__c passenger = [SELECT Id FROM Passenger__c LIMIT 1];
        
        BookingController.createBooking(passenger.Id, flight.Id, 'Economy', 300, '12A');
        
        Test.startTest();
        List<Booking__c> bookings = BookingController.getPassengerBookings(passenger.Id);
        Test.stopTest();
        
        System.assertEquals(1, bookings.size(), 'Should have one booking');
    }
    
    @isTest
    static void testCancelBooking() {
        Flight__c flight = [SELECT Id FROM Flight__c LIMIT 1];
        Passenger__c passenger = [SELECT Id FROM Passenger__c LIMIT 1];
        
        Booking__c booking = BookingController.createBooking(passenger.Id, flight.Id, 'Economy', 300, '12A');
        
        Test.startTest();
        BookingController.cancelBooking(booking.Id);
        Test.stopTest();
        
        Booking__c cancelled = [SELECT Booking_Status__c FROM Booking__c WHERE Id = :booking.Id];
        System.assertEquals('Cancelled', cancelled.Booking_Status__c, 'Booking should be cancelled');
    }
    
    @isTest
    static void testCheckInPassenger() {
        Flight__c flight = [SELECT Id FROM Flight__c LIMIT 1];
        Passenger__c passenger = [SELECT Id FROM Passenger__c LIMIT 1];
        
        Booking__c booking = BookingController.createBooking(passenger.Id, flight.Id, 'Economy', 300, '12A');
        booking.Payment_Status__c = 'Paid';
        update booking;
        
        Test.startTest();
        Booking__c checkedIn = BookingController.checkInPassenger(booking.Id);
        Test.stopTest();
        
        System.assertEquals('Checked-In', checkedIn.Booking_Status__c, 'Should be checked in');
    }
    
    @isTest
    static void testGetBookingDetails() {
        Flight__c flight = [SELECT Id FROM Flight__c LIMIT 1];
        Passenger__c passenger = [SELECT Id FROM Passenger__c LIMIT 1];
        
        Booking__c booking = BookingController.createBooking(passenger.Id, flight.Id, 'Economy', 300, '12A');
        
        Test.startTest();
        Booking__c details = BookingController.getBookingDetails(booking.Id);
        Test.stopTest();
        
        System.assertNotEquals(null, details, 'Should retrieve booking details');
    }
}
