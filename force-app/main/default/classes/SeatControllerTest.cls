@isTest
private class SeatControllerTest {
    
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
    }
    
    @isTest
    static void testInitializeSeats() {
        Flight__c flight = [SELECT Id FROM Flight__c LIMIT 1];
        
        Test.startTest();
        SeatController.initializeSeats(flight.Id);
        Test.stopTest();
        
        List<Seat__c> seats = [SELECT Id FROM Seat__c WHERE Flight__c = :flight.Id];
        System.assertEquals(180, seats.size(), 'Should create 180 seats');
    }
    
    @isTest
    static void testGetFlightSeats() {
        Flight__c flight = [SELECT Id FROM Flight__c LIMIT 1];
        SeatController.initializeSeats(flight.Id);
        
        Test.startTest();
        List<Seat__c> seats = SeatController.getFlightSeats(flight.Id);
        Test.stopTest();
        
        System.assertEquals(180, seats.size(), 'Should return all seats');
    }
    
    @isTest
    static void testAssignSeat() {
        Flight__c flight = [SELECT Id FROM Flight__c LIMIT 1];
        Passenger__c passenger = [SELECT Id FROM Passenger__c LIMIT 1];
        
        SeatController.initializeSeats(flight.Id);
        Seat__c seat = [SELECT Id FROM Seat__c WHERE Flight__c = :flight.Id LIMIT 1];
        
        Test.startTest();
        SeatController.assignSeat(seat.Id, passenger.Id);
        Test.stopTest();
        
        Seat__c assigned = [SELECT Is_Booked__c, Passenger__c FROM Seat__c WHERE Id = :seat.Id];
        System.assertEquals(true, assigned.Is_Booked__c, 'Seat should be marked as booked');
        System.assertEquals(passenger.Id, assigned.Passenger__c, 'Passenger should be assigned');
    }
    
    @isTest
    static void testGetSeatMapByClass() {
        Flight__c flight = [SELECT Id FROM Flight__c LIMIT 1];
        SeatController.initializeSeats(flight.Id);
        
        Test.startTest();
        Map<String, List<Seat__c>> seatMap = SeatController.getSeatMapByClass(flight.Id);
        Test.stopTest();
        
        System.assert(seatMap.containsKey('First'), 'Should have First class seats');
        System.assert(seatMap.containsKey('Business'), 'Should have Business class seats');
        System.assert(seatMap.containsKey('Economy'), 'Should have Economy class seats');
    }
}
