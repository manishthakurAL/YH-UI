import { LightningElement } from 'lwc';

export default class RefreshScreenFlowPage extends LightningElement {
    connectedCallback() {
        window.location.reload()
    }
}