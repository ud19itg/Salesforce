import { LightningElement } from 'lwc';

export default class Demo extends LightningElement {

    text = " ";
    handleChange(event){
        this.text = event.target.value;
    }
}