import { LightningElement, track } from 'lwc';
import getProperties from
    '@salesforce/apex/PropertyListViewController.getProperties';

export default class PropertyPagination extends LightningElement {

    @track properties = [];

    pageSize = 25;
    pageNumber = 1;

    columns = [
    { label: 'Property Name', fieldName: 'Name' },
    { label: 'Rent', fieldName: 'Rent__c', type: 'currency' },
    { label: 'Status', fieldName: 'Status__c' },
    { label: 'Furnishing', fieldName: 'Furnishing_Status__c' }
];

    minRent;
    maxRent;
    status;
    furnishing;

    statusOptions = [
        { label: 'Available', value: 'Available' },
        { label: 'Occupied', value: 'Occupied' }
    ];

    furnishingOptions = [
        { label: 'Furnished', value: 'Furnished' },
        { label: 'Semi-Furnished', value: 'Semi-Furnished' },
        { label: 'Unfurnished', value: 'Unfurnished' }
    ];

    connectedCallback() {
        this.loadProperties();
    }

    loadProperties() {
        getProperties({
            pageSize: this.pageSize,
            pageNumber: this.pageNumber,
            minRent: this.minRent,
            maxRent: this.maxRent,
            status: this.status,
            furnishing: this.furnishing
        })
        .then(result => {
            this.properties = result;
        })
        .catch(error => {
            console.error(error);
        });
    }

    // FILTER HANDLERS
    handleMinRent(event) {
        this.minRent = event.target.value;
    }

    handleMaxRent(event) {
        this.maxRent = event.target.value;
    }

    handleStatus(event) {
        this.status = event.target.value;
    }

    handleFurnishing(event) {
        this.furnishing = event.target.value;
    }

    applyFilters() {
        this.pageNumber = 1;
        this.loadProperties();
    }

    // PAGINATION
    handleNext() {
        this.pageNumber++;
        this.loadProperties();
    }

    handlePrevious() {
        if (this.pageNumber > 1) {
            this.pageNumber--;
            this.loadProperties();
        }
    }
}