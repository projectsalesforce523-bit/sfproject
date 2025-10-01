@isTest
private class FlightControllerTest {
    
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
        flight.Gate_Number__c = 'A12';
        flight.Aircraft_Type__c = 'Boeing 737';
        insert flight;
    }
    
    @isTest
    static void testSearchFlights() {
        Test.startTest();
        List<Flight__c> results = FlightController.searchFlights(
            'New York', 
            'Los Angeles', 
            Date.today().addDays(1)
        );
        Test.stopTest();
        
        System.assertEquals(1, results.size(), 'Should find one flight');
        System.assertEquals('FL001', results[0].Name, 'Flight name should match');
    }
    
    @isTest
    static void testGetFlightById() {
        Flight__c flight = [SELECT Id FROM Flight__c LIMIT 1];
        
        Test.startTest();
        Flight__c result = FlightController.getFlightById(flight.Id);
        Test.stopTest();
        
        System.assertNotEquals(null, result, 'Flight should be found');
        System.assertEquals('FL001', result.Name, 'Flight name should match');
    }
    
    @isTest
    static void testCreateFlight() {
        Flight__c newFlight = new Flight__c();
        newFlight.Name = 'FL002';
        newFlight.Origin__c = 'Chicago';
        newFlight.Destination__c = 'Miami';
        newFlight.Departure_Time__c = DateTime.now().addDays(2);
        newFlight.Arrival_Time__c = DateTime.now().addDays(2).addHours(3);
        newFlight.Status__c = 'Scheduled';
        newFlight.Capacity__c = 150;
        
        Test.startTest();
        Flight__c result = FlightController.createFlight(newFlight);
        Test.stopTest();
        
        System.assertNotEquals(null, result.Id, 'Flight should be created with ID');
    }
    
    @isTest
    static void testUpdateFlightStatus() {
        Flight__c flight = [SELECT Id FROM Flight__c LIMIT 1];
        
        Test.startTest();
        FlightController.updateFlightStatus(flight.Id, 'Delayed');
        Test.stopTest();
        
        Flight__c updated = [SELECT Status__c FROM Flight__c WHERE Id = :flight.Id];
        System.assertEquals('Delayed', updated.Status__c, 'Status should be updated');
    }
    
    @isTest
    static void testCancelFlight() {
        Flight__c flight = [SELECT Id FROM Flight__c LIMIT 1];
        
        Test.startTest();
        FlightController.cancelFlight(flight.Id);
        Test.stopTest();
        
        Flight__c updated = [SELECT Status__c FROM Flight__c WHERE Id = :flight.Id];
        System.assertEquals('Cancelled', updated.Status__c, 'Flight should be cancelled');
    }
    
    @isTest
    static void testDelayFlight() {
        Flight__c flight = [SELECT Id FROM Flight__c LIMIT 1];
        DateTime newTime = DateTime.now().addDays(1).addHours(2);
        
        Test.startTest();
        FlightController.delayFlight(flight.Id, newTime);
        Test.stopTest();
        
        Flight__c updated = [SELECT Status__c, Departure_Time__c FROM Flight__c WHERE Id = :flight.Id];
        System.assertEquals('Delayed', updated.Status__c, 'Flight should be delayed');
    }
    
    @isTest
    static void testGetAvailableSeats() {
        Flight__c flight = [SELECT Id FROM Flight__c LIMIT 1];
        
        Test.startTest();
        Integer available = FlightController.getAvailableSeats(flight.Id);
        Test.stopTest();
        
        System.assertEquals(180, available, 'All seats should be available');
    }
}
