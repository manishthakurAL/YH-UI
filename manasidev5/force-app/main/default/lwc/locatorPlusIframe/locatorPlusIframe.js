import { LightningElement, api} from 'lwc';

export default class LocatorPlusIframe extends LightningElement {
    @api portalRepairsEmail;
    @api iframeUrl;
}