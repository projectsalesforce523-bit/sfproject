import { LightningElement, track } from 'lwc';
import getPassengerByEmail from '@salesforce/apex/PassengerController.getPassengerByEmail';
import getPassengerBookings from '@salesforce/apex/BookingController.getPassengerBookings';
import checkInPassenger from '@salesforce/apex/BookingController.checkInPassenger';
import cancelBooking from '@salesforce/apex/BookingController.cancelBooking';

export default class MyBookings extends LightningElement {
    @track email = '';
    @track bookings = [];
    @track error = '';
    @track isLoading = false;

    handleEmailChange(event) {
        this.email = event.target.value;
    }

    handleLoadBookings() {
        if (!this.email) {
            this.error = 'Please enter your email';
            return;
        }

        this.isLoading = true;
        this.error = '';
        this.bookings = [];

        getPassengerByEmail({ email: this.email })
            .then(passenger => {
                if (passenger) {
                    return getPassengerBookings({ passengerId: passenger.Id });
                } else {
                    throw new Error('No passenger found with this email');
                }
            })
            .then(result => {
                this.bookings = result.map(booking => {
                    return {
                        ...booking,
                        canCheckIn: booking.Booking_Status__c === 'Confirmed' && booking.Payment_Status__c === 'Paid',
                        canCancel: booking.Booking_Status__c === 'Confirmed' || booking.Booking_Status__c === 'Waitlisted',
                        statusClass: this.getStatusClass(booking.Booking_Status__c)
                    };
                });
                this.isLoading = false;
            })
            .catch(error => {
                this.error = error.body ? error.body.message : error.message || 'Error loading bookings';
                this.isLoading = false;
            });
    }

    getStatusClass(status) {
        const statusMap = {
            'Confirmed': 'slds-theme_success',
            'Cancelled': 'slds-theme_error',
            'Waitlisted': 'slds-theme_warning',
            'Checked-In': 'slds-theme_info',
            'Delayed': 'slds-theme_warning'
        };
        return statusMap[status] || '';
    }

    handleCheckIn(event) {
        const bookingId = event.target.dataset.bookingId;
        
        checkInPassenger({ bookingId: bookingId })
            .then(() => {
                this.handleLoadBookings();
            })
            .catch(error => {
                this.error = error.body ? error.body.message : 'Error checking in';
            });
    }

    handleCancelBooking(event) {
        const bookingId = event.target.dataset.bookingId;
        
        cancelBooking({ bookingId: bookingId })
            .then(() => {
                this.handleLoadBookings();
            })
            .catch(error => {
                this.error = error.body ? error.body.message : 'Error cancelling booking';
            });
    }
}
