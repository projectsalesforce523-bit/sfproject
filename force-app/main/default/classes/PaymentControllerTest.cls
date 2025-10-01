@isTest
private class PaymentControllerTest {
    
    @testSetup
    static void setupTestData() {
        Flight__c flight = new Flight__c();
        flight.Name = 'FL001';
        flight.Origin__c = 'New York';
        flight.Destination__c = 'Los Angeles';
        flight.Departure_Time__c = DateTime.now().addDays(1);
        flight.Arrival_Time__c = DateTime.now().addDays(1).addHours(5);
        flight.Status__c = 'Scheduled';
        flight.Capacity__c = 180;
        insert flight;
        
        Passenger__c passenger = new Passenger__c();
        passenger.Name = 'John Doe';
        passenger.Email__c = 'john@example.com';
        passenger.Phone__c = '1234567890';
        passenger.Passport_Number__c = 'AB123456';
        passenger.Date_of_Birth__c = Date.today().addYears(-30);
        insert passenger;
        
        Booking__c booking = new Booking__c();
        booking.Passenger__c = passenger.Id;
        booking.Flight__c = flight.Id;
        booking.Seat_Class__c = 'Economy';
        booking.Ticket_Price__c = 300;
        booking.Seat_Number__c = '12A';
        booking.Booking_Status__c = 'Confirmed';
        booking.Payment_Status__c = 'Pending';
        insert booking;
    }
    
    @isTest
    static void testProcessPayment() {
        Booking__c booking = [SELECT Id FROM Booking__c LIMIT 1];
        
        Test.startTest();
        Payment__c payment = PaymentController.processPayment(booking.Id, 300, 'Card');
        Test.stopTest();
        
        System.assertNotEquals(null, payment.Id, 'Payment should be created');
        System.assertEquals('Paid', payment.Payment_Status__c, 'Payment status should be Paid');
        
        Booking__c updated = [SELECT Payment_Status__c FROM Booking__c WHERE Id = :booking.Id];
        System.assertEquals('Paid', updated.Payment_Status__c, 'Booking payment status should be updated');
    }
    
    @isTest
    static void testRefundPayment() {
        Booking__c booking = [SELECT Id FROM Booking__c LIMIT 1];
        Payment__c payment = PaymentController.processPayment(booking.Id, 300, 'Card');
        
        Test.startTest();
        PaymentController.refundPayment(payment.Id);
        Test.stopTest();
        
        Payment__c refunded = [SELECT Payment_Status__c FROM Payment__c WHERE Id = :payment.Id];
        System.assertEquals('Refunded', refunded.Payment_Status__c, 'Payment should be refunded');
    }
    
    @isTest
    static void testGetBookingPayments() {
        Booking__c booking = [SELECT Id FROM Booking__c LIMIT 1];
        PaymentController.processPayment(booking.Id, 300, 'Card');
        
        Test.startTest();
        List<Payment__c> payments = PaymentController.getBookingPayments(booking.Id);
        Test.stopTest();
        
        System.assertEquals(1, payments.size(), 'Should have one payment');
    }
    
    @isTest
    static void testInitiatePayment() {
        Booking__c booking = [SELECT Id FROM Booking__c LIMIT 1];
        
        Test.startTest();
        Map<String, Object> paymentInfo = PaymentController.initiatePayment(booking.Id, 'UPI');
        Test.stopTest();
        
        System.assertEquals(booking.Id, paymentInfo.get('bookingId'), 'Booking ID should match');
        System.assertEquals('UPI', paymentInfo.get('paymentMethod'), 'Payment method should match');
    }
}
