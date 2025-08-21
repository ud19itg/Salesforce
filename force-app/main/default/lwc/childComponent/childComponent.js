import { LightningElement, wire, api } from 'lwc';
import getContactDetails from '@salesforce/apex/ContactController.getContactDetails';

export default class ChildComponent extends LightningElement {
    @api contactId;
    contact;
    error;

    @wire(getContactDetails, { contactId: '$contactId' })
    wiredContact({ error, data }) {
        if (data) {
            this.contact = data;
            this.error = undefined;
        } else if (error) {
            this.error = error.body.message;
            this.contact = undefined;
        }
    }
}