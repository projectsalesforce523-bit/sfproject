@isTest
private class PassengerControllerTest {
    
    @isTest
    static void testCreatePassenger() {
        Test.startTest();
        Passenger__c passenger = PassengerController.createPassenger(
            'Jane Smith',
            'jane@example.com',
            '9876543210',
            'XY987654',
            Date.today().addYears(-25)
        );
        Test.stopTest();
        
        System.assertNotEquals(null, passenger.Id, 'Passenger should be created');
        System.assertEquals('Silver', passenger.Loyalty_Status__c, 'Default loyalty status should be Silver');
        
        List<LoyaltyPoints__c> loyaltyRecords = [SELECT Id FROM LoyaltyPoints__c WHERE Passenger__c = :passenger.Id];
        System.assertEquals(1, loyaltyRecords.size(), 'Loyalty points record should be created');
    }
    
    @isTest
    static void testCreateDuplicatePassenger() {
        PassengerController.createPassenger('Jane Smith', 'jane@example.com', '9876543210', 'XY987654', Date.today().addYears(-25));
        
        Test.startTest();
        Passenger__c duplicate = PassengerController.createPassenger('Jane Smith', 'jane@example.com', '9876543210', 'XY987654', Date.today().addYears(-25));
        Test.stopTest();
        
        System.assertNotEquals(null, duplicate.Id, 'Should return existing passenger');
    }
    
    @isTest
    static void testGetPassengerByEmail() {
        PassengerController.createPassenger('Jane Smith', 'jane@example.com', '9876543210', 'XY987654', Date.today().addYears(-25));
        
        Test.startTest();
        Passenger__c passenger = PassengerController.getPassengerByEmail('jane@example.com');
        Test.stopTest();
        
        System.assertNotEquals(null, passenger, 'Passenger should be found');
        System.assertEquals('Jane Smith', passenger.Name, 'Name should match');
    }
    
    @isTest
    static void testGetPassengerById() {
        Passenger__c created = PassengerController.createPassenger('Jane Smith', 'jane@example.com', '9876543210', 'XY987654', Date.today().addYears(-25));
        
        Test.startTest();
        Passenger__c passenger = PassengerController.getPassengerById(created.Id);
        Test.stopTest();
        
        System.assertNotEquals(null, passenger, 'Passenger should be found');
    }
    
    @isTest
    static void testUpdateLoyaltyStatus() {
        Passenger__c passenger = PassengerController.createPassenger('Jane Smith', 'jane@example.com', '9876543210', 'XY987654', Date.today().addYears(-25));
        
        Test.startTest();
        PassengerController.updateLoyaltyStatus(passenger.Id, 'Gold');
        Test.stopTest();
        
        Passenger__c updated = [SELECT Loyalty_Status__c FROM Passenger__c WHERE Id = :passenger.Id];
        System.assertEquals('Gold', updated.Loyalty_Status__c, 'Loyalty status should be updated');
    }
    
    @isTest
    static void testGetPassengerDashboard() {
        Passenger__c passenger = PassengerController.createPassenger('Jane Smith', 'jane@example.com', '9876543210', 'XY987654', Date.today().addYears(-25));
        
        Test.startTest();
        Map<String, Object> dashboard = PassengerController.getPassengerDashboard(passenger.Id);
        Test.stopTest();
        
        System.assertNotEquals(null, dashboard, 'Dashboard data should be returned');
        System.assertEquals(0, dashboard.get('totalBookings'), 'Should have no bookings initially');
    }
}
