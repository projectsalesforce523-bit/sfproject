import { LightningElement, api, track } from 'lwc';
import processPayment from '@salesforce/apex/PaymentController.processPayment';

export default class PaymentPage extends LightningElement {
    @api bookingId;
    @api amount;
    @track selectedMethod = 'Card';
    @track cardNumber = '';
    @track expiryDate = '';
    @track cvv = '';
    @track upiId = '';
    @track error = '';
    @track isLoading = false;

    paymentMethods = [
        { label: 'Credit/Debit Card', value: 'Card' },
        { label: 'UPI', value: 'UPI' },
        { label: 'Net Banking', value: 'NetBanking' },
        { label: 'Wallet', value: 'Wallet' }
    ];

    get showCardForm() {
        return this.selectedMethod === 'Card';
    }

    get showUpiForm() {
        return this.selectedMethod === 'UPI';
    }

    handleMethodChange(event) {
        this.selectedMethod = event.detail.value;
    }

    handleCardNumberChange(event) {
        this.cardNumber = event.target.value;
    }

    handleExpiryChange(event) {
        this.expiryDate = event.target.value;
    }

    handleCvvChange(event) {
        this.cvv = event.target.value;
    }

    handleUpiChange(event) {
        this.upiId = event.target.value;
    }

    handleProcessPayment() {
        if (!this.validatePayment()) {
            this.error = 'Please fill in all payment details';
            return;
        }

        this.isLoading = true;
        this.error = '';

        processPayment({
            bookingId: this.bookingId,
            amount: this.amount,
            paymentMethod: this.selectedMethod
        })
        .then(() => {
            this.isLoading = false;
            this.dispatchEvent(new CustomEvent('paymentcomplete'));
        })
        .catch(error => {
            this.error = error.body ? error.body.message : 'Error processing payment';
            this.isLoading = false;
        });
    }

    validatePayment() {
        if (this.selectedMethod === 'Card') {
            return this.cardNumber && this.expiryDate && this.cvv;
        } else if (this.selectedMethod === 'UPI') {
            return this.upiId;
        }
        return true;
    }
}
