public with sharing class BookingController {
    
    @AuraEnabled
    public static Booking__c createBooking(Id passengerId, Id flightId, String seatClass, Decimal ticketPrice, String seatNumber) {
        try {
            Flight__c flight = [SELECT Id, Capacity__c FROM Flight__c WHERE Id = :flightId LIMIT 1];
            Integer confirmedBookings = [SELECT COUNT() FROM Booking__c WHERE Flight__c = :flightId AND Booking_Status__c = 'Confirmed'];
            
            Booking__c booking = new Booking__c();
            booking.Passenger__c = passengerId;
            booking.Flight__c = flightId;
            booking.Seat_Class__c = seatClass;
            booking.Ticket_Price__c = ticketPrice;
            booking.Seat_Number__c = seatNumber;
            booking.Payment_Status__c = 'Pending';
            
            if (confirmedBookings >= flight.Capacity__c) {
                booking.Booking_Status__c = 'Waitlisted';
            } else {
                booking.Booking_Status__c = 'Confirmed';
            }
            
            insert booking;
            return booking;
        } catch (Exception e) {
            throw new AuraHandledException('Error creating booking: ' + e.getMessage());
        }
    }
    
    @AuraEnabled(cacheable=true)
    public static List<Booking__c> getPassengerBookings(Id passengerId) {
        try {
            return [
                SELECT Id, Name, Booking_Status__c, Seat_Number__c, Seat_Class__c, 
                       Ticket_Price__c, Payment_Status__c,
                       Flight__r.Name, Flight__r.Origin__c, Flight__r.Destination__c, 
                       Flight__r.Departure_Time__c, Flight__r.Arrival_Time__c, 
                       Flight__r.Status__c, Flight__r.Gate_Number__c
                FROM Booking__c
                WHERE Passenger__c = :passengerId
                ORDER BY CreatedDate DESC
                LIMIT 100
            ];
        } catch (Exception e) {
            throw new AuraHandledException('Error fetching bookings: ' + e.getMessage());
        }
    }
    
    @AuraEnabled
    public static void cancelBooking(Id bookingId) {
        try {
            Booking__c booking = [SELECT Id, Booking_Status__c FROM Booking__c WHERE Id = :bookingId LIMIT 1];
            booking.Booking_Status__c = 'Cancelled';
            update booking;
        } catch (Exception e) {
            throw new AuraHandledException('Error cancelling booking: ' + e.getMessage());
        }
    }
    
    @AuraEnabled
    public static Booking__c checkInPassenger(Id bookingId) {
        try {
            Booking__c booking = [
                SELECT Id, Booking_Status__c, Payment_Status__c 
                FROM Booking__c 
                WHERE Id = :bookingId 
                LIMIT 1
            ];
            
            if (booking.Payment_Status__c != 'Paid') {
                throw new AuraHandledException('Payment must be completed before check-in');
            }
            
            if (booking.Booking_Status__c == 'Confirmed') {
                booking.Booking_Status__c = 'Checked-In';
                update booking;
            } else {
                throw new AuraHandledException('Only confirmed bookings can be checked in');
            }
            
            return booking;
        } catch (Exception e) {
            throw new AuraHandledException('Error checking in: ' + e.getMessage());
        }
    }
    
    @AuraEnabled(cacheable=true)
    public static Booking__c getBookingDetails(Id bookingId) {
        try {
            return [
                SELECT Id, Name, Booking_Status__c, Seat_Number__c, Seat_Class__c, 
                       Ticket_Price__c, Payment_Status__c,
                       Passenger__r.Name, Passenger__r.Email__c, Passenger__r.Passport_Number__c,
                       Flight__r.Name, Flight__r.Origin__c, Flight__r.Destination__c, 
                       Flight__r.Departure_Time__c, Flight__r.Arrival_Time__c, 
                       Flight__r.Status__c, Flight__r.Gate_Number__c, Flight__r.Aircraft_Type__c
                FROM Booking__c
                WHERE Id = :bookingId
                LIMIT 1
            ];
        } catch (Exception e) {
            throw new AuraHandledException('Error fetching booking details: ' + e.getMessage());
        }
    }
}
