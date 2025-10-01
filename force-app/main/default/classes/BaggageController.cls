public with sharing class BaggageController {
    
    @AuraEnabled
    public static Baggage__c addBaggage(Id passengerId, Id bookingId, Decimal weight) {
        try {
            Baggage__c baggage = new Baggage__c();
            baggage.Passenger__c = passengerId;
            baggage.Booking__c = bookingId;
            baggage.Weight__c = weight;
            baggage.Baggage_Status__c = 'Checked-In';
            
            insert baggage;
            return baggage;
        } catch (Exception e) {
            throw new AuraHandledException('Error adding baggage: ' + e.getMessage());
        }
    }
    
    @AuraEnabled(cacheable=true)
    public static List<Baggage__c> getBookingBaggage(Id bookingId) {
        try {
            return [
                SELECT Id, Name, Weight__c, Baggage_Status__c, CreatedDate
                FROM Baggage__c
                WHERE Booking__c = :bookingId
                ORDER BY CreatedDate DESC
            ];
        } catch (Exception e) {
            throw new AuraHandledException('Error fetching baggage: ' + e.getMessage());
        }
    }
    
    @AuraEnabled
    public static void updateBaggageStatus(Id baggageId, String status) {
        try {
            Baggage__c baggage = [SELECT Id, Baggage_Status__c FROM Baggage__c WHERE Id = :baggageId LIMIT 1];
            baggage.Baggage_Status__c = status;
            update baggage;
        } catch (Exception e) {
            throw new AuraHandledException('Error updating baggage status: ' + e.getMessage());
        }
    }
    
    @AuraEnabled(cacheable=true)
    public static List<Baggage__c> getPassengerBaggage(Id passengerId) {
        try {
            return [
                SELECT Id, Name, Weight__c, Baggage_Status__c, CreatedDate,
                       Booking__r.Name, Booking__r.Flight__r.Name
                FROM Baggage__c
                WHERE Passenger__c = :passengerId
                ORDER BY CreatedDate DESC
                LIMIT 50
            ];
        } catch (Exception e) {
            throw new AuraHandledException('Error fetching passenger baggage: ' + e.getMessage());
        }
    }
}
