import { LightningElement } from 'lwc';
import didntFindTryThese from '@salesforce/label/c.DidntFindTryThese';
import visitYHWebsite from '@salesforce/label/c.VisitYHWebsite';
import keyPartnerAndSupportServices from '@salesforce/label/c.KeyPartnerAndSupportServices';
import stillCantFindIt from '@salesforce/label/c.StillCantFindIt';
import callourCEC from '@salesforce/label/c.CallourCEC';
import cecPhoneNumber from '@salesforce/label/c.CECPhoneNumber';




export default class KnowledgeSearchWithFurtherSupportInfo extends LightningElement {
    
    label = {
        didntFindTryThese,
        visitYHWebsite,
        keyPartnerAndSupportServices,
        stillCantFindIt,
        callourCEC,
        cecPhoneNumber
    };

    formattedPhone = this.label.cecPhoneNumber.replace(/\s+/g, '');

    openWebsite() {
        window.open(
            'https://www.yorkshirehousing.co.uk',
            '_blank'
        );
    }

    openPartners() {
        // Navigate to support page
        window.open(
            'https://www.yorkshirehousing.co.uk/your-home/help-and-support/',
            '_blank'
        );
    }
}