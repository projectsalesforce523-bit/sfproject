import { LightningElement, api, track, wire } from 'lwc';
import getFlightSeats from '@salesforce/apex/SeatController.getFlightSeats';
import initializeSeats from '@salesforce/apex/SeatController.initializeSeats';

export default class SeatMap extends LightningElement {
    @api flightId;
    @track seats = [];
    @track selectedSeat = null;
    @track error = '';
    @track isLoading = false;

    connectedCallback() {
        if (this.flightId) {
            this.loadSeats();
        }
    }

    loadSeats() {
        this.isLoading = true;
        
        initializeSeats({ flightId: this.flightId })
            .then(() => {
                return getFlightSeats({ flightId: this.flightId });
            })
            .then(result => {
                this.seats = result;
                this.isLoading = false;
            })
            .catch(error => {
                this.error = error.body ? error.body.message : 'Error loading seats';
                this.isLoading = false;
            });
    }

    get seatRows() {
        if (!this.seats || this.seats.length === 0) return [];
        
        const rows = [];
        const seatsByRow = {};
        
        this.seats.forEach(seat => {
            const rowNumber = seat.Name.replace(/[A-Z]/g, '');
            if (!seatsByRow[rowNumber]) {
                seatsByRow[rowNumber] = [];
            }
            
            const seatObj = { ...seat };
            seatObj.cssClass = this.getSeatClass(seat);
            seatsByRow[rowNumber].push(seatObj);
        });
        
        Object.keys(seatsByRow).sort((a, b) => parseInt(a) - parseInt(b)).forEach(rowNum => {
            rows.push({
                number: rowNum,
                seats: seatsByRow[rowNum].sort((a, b) => a.Name.localeCompare(b.Name))
            });
        });
        
        return rows;
    }

    getSeatClass(seat) {
        let classes = ['seat-box'];
        
        if (seat.Is_Booked__c) {
            classes.push('booked');
        } else {
            classes.push('available');
        }
        
        if (seat.Class__c === 'First') {
            classes.push('first');
        } else if (seat.Class__c === 'Business') {
            classes.push('business');
        } else if (seat.Class__c === 'Premium Economy') {
            classes.push('premium');
        } else {
            classes.push('economy');
        }
        
        if (this.selectedSeat && this.selectedSeat.Id === seat.Id) {
            classes.push('selected');
        }
        
        return classes.join(' ');
    }

    handleSeatClick(event) {
        const seatId = event.currentTarget.dataset.seatId;
        const seat = this.seats.find(s => s.Id === seatId);
        
        if (seat && !seat.Is_Booked__c) {
            this.selectedSeat = seat;
        } else {
            this.error = 'This seat is already booked';
        }
    }

    handleConfirmSelection() {
        if (this.selectedSeat) {
            this.dispatchEvent(new CustomEvent('seatselected', {
                detail: {
                    seatId: this.selectedSeat.Id,
                    seatNumber: this.selectedSeat.Name,
                    seatClass: this.selectedSeat.Class__c
                }
            }));
        }
    }
}
