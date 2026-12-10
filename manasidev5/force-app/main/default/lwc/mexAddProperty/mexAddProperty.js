import { LightningElement, wire, api, track } from 'lwc';
import { getPicklistValues, getObjectInfo } from 'lightning/uiObjectInfoApi';
import { getRecord } from 'lightning/uiRecordApi';
import MUTUAL_EXCHANGE_OBJECT from '@salesforce/schema/YH_Mutual_Exchange__c';
import MUTUAL_EXCHANGE_APPLICANT_OBJECT from '@salesforce/schema/MutualExchangeApplicant__c';
import PROPERTY_TYPE_FIELD from '@salesforce/schema/YH_Mutual_Exchange__c.PropertyType__c';
import TENANT_TYPE_FIELD from '@salesforce/schema/MutualExchangeApplicant__c.TenantType__c';
import getPropertyMembers from '@salesforce/apex/MutualExchangeController.getPropertyMembers';

const PROPERTY_FIELDS = [
    'YH_Property__c.Name',
    'YH_Property__c.Address__Street__s',
    'YH_Property__c.Address__City__s',
    'YH_Property__c.Address__PostalCode__s',
    'YH_Property__c.Address__CountryCode__s'
];
export default class MexAddProperty extends LightningElement {

    @track _record = {}
    @track _oldRecord = {}
    @track applicants = [{id:1, disableDelete: true}]
    @api disableAction = false;
    @track _filterPropertyIds = [];
    @api defaultPropertyId;
    propertyMembers = []
    defaultPropertyAdded = false;
    defaultPropertyInitialized = false;
    columns = [
        { label: 'Name', fieldName: 'name', type: 'text', hideDefaultActions: true, },
        { label: 'type', fieldName: 'type', type: 'text', hideDefaultActions: true, },
        { label: 'Email', fieldName: 'email', type: 'email', hideDefaultActions: true, },
        { label: 'Phone', fieldName: 'phone', type: 'phone', hideDefaultActions: true, },
    ];

    @wire(getObjectInfo, { objectApiName: MUTUAL_EXCHANGE_OBJECT })
    mutualExchangeObjectInfo;
    @wire(getObjectInfo, { objectApiName: MUTUAL_EXCHANGE_APPLICANT_OBJECT })
    mutualExchangeApplicantObjectInfo;

    @wire(getPicklistValues, { recordTypeId: '$mutualExchangeObjectInfo.data.defaultRecordTypeId', fieldApiName: PROPERTY_TYPE_FIELD })
    propertyTypePicklistValue;

    @wire(getPicklistValues, { recordTypeId: '$mutualExchangeApplicantObjectInfo.data.defaultRecordTypeId', fieldApiName: TENANT_TYPE_FIELD })
    tenantTypePicklistValue;

    @wire(getPropertyMembers, { propertyId: '$_record.propertyId'})
    wiredGetPropertyMembers({ error, data }) {
        if (data) {
            this.propertyMembers = data.map(value => {
                return {
                    id: value.Id,
                    name:value.Contact__r.Name,
                    type:value.Type__c,
                    email:value.Contact__r.Email,
                    phone:value.Contact__r.Phone?value.Contact__r.Phone:value.Contact__r.MobilePhone,
                    agreementType:value.Tenancy__r.YH_AgreementType__c,
                }
            });
            if (data.length > 0) {
                this.applicants = data.map(value => {
                    return {
                        id: value.Id,
                        applicantId:value.Contact__c,
                        applicantName: value.Contact__r.Name,
                        applicantEmail: value.Contact__r.Email,
                        applicantPhone:value.Contact__r.Phone?value.Contact__r.Phone:value.Contact__r.MobilePhone,
                        applicantInfo: value.Contact__r.Email + ' • ' + value.Contact__r.MobilePhone,
                        tenantType : value.Type__c,
                    }
                });
            } else {
                this.applicants = [{id:1, disableDelete: true}]
            }

            if (
                this.defaultPropertyId && 
                !this.defaultPropertyAdded &&
                this._record.propertyId === this.defaultPropertyId
            ) {
                this.defaultPropertyAdded = true;
                this.dispatchEvent(
                    new CustomEvent('defaultpropertyloaded', {
                        detail: this.getExchangePropertyInfo()
                    })
                );
                this.reset();
            }
        }
    }

    @wire(getRecord, {
        recordId: '$defaultPropertyId',
        fields: PROPERTY_FIELDS
    })
    wiredDefaultProperty({ data, error }) {
        if (!data || !this.defaultPropertyId || this.defaultPropertyInitialized) {
            return;
        }

        this.defaultPropertyInitialized = true;
        this.initializeDefaultProperty(data);
        if (error) {
            console.log('>>> error @ MexAddProperty.wiredDefaultProperty:', JSON.stringify(error));
        }
    }

    handleChange(event) {
        var value;
        if(event.target.type === 'checkbox' || event.target.type === 'checkbox-button' || event.target.type === 'toggle'){
            value = event.target.checked;
        }else{
            value = event.target.value;
        }
        this._oldRecord = {...this._record}
        this._record = {
            ...this._record,
            [event.target.dataset.name]: value,
        };
        this.refreshUI();
    }

    refreshUI() {
        if (this._record.propertyType !== this._oldRecord.propertyType) {
            this.propertyMembers = [];
            this._record = {
                ...this._record,
                'propertyId': null,
            };
        }
    }

    populateProperty(recordData, propertyId, propertyName) {
        this._filterPropertyIds.push(propertyId);
        this._record = {
            ...this._record,
            propertyId,
            propertyName,
            propertyStreet: recordData?.Address__Street__s,
            propertyCity: recordData?.Address__City__s,
            propertyPostalCode: recordData?.Address__PostalCode__s,
            propertyCountry: recordData?.Address__CountryCode__s
        };
    }

    handlePropertyChange(event) {
        this.populateProperty(
            event.detail.data,
            event.detail.id + '',
            event.detail.title
        );
    }

    handleTenantTypeChange(event) {
        this.applicants.forEach(app => {
            if (app.id === parseInt(event.target.dataset.id)) {
                app.tenantType = event.target.value;
            } 
        })
    }

    handleAddressChange(event) {
        this._record = {
            ...this._record,
            'propertyStreet': event.target.street,
            'propertyCity': event.target.city,
            'propertyPostalCode': event.target.postalCode,
            'propertyCountry': event.target.country,
        }
    }

    handleContactChange(event) {
        this.applicants.forEach(app => {
            if (app.id === parseInt(event.target.dataset.id)) {
                app.applicantId = event.detail.id;
                app.applicantName = event.detail.title;
                app.applicantEmail = event.detail.data?.Email;
                app.applicantPhone = event.detail.data?.MobilePhone;
            } 
        })
    }

    handleApplicantAdd(event) {
        this.applicants.push({
            id: this.applicants.length + 1
        });
    }

    handleApplicantDelete(event) {
        this.applicants.splice(this.applicants.findIndex((app) => {
            return app.id === parseInt(event.target.dataset.id);
        }), 1);
    }

    get isInternal() {
        return this._record.propertyType === 'Internal';
    }

    get isExternal() {
        return this._record.propertyType === 'External';
    }

    @api getExchangePropertyInfo() {
        return {
            property : {...this._record},
            applicants : [...this.applicants],
            propertyMembers : [...this.propertyMembers],
        };
    }

    @api reset() {
        this._record = this._oldRecord = {};
        this.propertyMembers = [];
        this.applicants = [{id:1, disableDelete: true},]
    }

    @api checkValidity() {
        let isValid = true;
        this.template.querySelectorAll('.validate').forEach( inputField => {
            try{
                if (!inputField.checkValidity()) {
                    isValid = false;
                    inputField.reportValidity();
                }
            }catch(e){
                console.log('>>> error @ MexAddProperty.checkValidity ' + JSON.stringify(e))
            }
         });
        return isValid;
    }

    @api removeProperty(propertyId) {
        this._filterPropertyIds = this._filterPropertyIds.filter(item => item !== propertyId);
    }

    initializeDefaultProperty(propertyRecord) {
        this._record = {
            ...this._record,
            propertyType: 'Internal'
        };
    
        this.populateProperty(
            {
                Address__Street__s: propertyRecord.fields.Address__Street__s.value,
                Address__City__s: propertyRecord.fields.Address__City__s.value,
                Address__PostalCode__s: propertyRecord.fields.Address__PostalCode__s.value,
                Address__CountryCode__s: propertyRecord.fields.Address__CountryCode__s.value
            },
            propertyRecord.id,
            propertyRecord.fields.Name.value
        );
    }
}