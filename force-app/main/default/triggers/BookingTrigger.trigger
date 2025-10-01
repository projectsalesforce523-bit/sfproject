trigger BookingTrigger on Booking__c (after insert, after update) {
    if (Trigger.isAfter && Trigger.isInsert) {
        BookingTriggerHandler.handleNewBookings(Trigger.new);
    }
    
    if (Trigger.isAfter && Trigger.isUpdate) {
        BookingTriggerHandler.handleBookingStatusChange(Trigger.new, Trigger.oldMap);
    }
}
