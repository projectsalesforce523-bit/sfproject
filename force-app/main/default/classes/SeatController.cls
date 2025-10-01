public with sharing class SeatController {
    
    @AuraEnabled(cacheable=true)
    public static List<Seat__c> getFlightSeats(Id flightId) {
        try {
            return [
                SELECT Id, Name, Class__c, Is_Booked__c, Passenger__c
                FROM Seat__c
                WHERE Flight__c = :flightId
                ORDER BY Name ASC
            ];
        } catch (Exception e) {
            throw new AuraHandledException('Error fetching seats: ' + e.getMessage());
        }
    }
    
    @AuraEnabled
    public static void initializeSeats(Id flightId) {
        try {
            List<Seat__c> existingSeats = [SELECT Id FROM Seat__c WHERE Flight__c = :flightId LIMIT 1];
            if (!existingSeats.isEmpty()) {
                return;
            }
            
            List<Seat__c> seats = new List<Seat__c>();
            String[] rows = new String[]{'A', 'B', 'C', 'D', 'E', 'F'};
            
            for (Integer seatNum = 1; seatNum <= 30; seatNum++) {
                for (String row : rows) {
                    Seat__c seat = new Seat__c();
                    seat.Name = seatNum + row;
                    seat.Flight__c = flightId;
                    seat.Is_Booked__c = false;
                    
                    if (seatNum <= 5) {
                        seat.Class__c = 'First';
                    } else if (seatNum <= 12) {
                        seat.Class__c = 'Business';
                    } else if (seatNum <= 20) {
                        seat.Class__c = 'Premium Economy';
                    } else {
                        seat.Class__c = 'Economy';
                    }
                    
                    seats.add(seat);
                }
            }
            
            insert seats;
        } catch (Exception e) {
            throw new AuraHandledException('Error initializing seats: ' + e.getMessage());
        }
    }
    
    @AuraEnabled
    public static void assignSeat(Id seatId, Id passengerId) {
        try {
            Seat__c seat = [SELECT Id, Is_Booked__c FROM Seat__c WHERE Id = :seatId LIMIT 1];
            
            if (seat.Is_Booked__c) {
                throw new AuraHandledException('Seat is already booked');
            }
            
            seat.Is_Booked__c = true;
            seat.Passenger__c = passengerId;
            update seat;
        } catch (Exception e) {
            throw new AuraHandledException('Error assigning seat: ' + e.getMessage());
        }
    }
    
    @AuraEnabled
    public static Map<String, List<Seat__c>> getSeatMapByClass(Id flightId) {
        try {
            List<Seat__c> allSeats = [
                SELECT Id, Name, Class__c, Is_Booked__c, Passenger__c
                FROM Seat__c
                WHERE Flight__c = :flightId
                ORDER BY Name ASC
            ];
            
            Map<String, List<Seat__c>> seatsByClass = new Map<String, List<Seat__c>>();
            seatsByClass.put('First', new List<Seat__c>());
            seatsByClass.put('Business', new List<Seat__c>());
            seatsByClass.put('Premium Economy', new List<Seat__c>());
            seatsByClass.put('Economy', new List<Seat__c>());
            
            for (Seat__c seat : allSeats) {
                seatsByClass.get(seat.Class__c).add(seat);
            }
            
            return seatsByClass;
        } catch (Exception e) {
            throw new AuraHandledException('Error fetching seat map: ' + e.getMessage());
        }
    }
}
