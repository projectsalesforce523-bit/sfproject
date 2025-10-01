public class BookingTriggerHandler {
    
    public static void handleNewBookings(List<Booking__c> newBookings) {
        Set<Id> passengerIds = new Set<Id>();
        
        for (Booking__c booking : newBookings) {
            if (booking.Booking_Status__c == 'Confirmed' && booking.Payment_Status__c == 'Paid') {
                passengerIds.add(booking.Passenger__c);
            }
        }
        
        if (!passengerIds.isEmpty()) {
            updateLoyaltyPoints(passengerIds, newBookings);
        }
    }
    
    public static void handleBookingStatusChange(List<Booking__c> newBookings, Map<Id, Booking__c> oldBookingsMap) {
        Set<Id> passengerIds = new Set<Id>();
        
        for (Booking__c booking : newBookings) {
            Booking__c oldBooking = oldBookingsMap.get(booking.Id);
            
            if (booking.Payment_Status__c == 'Paid' && oldBooking.Payment_Status__c != 'Paid' && booking.Booking_Status__c == 'Confirmed') {
                passengerIds.add(booking.Passenger__c);
            }
        }
        
        if (!passengerIds.isEmpty()) {
            updateLoyaltyPoints(passengerIds, newBookings);
        }
    }
    
    private static void updateLoyaltyPoints(Set<Id> passengerIds, List<Booking__c> bookings) {
        Map<Id, LoyaltyPoints__c> loyaltyPointsMap = new Map<Id, LoyaltyPoints__c>();
        
        for (LoyaltyPoints__c lp : [SELECT Id, Passenger__c, Points_Balance__c FROM LoyaltyPoints__c WHERE Passenger__c IN :passengerIds]) {
            loyaltyPointsMap.put(lp.Passenger__c, lp);
        }
        
        for (Booking__c booking : bookings) {
            if (passengerIds.contains(booking.Passenger__c) && loyaltyPointsMap.containsKey(booking.Passenger__c)) {
                LoyaltyPoints__c lp = loyaltyPointsMap.get(booking.Passenger__c);
                Decimal pointsToEarn = booking.Ticket_Price__c * 0.1;
                lp.Points_Balance__c += pointsToEarn;
                lp.Earned_On_Booking__c = pointsToEarn;
            }
        }
        
        if (!loyaltyPointsMap.isEmpty()) {
            update loyaltyPointsMap.values();
        }
    }
}
