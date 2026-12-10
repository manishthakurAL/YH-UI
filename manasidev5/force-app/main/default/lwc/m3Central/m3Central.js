import { LightningElement, api } from 'lwc';
import iframeUrlLabel from '@salesforce/label/c.M3CentralBaseURL';
import allowedOriginLabel from '@salesforce/label/c.LocatorPlusAllowedOrigin';

export default class M3Central extends LightningElement {
    @api profileId;
    @api wpm;
    @api portalRepairsEmail;
    iframeUrl;

    @api allowedOrigins = [allowedOriginLabel];

    messageListener;

    connectedCallback() {
        this.updateIframeUrl();
        this.messageListener = this.handleMessage.bind(this);
        window.addEventListener('message', this.messageListener);
    }

    disconnectedCallback() {
        window.removeEventListener('message', this.messageListener);
    }

    handleMessage(event) {
        if (!this.isOriginAllowed(event.origin)) {
            console.warn('Message received from unauthorized origin:', event.origin);
            return;
        }

        this.handleSorSubmission(event.data);
    }

    handleSorSubmission(data) {
        let parsed = data;
        if (typeof data === 'string') {
            try {
                parsed = JSON.parse(data);
            } catch (error) {
                console.warn('Could not parse iframe message as JSON:', data);
                return;
            }
        }

        if (!Array.isArray(parsed)) {
            console.warn('Unexpected iframe message shape:', data);
            return;
        }

        const rows = Array.isArray(parsed[0]) && Array.isArray(parsed[0][0]) ? parsed : [parsed];

        rows.forEach((row) => {
            const [sorDescriptionParts, location, note, sorCode] = row;
            if (!sorCode) {
                return;
            }
            const sorDescription = Array.isArray(sorDescriptionParts)
                ? sorDescriptionParts.join(', ')
                : sorDescriptionParts;

            this.dispatchEvent(new CustomEvent('iframeaction', {
                detail: { sorCode, sorDescription, location, note },
                bubbles: true,
                composed: true
            }));
        });
    }

    isOriginAllowed(origin) {
        return this.allowedOrigins.some(allowed => origin === allowed);
    }

    sendMessageToIframe(targetWindow, targetOrigin, message) {
        if (!targetWindow) {
            const iframe = this.template.querySelector('iframe');
            if (iframe && iframe.contentWindow) {
                targetWindow = iframe.contentWindow;
            } else {
                console.error('Cannot find iframe window');
                return;
            }
        }
        targetOrigin = targetOrigin || this.allowedOrigins[0];
        targetWindow.postMessage(message, targetOrigin);
    }

    handleIframeLoad() {
        const iframe = this.template.querySelector('iframe');
        if (iframe && iframe.contentWindow) {
            setTimeout(() => {
                this.sendMessageToIframe(iframe.contentWindow, this.allowedOrigins[0], {
                    type: 'PARENT_READY',
                    payload: {
                        message: 'Lightning component is ready to communicate'
                    }
                });
            }, 1000);
        }
    }

    updateIframeUrl() {
        this.iframeUrl = `${iframeUrlLabel}?ID=${this.profileId}&wpm=${this.wpm}`;
    }
}