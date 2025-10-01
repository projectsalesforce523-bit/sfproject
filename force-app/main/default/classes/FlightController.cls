public with sharing class FlightController {
    
    // NOTE: For production deployment, implement CRUD/FLS security checks:
    // 1. Use Security.stripInaccessible() for DML operations
    // 2. Check Schema.sObjectType.Flight__c.isAccessible() before queries
    // 3. Verify field-level security with Schema.sObjectType.Flight__c.fields.FieldName.isAccessible()
    // 4. Use WITH SECURITY_ENFORCED in SOQL queries (API v56.0+)
    // Example: SELECT Id FROM Flight__c WHERE Id = :flightId WITH SECURITY_ENFORCED
    
    @AuraEnabled(cacheable=true)
    public static List<Flight__c> searchFlights(String origin, String destination, Date departureDate) {
        try {
            String originPattern = '%' + origin + '%';
            String destPattern = '%' + destination + '%';
            
            return [
                SELECT Id, Name, Origin__c, Destination__c, Departure_Time__c, 
                       Arrival_Time__c, Status__c, Capacity__c, Gate_Number__c, 
                       Aircraft_Type__c
                FROM Flight__c
                WHERE Origin__c LIKE :originPattern 
                AND Destination__c LIKE :destPattern
                AND DAY_ONLY(Departure_Time__c) = :departureDate
                AND Status__c = 'Scheduled'
                ORDER BY Departure_Time__c ASC
                LIMIT 50
            ];
        } catch (Exception e) {
            throw new AuraHandledException('Error searching flights: ' + e.getMessage());
        }
    }
    
    @AuraEnabled(cacheable=true)
    public static Flight__c getFlightById(Id flightId) {
        try {
            return [
                SELECT Id, Name, Origin__c, Destination__c, Departure_Time__c, 
                       Arrival_Time__c, Status__c, Capacity__c, Gate_Number__c, 
                       Aircraft_Type__c,
                       (SELECT Id FROM Bookings__r WHERE Booking_Status__c = 'Confirmed')
                FROM Flight__c
                WHERE Id = :flightId
                LIMIT 1
            ];
        } catch (Exception e) {
            throw new AuraHandledException('Error fetching flight: ' + e.getMessage());
        }
    }
    
    @AuraEnabled
    public static Flight__c createFlight(Flight__c flight) {
        try {
            insert flight;
            return flight;
        } catch (Exception e) {
            throw new AuraHandledException('Error creating flight: ' + e.getMessage());
        }
    }
    
    @AuraEnabled
    public static void updateFlightStatus(Id flightId, String status) {
        try {
            Flight__c flight = [SELECT Id, Status__c FROM Flight__c WHERE Id = :flightId LIMIT 1];
            flight.Status__c = status;
            update flight;
        } catch (Exception e) {
            throw new AuraHandledException('Error updating flight status: ' + e.getMessage());
        }
    }
    
    @AuraEnabled
    public static void cancelFlight(Id flightId) {
        try {
            Flight__c flight = [SELECT Id, Status__c FROM Flight__c WHERE Id = :flightId LIMIT 1];
            flight.Status__c = 'Cancelled';
            update flight;
        } catch (Exception e) {
            throw new AuraHandledException('Error cancelling flight: ' + e.getMessage());
        }
    }
    
    @AuraEnabled
    public static void delayFlight(Id flightId, DateTime newDepartureTime) {
        try {
            Flight__c flight = [SELECT Id, Departure_Time__c, Status__c FROM Flight__c WHERE Id = :flightId LIMIT 1];
            flight.Status__c = 'Delayed';
            flight.Departure_Time__c = newDepartureTime;
            update flight;
        } catch (Exception e) {
            throw new AuraHandledException('Error delaying flight: ' + e.getMessage());
        }
    }
    
    @AuraEnabled(cacheable=true)
    public static Integer getAvailableSeats(Id flightId) {
        try {
            Flight__c flight = [SELECT Id, Capacity__c FROM Flight__c WHERE Id = :flightId LIMIT 1];
            Integer bookedSeats = [SELECT COUNT() FROM Booking__c WHERE Flight__c = :flightId AND Booking_Status__c = 'Confirmed'];
            return Integer.valueOf(flight.Capacity__c) - bookedSeats;
        } catch (Exception e) {
            throw new AuraHandledException('Error getting available seats: ' + e.getMessage());
        }
    }
}
