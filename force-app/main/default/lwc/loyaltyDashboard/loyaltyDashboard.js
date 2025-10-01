import { LightningElement, track } from 'lwc';
import getPassengerByEmail from '@salesforce/apex/PassengerController.getPassengerByEmail';
import getPassengerDashboard from '@salesforce/apex/PassengerController.getPassengerDashboard';

export default class LoyaltyDashboard extends LightningElement {
    @track email = '';
    @track dashboardData = null;
    @track error = '';
    @track isLoading = false;

    handleEmailChange(event) {
        this.email = event.target.value;
    }

    handleLoadDashboard() {
        if (!this.email) {
            this.error = 'Please enter your email';
            return;
        }

        this.isLoading = true;
        this.error = '';
        this.dashboardData = null;

        getPassengerByEmail({ email: this.email })
            .then(passenger => {
                if (passenger) {
                    return getPassengerDashboard({ passengerId: passenger.Id });
                } else {
                    throw new Error('No passenger found with this email');
                }
            })
            .then(result => {
                this.dashboardData = result;
                this.isLoading = false;
            })
            .catch(error => {
                this.error = error.body ? error.body.message : error.message || 'Error loading dashboard';
                this.isLoading = false;
            });
    }

    get redeemableAmount() {
        if (this.dashboardData && this.dashboardData.loyaltyPoints) {
            return '$' + (this.dashboardData.loyaltyPoints / 10).toFixed(2);
        }
        return '$0.00';
    }
}
