trigger FlightTrigger on Flight__c (after update) {
    if (Trigger.isAfter && Trigger.isUpdate) {
        FlightTriggerHandler.handleFlightStatusChange(Trigger.new, Trigger.oldMap);
    }
}
