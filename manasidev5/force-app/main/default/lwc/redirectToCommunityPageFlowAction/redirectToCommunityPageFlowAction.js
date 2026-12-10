import { LightningElement, api } from 'lwc';
import { NavigationMixin } from "lightning/navigation";


export default class RedirectToCommunityPageFlowAction extends NavigationMixin(LightningElement) {
    @api redirectPage;

    @api invoke() {
        if (this.redirectPage) {
            this[NavigationMixin.Navigate]({
            type: 'comm__namedPage',
            attributes: {
                name: this.redirectPage   // developer name of the page
            }
            });
        }
    }
}