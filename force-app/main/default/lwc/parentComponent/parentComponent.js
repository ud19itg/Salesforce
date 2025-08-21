import { LightningElement, track } from 'lwc';
import getContactList from '@salesforce/apex/ContactController.getContactList';

export default class parentComponent extends LightningElement {
    @track contacts;
    @track error;
    @track selectedContactId;

    connectedCallback() {
        getContactList()
            .then(result => {
                this.contacts = result;
            })
            .catch(error => {
                this.error = error.body.message;
            });
    }

    handleClick(event) {
        this.selectedContactId = event.target.dataset.id;
    }
}