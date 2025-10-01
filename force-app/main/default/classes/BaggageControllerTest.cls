@isTest
private class BaggageControllerTest {
    
    @testSetup
    static void setupTestData() {
        Flight__c flight = new Flight__c();
        flight.Name = 'FL001';
        flight.Origin__c = 'New York';
        flight.Destination__c = 'Los Angeles';
        flight.Departure_Time__c = DateTime.now().addDays(1);
        flight.Arrival_Time__c = DateTime.now().addDays(1).addHours(5);
        flight.Status__c = 'Scheduled';
        flight.Capacity__c = 180;
        insert flight;
        
        Passenger__c passenger = new Passenger__c();
        passenger.Name = 'John Doe';
        passenger.Email__c = 'john@example.com';
        passenger.Phone__c = '1234567890';
        passenger.Passport_Number__c = 'AB123456';
        passenger.Date_of_Birth__c = Date.today().addYears(-30);
        insert passenger;
        
        Booking__c booking = new Booking__c();
        booking.Passenger__c = passenger.Id;
        booking.Flight__c = flight.Id;
        booking.Seat_Class__c = 'Economy';
        booking.Ticket_Price__c = 300;
        booking.Seat_Number__c = '12A';
        booking.Booking_Status__c = 'Confirmed';
        booking.Payment_Status__c = 'Paid';
        insert booking;
    }
    
    @isTest
    static void testAddBaggage() {
        Passenger__c passenger = [SELECT Id FROM Passenger__c LIMIT 1];
        Booking__c booking = [SELECT Id FROM Booking__c LIMIT 1];
        
        Test.startTest();
        Baggage__c baggage = BaggageController.addBaggage(passenger.Id, booking.Id, 23.5);
        Test.stopTest();
        
        System.assertNotEquals(null, baggage.Id, 'Baggage should be created');
        System.assertEquals('Checked-In', baggage.Baggage_Status__c, 'Default status should be Checked-In');
    }
    
    @isTest
    static void testGetBookingBaggage() {
        Passenger__c passenger = [SELECT Id FROM Passenger__c LIMIT 1];
        Booking__c booking = [SELECT Id FROM Booking__c LIMIT 1];
        
        BaggageController.addBaggage(passenger.Id, booking.Id, 23.5);
        
        Test.startTest();
        List<Baggage__c> baggage = BaggageController.getBookingBaggage(booking.Id);
        Test.stopTest();
        
        System.assertEquals(1, baggage.size(), 'Should have one baggage item');
    }
    
    @isTest
    static void testUpdateBaggageStatus() {
        Passenger__c passenger = [SELECT Id FROM Passenger__c LIMIT 1];
        Booking__c booking = [SELECT Id FROM Booking__c LIMIT 1];
        
        Baggage__c baggage = BaggageController.addBaggage(passenger.Id, booking.Id, 23.5);
        
        Test.startTest();
        BaggageController.updateBaggageStatus(baggage.Id, 'Loaded');
        Test.stopTest();
        
        Baggage__c updated = [SELECT Baggage_Status__c FROM Baggage__c WHERE Id = :baggage.Id];
        System.assertEquals('Loaded', updated.Baggage_Status__c, 'Status should be updated');
    }
    
    @isTest
    static void testGetPassengerBaggage() {
        Passenger__c passenger = [SELECT Id FROM Passenger__c LIMIT 1];
        Booking__c booking = [SELECT Id FROM Booking__c LIMIT 1];
        
        BaggageController.addBaggage(passenger.Id, booking.Id, 23.5);
        
        Test.startTest();
        List<Baggage__c> baggage = BaggageController.getPassengerBaggage(passenger.Id);
        Test.stopTest();
        
        System.assertEquals(1, baggage.size(), 'Should have one baggage item');
    }
}
