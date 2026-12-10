import { LightningElement, api } from 'lwc';
import {
    FlowAttributeChangeEvent,
    FlowNavigationNextEvent,
    FlowNavigationFinishEvent
} from 'lightning/flowSupport';
import handleSors from '@salesforce/apex/DiagnosticToolController.handleSors';

const NO_HANDLER = 'None';
const RETURN_TO_FLOW_HANDLER = 'DTSorResultHandlerReturnToFlowImpl';

export default class DiagnosticAndLoggingTool extends LightningElement {

    @api profileId;
    @api wpm;
    @api portalRepairEmail;
    @api sorResultHandler = NO_HANDLER;
    @api selectedSors = [];
    @api availableActions = [];

    isProcessing = false;
    errorMessage;
    _showSorSearch = true;
    _showSORAddedList = true;

    @api
    get showSorSearch() {
        return this._showSorSearch;
    }
    set showSorSearch(value) {
        this._showSorSearch = value !== false && value !== 'false';
    }

    @api
    get showSORAddedList() {
        return this._showSORAddedList;
    }
    set showSORAddedList(value) {
        this._showSORAddedList = value !== false && value !== 'false';
    }

    @api
    get sorList() {
        const sorAdded = this.template.querySelector('c-sor-added-list');
        return sorAdded ? sorAdded.sorList : [];
    }

    get tabsetLargeDeviceSize() {
        return this.showSORAddedList ? 8 : 12;
    }

    get showSubmitButton() {
        return !!this.sorResultHandler && this.sorResultHandler !== NO_HANDLER;
    }

    get isSubmitDisabled() {
        return this.isProcessing || this.sorList.length === 0;
    }

    async handleSubmit() {
        this.errorMessage = undefined;
        this.isProcessing = true;
        const sors = this.sorList.map(({ sorCode, sorDescription, location, note }) => ({
            sorCode,
            sorDescription,
            location,
            note
        }));

        try {
            await handleSors({ handlerName: this.sorResultHandler, sors });
            if (this.sorResultHandler === RETURN_TO_FLOW_HANDLER) {
                this.returnToFlow(sors);
            }
        } catch (error) {
            this.errorMessage = error?.body?.message || error?.message || 'Unable to process the selected SORs.';
        } finally {
            this.isProcessing = false;
        }
    }

    returnToFlow(sors) {
        this.selectedSors = sors;
        this.dispatchEvent(new FlowAttributeChangeEvent('selectedSors', sors));

        if (this.availableActions.includes('NEXT')) {
            this.dispatchEvent(new FlowNavigationNextEvent());
        } else if (this.availableActions.includes('FINISH')) {
            this.dispatchEvent(new FlowNavigationFinishEvent());
        }
    }

    handleSorsAdded(event) {
        const payload = event.detail;
        if (!payload) {
            return;
        }
        const sorAdded = this.template.querySelector('c-sor-added-list');
        if (!sorAdded) {
            return;
        }
        const sors = Array.isArray(payload) ? payload  : [payload];
        sors.forEach((sor) => {  if (sor?.sorCode) { 
                                     sorAdded.addSor(sor);  
                                    } 
                              });
    }
}