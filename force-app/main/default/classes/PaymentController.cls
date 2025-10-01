public with sharing class PaymentController {
    
    @AuraEnabled
    public static Payment__c processPayment(Id bookingId, Decimal amount, String paymentMethod) {
        try {
            Payment__c payment = new Payment__c();
            payment.Booking__c = bookingId;
            payment.Amount__c = amount;
            payment.Method__c = paymentMethod;
            payment.Payment_Status__c = 'Paid';
            
            insert payment;
            
            Booking__c booking = [SELECT Id, Payment_Status__c FROM Booking__c WHERE Id = :bookingId LIMIT 1];
            booking.Payment_Status__c = 'Paid';
            update booking;
            
            return payment;
        } catch (Exception e) {
            throw new AuraHandledException('Error processing payment: ' + e.getMessage());
        }
    }
    
    @AuraEnabled
    public static void refundPayment(Id paymentId) {
        try {
            Payment__c payment = [SELECT Id, Payment_Status__c, Booking__c FROM Payment__c WHERE Id = :paymentId LIMIT 1];
            payment.Payment_Status__c = 'Refunded';
            update payment;
            
            Booking__c booking = [SELECT Id, Payment_Status__c FROM Booking__c WHERE Id = :payment.Booking__c LIMIT 1];
            booking.Payment_Status__c = 'Refunded';
            update booking;
        } catch (Exception e) {
            throw new AuraHandledException('Error refunding payment: ' + e.getMessage());
        }
    }
    
    @AuraEnabled(cacheable=true)
    public static List<Payment__c> getBookingPayments(Id bookingId) {
        try {
            return [
                SELECT Id, Name, Amount__c, Method__c, Payment_Status__c, CreatedDate
                FROM Payment__c
                WHERE Booking__c = :bookingId
                ORDER BY CreatedDate DESC
            ];
        } catch (Exception e) {
            throw new AuraHandledException('Error fetching payments: ' + e.getMessage());
        }
    }
    
    @AuraEnabled
    public static Map<String, Object> initiatePayment(Id bookingId, String paymentMethod) {
        try {
            Booking__c booking = [SELECT Id, Ticket_Price__c FROM Booking__c WHERE Id = :bookingId LIMIT 1];
            
            Map<String, Object> paymentInfo = new Map<String, Object>();
            paymentInfo.put('bookingId', bookingId);
            paymentInfo.put('amount', booking.Ticket_Price__c);
            paymentInfo.put('paymentMethod', paymentMethod);
            paymentInfo.put('status', 'Initiated');
            
            return paymentInfo;
        } catch (Exception e) {
            throw new AuraHandledException('Error initiating payment: ' + e.getMessage());
        }
    }
}
