import { LightningElement, track } from 'lwc';
import { NavigationMixin } from 'lightning/navigation';
import searchFlights from '@salesforce/apex/FlightController.searchFlights';

export default class FlightSearch extends NavigationMixin(LightningElement) {
    @track origin = '';
    @track destination = '';
    @track departureDate = '';
    @track flights = [];
    @track error = '';
    @track isLoading = false;

    handleOriginChange(event) {
        this.origin = event.target.value;
    }

    handleDestinationChange(event) {
        this.destination = event.target.value;
    }

    handleDateChange(event) {
        this.departureDate = event.target.value;
    }

    handleSearch() {
        if (!this.origin || !this.destination || !this.departureDate) {
            this.error = 'Please fill in all search fields';
            return;
        }

        this.isLoading = true;
        this.error = '';
        this.flights = [];

        searchFlights({
            origin: this.origin,
            destination: this.destination,
            departureDate: this.departureDate
        })
        .then(result => {
            this.flights = result;
            this.isLoading = false;
            if (result.length === 0) {
                this.error = 'No flights found for your search criteria';
            }
        })
        .catch(error => {
            this.error = error.body ? error.body.message : 'An error occurred while searching flights';
            this.isLoading = false;
        });
    }

    handleBookFlight(event) {
        const flightId = event.target.dataset.flightId;
        this.dispatchEvent(new CustomEvent('flightselected', {
            detail: { flightId: flightId }
        }));
    }
}
