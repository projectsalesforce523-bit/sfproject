import { LightningElement, track } from 'lwc';
import createPassenger from '@salesforce/apex/PassengerController.createPassenger';

export default class PassengerDetails extends LightningElement {
    @track passengerName = '';
    @track email = '';
    @track phone = '';
    @track passportNumber = '';
    @track dateOfBirth = '';
    @track error = '';
    @track isLoading = false;

    handleNameChange(event) {
        this.passengerName = event.target.value;
    }

    handleEmailChange(event) {
        this.email = event.target.value;
    }

    handlePhoneChange(event) {
        this.phone = event.target.value;
    }

    handlePassportChange(event) {
        this.passportNumber = event.target.value;
    }

    handleDobChange(event) {
        this.dateOfBirth = event.target.value;
    }

    handleSavePassenger() {
        if (!this.validateInputs()) {
            this.error = 'Please fill in all required fields';
            return;
        }

        this.isLoading = true;
        this.error = '';

        createPassenger({
            name: this.passengerName,
            email: this.email,
            phone: this.phone,
            passportNumber: this.passportNumber,
            dateOfBirth: this.dateOfBirth
        })
        .then(result => {
            this.isLoading = false;
            this.dispatchEvent(new CustomEvent('passengersaved', {
                detail: { passengerId: result.Id }
            }));
        })
        .catch(error => {
            this.error = error.body ? error.body.message : 'Error saving passenger details';
            this.isLoading = false;
        });
    }

    validateInputs() {
        return this.passengerName && this.email && this.phone && 
               this.passportNumber && this.dateOfBirth;
    }
}
