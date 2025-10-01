public with sharing class PassengerController {
    
    @AuraEnabled
    public static Passenger__c createPassenger(String name, String email, String phone, String passportNumber, Date dateOfBirth) {
        try {
            List<Passenger__c> existing = [SELECT Id FROM Passenger__c WHERE Email__c = :email OR Passport_Number__c = :passportNumber LIMIT 1];
            
            if (!existing.isEmpty()) {
                return existing[0];
            }
            
            Passenger__c passenger = new Passenger__c();
            passenger.Name = name;
            passenger.Email__c = email;
            passenger.Phone__c = phone;
            passenger.Passport_Number__c = passportNumber;
            passenger.Date_of_Birth__c = dateOfBirth;
            passenger.Loyalty_Status__c = 'Silver';
            
            insert passenger;
            
            LoyaltyPoints__c loyaltyPoints = new LoyaltyPoints__c();
            loyaltyPoints.Passenger__c = passenger.Id;
            loyaltyPoints.Points_Balance__c = 0;
            insert loyaltyPoints;
            
            return passenger;
        } catch (Exception e) {
            throw new AuraHandledException('Error creating passenger: ' + e.getMessage());
        }
    }
    
    @AuraEnabled(cacheable=true)
    public static Passenger__c getPassengerByEmail(String email) {
        try {
            List<Passenger__c> passengers = [
                SELECT Id, Name, Email__c, Phone__c, Passport_Number__c, 
                       Date_of_Birth__c, Loyalty_Status__c
                FROM Passenger__c
                WHERE Email__c = :email
                LIMIT 1
            ];
            
            return passengers.isEmpty() ? null : passengers[0];
        } catch (Exception e) {
            throw new AuraHandledException('Error fetching passenger: ' + e.getMessage());
        }
    }
    
    @AuraEnabled(cacheable=true)
    public static Passenger__c getPassengerById(Id passengerId) {
        try {
            return [
                SELECT Id, Name, Email__c, Phone__c, Passport_Number__c, 
                       Date_of_Birth__c, Loyalty_Status__c
                FROM Passenger__c
                WHERE Id = :passengerId
                LIMIT 1
            ];
        } catch (Exception e) {
            throw new AuraHandledException('Error fetching passenger: ' + e.getMessage());
        }
    }
    
    @AuraEnabled
    public static void updateLoyaltyStatus(Id passengerId, String loyaltyStatus) {
        try {
            Passenger__c passenger = [SELECT Id, Loyalty_Status__c FROM Passenger__c WHERE Id = :passengerId LIMIT 1];
            passenger.Loyalty_Status__c = loyaltyStatus;
            update passenger;
        } catch (Exception e) {
            throw new AuraHandledException('Error updating loyalty status: ' + e.getMessage());
        }
    }
    
    @AuraEnabled(cacheable=true)
    public static Map<String, Object> getPassengerDashboard(Id passengerId) {
        try {
            Passenger__c passenger = [
                SELECT Id, Name, Email__c, Loyalty_Status__c
                FROM Passenger__c
                WHERE Id = :passengerId
                LIMIT 1
            ];
            
            List<Booking__c> bookings = [
                SELECT Id, Booking_Status__c
                FROM Booking__c
                WHERE Passenger__c = :passengerId
            ];
            
            List<LoyaltyPoints__c> loyaltyRecords = [
                SELECT Id, Points_Balance__c
                FROM LoyaltyPoints__c
                WHERE Passenger__c = :passengerId
                LIMIT 1
            ];
            
            Map<String, Object> dashboard = new Map<String, Object>();
            dashboard.put('passenger', passenger);
            dashboard.put('totalBookings', bookings.size());
            dashboard.put('loyaltyPoints', loyaltyRecords.isEmpty() ? 0 : loyaltyRecords[0].Points_Balance__c);
            
            return dashboard;
        } catch (Exception e) {
            throw new AuraHandledException('Error fetching dashboard: ' + e.getMessage());
        }
    }
}
