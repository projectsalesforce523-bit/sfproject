@isTest
private class TriggerHandlerTest {
    
    @isTest
    static void testFlightCancellationTrigger() {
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
        booking.Payment_Status__c = 'Paid';
        insert booking;
        
        Payment__c payment = new Payment__c();
        payment.Booking__c = booking.Id;
        payment.Amount__c = 300;
        payment.Method__c = 'Card';
        payment.Payment_Status__c = 'Paid';
        insert payment;
        
        Test.startTest();
        flight.Status__c = 'Cancelled';
        update flight;
        Test.stopTest();
        
        Booking__c cancelledBooking = [SELECT Booking_Status__c, Payment_Status__c FROM Booking__c WHERE Id = :booking.Id];
        System.assertEquals('Cancelled', cancelledBooking.Booking_Status__c, 'Booking should be cancelled');
        System.assertEquals('Refunded', cancelledBooking.Payment_Status__c, 'Booking payment status should be refunded');
        
        Payment__c refundedPayment = [SELECT Payment_Status__c FROM Payment__c WHERE Id = :payment.Id];
        System.assertEquals('Refunded', refundedPayment.Payment_Status__c, 'Payment should be refunded');
    }
    
    @isTest
    static void testFlightDelayTrigger() {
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
        booking.Payment_Status__c = 'Paid';
        insert booking;
        
        Test.startTest();
        flight.Status__c = 'Delayed';
        update flight;
        Test.stopTest();
        
        Booking__c delayedBooking = [SELECT Booking_Status__c FROM Booking__c WHERE Id = :booking.Id];
        System.assertEquals('Delayed', delayedBooking.Booking_Status__c, 'Booking should be delayed');
    }
    
    @isTest
    static void testBookingLoyaltyPointsTrigger() {
        Passenger__c passenger = new Passenger__c();
        passenger.Name = 'John Doe';
        passenger.Email__c = 'john@example.com';
        passenger.Phone__c = '1234567890';
        passenger.Passport_Number__c = 'AB123456';
        passenger.Date_of_Birth__c = Date.today().addYears(-30);
        insert passenger;
        
        LoyaltyPoints__c loyaltyPoints = new LoyaltyPoints__c();
        loyaltyPoints.Passenger__c = passenger.Id;
        loyaltyPoints.Points_Balance__c = 0;
        insert loyaltyPoints;
        
        Flight__c flight = new Flight__c();
        flight.Name = 'FL001';
        flight.Origin__c = 'New York';
        flight.Destination__c = 'Los Angeles';
        flight.Departure_Time__c = DateTime.now().addDays(1);
        flight.Arrival_Time__c = DateTime.now().addDays(1).addHours(5);
        flight.Status__c = 'Scheduled';
        flight.Capacity__c = 180;
        insert flight;
        
        Test.startTest();
        Booking__c booking = new Booking__c();
        booking.Passenger__c = passenger.Id;
        booking.Flight__c = flight.Id;
        booking.Seat_Class__c = 'Economy';
        booking.Ticket_Price__c = 300;
        booking.Seat_Number__c = '12A';
        booking.Booking_Status__c = 'Confirmed';
        booking.Payment_Status__c = 'Paid';
        insert booking;
        Test.stopTest();
        
        LoyaltyPoints__c updated = [SELECT Points_Balance__c FROM LoyaltyPoints__c WHERE Id = :loyaltyPoints.Id];
        System.assertEquals(30, updated.Points_Balance__c, 'Should earn 10% of ticket price as points');
    }
    
    @isTest
    static void testWaitlistedBookingNoLoyaltyPoints() {
        Passenger__c passenger = new Passenger__c();
        passenger.Name = 'John Doe';
        passenger.Email__c = 'john2@example.com';
        passenger.Phone__c = '1234567891';
        passenger.Passport_Number__c = 'AB123457';
        passenger.Date_of_Birth__c = Date.today().addYears(-30);
        insert passenger;
        
        LoyaltyPoints__c loyaltyPoints = new LoyaltyPoints__c();
        loyaltyPoints.Passenger__c = passenger.Id;
        loyaltyPoints.Points_Balance__c = 0;
        insert loyaltyPoints;
        
        Flight__c flight = new Flight__c();
        flight.Name = 'FL002';
        flight.Origin__c = 'Boston';
        flight.Destination__c = 'Seattle';
        flight.Departure_Time__c = DateTime.now().addDays(1);
        flight.Arrival_Time__c = DateTime.now().addDays(1).addHours(5);
        flight.Status__c = 'Scheduled';
        flight.Capacity__c = 1;
        insert flight;
        
        Booking__c booking = new Booking__c();
        booking.Passenger__c = passenger.Id;
        booking.Flight__c = flight.Id;
        booking.Seat_Class__c = 'Economy';
        booking.Ticket_Price__c = 300;
        booking.Seat_Number__c = '12A';
        booking.Booking_Status__c = 'Waitlisted';
        booking.Payment_Status__c = 'Pending';
        insert booking;
        
        Test.startTest();
        booking.Payment_Status__c = 'Paid';
        update booking;
        Test.stopTest();
        
        LoyaltyPoints__c updated = [SELECT Points_Balance__c FROM LoyaltyPoints__c WHERE Id = :loyaltyPoints.Id];
        System.assertEquals(0, updated.Points_Balance__c, 'Waitlisted bookings should NOT earn loyalty points even if paid');
    }
}
