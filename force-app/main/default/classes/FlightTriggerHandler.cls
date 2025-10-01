public class FlightTriggerHandler {
    
    public static void handleFlightStatusChange(List<Flight__c> newFlights, Map<Id, Flight__c> oldFlightsMap) {
        Set<Id> cancelledFlightIds = new Set<Id>();
        Set<Id> delayedFlightIds = new Set<Id>();
        
        for (Flight__c flight : newFlights) {
            Flight__c oldFlight = oldFlightsMap.get(flight.Id);
            
            if (flight.Status__c == 'Cancelled' && oldFlight.Status__c != 'Cancelled') {
                cancelledFlightIds.add(flight.Id);
            }
            
            if (flight.Status__c == 'Delayed' && oldFlight.Status__c != 'Delayed') {
                delayedFlightIds.add(flight.Id);
            }
        }
        
        if (!cancelledFlightIds.isEmpty()) {
            handleFlightCancellation(cancelledFlightIds);
        }
        
        if (!delayedFlightIds.isEmpty()) {
            handleFlightDelay(delayedFlightIds);
        }
    }
    
    private static void handleFlightCancellation(Set<Id> flightIds) {
        List<Booking__c> bookingsToUpdate = [
            SELECT Id, Booking_Status__c, Payment_Status__c
            FROM Booking__c
            WHERE Flight__c IN :flightIds
            AND Booking_Status__c != 'Cancelled'
        ];
        
        Set<Id> bookingIds = new Set<Id>();
        
        for (Booking__c booking : bookingsToUpdate) {
            booking.Booking_Status__c = 'Cancelled';
            if (booking.Payment_Status__c == 'Paid') {
                booking.Payment_Status__c = 'Refunded';
            }
            bookingIds.add(booking.Id);
        }
        
        if (!bookingsToUpdate.isEmpty()) {
            update bookingsToUpdate;
        }
        
        List<Payment__c> paymentsToRefund = [
            SELECT Id, Payment_Status__c
            FROM Payment__c
            WHERE Booking__c IN :bookingIds
            AND Payment_Status__c = 'Paid'
        ];
        
        for (Payment__c payment : paymentsToRefund) {
            payment.Payment_Status__c = 'Refunded';
        }
        
        if (!paymentsToRefund.isEmpty()) {
            update paymentsToRefund;
        }
    }
    
    private static void handleFlightDelay(Set<Id> flightIds) {
        List<Booking__c> bookingsToUpdate = [
            SELECT Id, Booking_Status__c
            FROM Booking__c
            WHERE Flight__c IN :flightIds
            AND Booking_Status__c = 'Confirmed'
        ];
        
        for (Booking__c booking : bookingsToUpdate) {
            booking.Booking_Status__c = 'Delayed';
        }
        
        if (!bookingsToUpdate.isEmpty()) {
            update bookingsToUpdate;
        }
    }
}
