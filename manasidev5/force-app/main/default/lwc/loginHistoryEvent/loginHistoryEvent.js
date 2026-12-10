import { LightningElement, api } from 'lwc';
import hasRestrictedAccess from '@salesforce/customPermission/CP_loginHistoryTimelinePermission';
import NORMALIZEDHEADER_ACCT_NOT_REG from '@salesforce/label/c.NORMALIZEDHEADER_ACCT_NOT_REG';

export default class LoginHistoryEvent extends LightningElement {
    @api session;
    @api sessionIndex = 0;
    @api dateLabel;
    @api isMostRecent = false;
    hasRestrictedAccess = hasRestrictedAccess;    

     // Each session card starts collapsed
    isExpanded = false;

    connectedCallback() {
        this.isExpanded = this.isMostRecent;
    }

    get ariaExpanded() {
        return String(this.isExpanded);
    }

    get toggleIcon() {
        return this.isExpanded ? 'utility:chevrondown' : 'utility:chevronright';
    }

    get toggleAlternativeText() {
        return this.isExpanded ? 'Collapse session details' : 'Expand session details';
    }

    get contentId() {
        return `session-card-content-${this.sessionIndex}`;
    }

    handleCardToggle() {
        this.isExpanded = !this.isExpanded;
    }

    get viewModel() {
        const session = this.session || {};
        const stages = this.mapStages( session.stageDetails);
        const detailRows = this.mapDetailRows( session.detailRows );
        const tone = this.resolveCardTone( session.header, stages );

        return {
            header: session.header || 'Login Activity',
            subHeader: session.subHeader || '',
            stages,
            detailRows,
            tone,
            hasStages: stages.length > 0,
            hasDetailRows: detailRows.length > 0
        };
    }

    get cardClass() {
        return (
            `history-card ` +
            `history-card_${this.viewModel.tone}`
        );
    }

    mapStages(stageDetails) {
        if (!Array.isArray(stageDetails)) {
            return [];
        }

        const validStages = stageDetails.filter(
            (stage) => stage && stage.stageStatus
        );

        return validStages.map((stage, index) => {
            const normalized = this.normalizeStatus(stage.stageStatus);
            const tone = this.isFailureStatus(normalized)
                ? 'error'
                : 'success';

            const additionalItems = this.mapAdditionalInformation(
                stage.additionalInformation,
                index
            );

            const activityDateTime = this.formatActivityDateTime(
                stage.activityLoginTime
            );

            return {
                key: `session-${this.sessionIndex}-stage-${index}`,
                title: this.getStageTitle(
                    normalized,
                    stage.stageStatus
                ),
                subStatus: stage.stageSubStatus || '',
                tone,

                activityDate: activityDateTime.date,
                activityTime: activityDateTime.time,
                activityDateTimeValue: stage.activityLoginTime || '',
                hasActivityDateTime: Boolean(
                    activityDateTime.date || activityDateTime.time
                ),

                iconName: this.getIconName(normalized, tone),
                rowClass:
                    index === validStages.length - 1
                        ? 'timeline-row timeline-row_last'
                        : 'timeline-row',
                titleClass: `stage-title stage-title_${tone}`,
                iconContainerClass: `timeline-icon timeline-icon_${tone}`,
                iconClass: `stage-icon stage-icon_${tone}`,
                additionalItems,
                hasAdditionalInfo: additionalItems.length > 0
            };
        });
    }

    mapDetailRows(detailRows) {
        if (!Array.isArray(detailRows)) {
            return [];
        }

        return detailRows
            .map((row, index) => ({
                key: `session-${this.sessionIndex}-detail-${index}`,
                label: row?.label || '',
                value: row?.value || ''
            }))
            .filter(
                (row) =>
                    row.label ||
                    row.value
            );
    }

    mapAdditionalInformation( information, stageIndex ) {
        if (!information) {
            return [];
        }

        const entries = Object.entries(information);

        return entries.map(
            ([label, value], index) => ({
                key: `additional-${stageIndex}-${index}`,
                label: this.formatLabel(label),
                value: value === null || value === undefined ? '' : String(value),
                showSeparator: index < entries.length - 1
            })
        );
    }

    resolveCardTone(header, stages) {
        const normalizedHeader = this.normalizeStatus(header);
        
        if(normalizedHeader === NORMALIZEDHEADER_ACCT_NOT_REG){
            return 'black';
        } 
        else if ( this.isFailureStatus( normalizedHeader ) || stages.some( (stage) => stage.tone === 'error' ) ) {
            return 'error';
        }
        return 'success';
    }

    getStageTitle( normalizedStatus, originalStatus ) {
        const labels = { login_success: 'Successful login',
                         login_fail: 'Login failed',
                         login_failed: 'Login failed',
                         mfa_success: 'MFA verified',
                         mfa_fail: 'MFA failed',
                         mfa_failed: 'MFA failed',
                         password_reset: 'Password reset',
                         password_reset_completed: 'Password reset completed',
                         password_reset_not_completed: 'Password reset not completed',
                         password_reset_failed: 'Password reset failed'
                        };

        return ( labels[normalizedStatus] || originalStatus || 'Login activity' );
    }

    getIconName( normalizedStatus, tone ) {
        if ( normalizedStatus.includes('mfa') ) {
            return tone === 'error' ? 'utility:error' : 'utility:shield';
        }

        if ( normalizedStatus.includes('password') ) {
            return tone === 'error' ? 'utility:error' : 'utility:refresh';
        }

        return tone === 'error' ? 'utility:close' : 'utility:check';
    }

    isPasswordStatus(value) {
        return String(value || '').toLowerCase().includes('password');
    }

    isFailureStatus(value) { 
        const status = String(value || '').toLowerCase();
        return (
            status.includes('fail') ||
            status.includes('error') ||
            status.includes('blocked') ||
            status.includes('rejected') ||
            status.includes('not_completed')
        );
    }

    normalizeStatus(value) {
        return String(value || '').trim().toLowerCase().replace(/[\s-]+/g, '_');
    }

    formatLabel(value) {
        return String(value || '').replace(/_/g, ' ').replace(/\b\w/g,(character) =>character.toUpperCase());
    }

    formatActivityDateTime(value) {
        if (!value) {
            return {
                date: '',
                time: ''
            };
        }

        const date = new Date(value);

        if (Number.isNaN(date.getTime())) {
            return {
                date: '',
                time: ''
            };
        }

        return {
            date: date.toLocaleDateString('en-GB', {
                day: '2-digit',
                month: 'short'//,
                //year: 'numeric'
            }),
            time: date.toLocaleTimeString('en-GB', {
                hour: '2-digit',
                minute: '2-digit',
                hour12: false
            })
        };
    }
}