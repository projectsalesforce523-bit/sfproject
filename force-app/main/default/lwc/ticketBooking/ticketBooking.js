import { LightningElement, track } from 'lwc';
import createBooking from '@salesforce/apex/BookingController.createBooking';

export default class TicketBooking extends LightningElement {
    @track currentStep = 'step1';
    @track selectedFlightId = null;
    @track passengerId = null;
    @track selectedSeat = null;
    @track bookingId = null;
    @track bookingNumber = '';
    @track ticketPrice = 0;
    @track error = '';

    get isStep1() { return this.currentStep === 'step1'; }
    get isStep2() { return this.currentStep === 'step2'; }
    get isStep3() { return this.currentStep === 'step3'; }
    get isStep4() { return this.currentStep === 'step4'; }
    get isStep5() { return this.currentStep === 'step5'; }

    handleFlightSelected(event) {
        this.selectedFlightId = event.detail.flightId;
        this.currentStep = 'step2';
    }

    handlePassengerSaved(event) {
        this.passengerId = event.detail.passengerId;
        this.currentStep = 'step3';
    }

    handleSeatSelected(event) {
        this.selectedSeat = {
            seatId: event.detail.seatId,
            seatNumber: event.detail.seatNumber,
            seatClass: event.detail.seatClass
        };
        this.calculateTicketPrice();
        this.createBookingRecord();
    }

    calculateTicketPrice() {
        const basePrices = {
            'First': 1500,
            'Business': 800,
            'Premium Economy': 500,
            'Economy': 300
        };
        this.ticketPrice = basePrices[this.selectedSeat.seatClass] || 300;
    }

    createBookingRecord() {
        createBooking({
            passengerId: this.passengerId,
            flightId: this.selectedFlightId,
            seatClass: this.selectedSeat.seatClass,
            ticketPrice: this.ticketPrice,
            seatNumber: this.selectedSeat.seatNumber
        })
        .then(result => {
            this.bookingId = result.Id;
            this.bookingNumber = result.Name;
            this.currentStep = 'step4';
        })
        .catch(error => {
            this.error = error.body ? error.body.message : 'Error creating booking';
        });
    }

    handlePaymentComplete() {
        this.currentStep = 'step5';
    }

    handleViewBookings() {
        this.currentStep = 'step1';
        this.resetBooking();
    }

    resetBooking() {
        this.selectedFlightId = null;
        this.passengerId = null;
        this.selectedSeat = null;
        this.bookingId = null;
        this.bookingNumber = '';
        this.ticketPrice = 0;
    }
}
