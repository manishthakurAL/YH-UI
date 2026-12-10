import { LightningElement, wire, api } from 'lwc';
import { gql, graphql } from 'lightning/uiGraphQLApi';
import ALERT_ICONS from '@salesforce/resourceUrl/YHicons';
import getAllConfigs from '@salesforce/apex/AlertController.getAllConfigs';
import AlertAccountService from 'c/alertAccountService';
import { groupAlerts } from './alertGrouping';

const VIEW_GROUPS = 'groups';
const VIEW_SUBMENU = 'submenu';
const VIEW_NOTES = 'notes';

export default class AlertPersonAccountModule extends LightningElement {
    @api recordId;

    categories = [];
    view = VIEW_GROUPS;
    selectedCategoryKey = null;
    selectedSubCategoryKey = null;
    isLoading = true;
    hasError = false;
    errorMessage = '';
    showEmptyState = false;
    configs = [];
    alertMaps = [];
    contactId = null;
    isConfigLoaded = false;
    isAlertMapLoaded = false;
    pendingFocus = false;

    // ===== Wires =====

    @wire(getAllConfigs, { viewType: 'Person Account View' })
    wiredGetConfig({ error, data }) {
        if (data) {
            this.configs = data;
            this.isConfigLoaded = true;
            this.processAllData();
        } else if (error) {
            this.handleError(error, 'Failed to load alert configuration');
        }
    }

    @wire(graphql, { query: '$accountQuery', variables: '$accountContextVariables' })
    getAccountResult({ data, errors }) {
        if (data) {
            const contactId = AlertAccountService.getContactId(data);
            if (contactId) {
                this.contactId = contactId;
            } else {
                this.handleError(null, 'Contact ID is not available. Unable to fetch alerts.');
            }
        } else if (errors) {
            this.handleError(errors, 'Failed to load the person account contact');
        }
    }

    @wire(graphql, { query: '$alertMapQuery', variables: '$varContactId' })
    getAlertMapResult({ data, errors }) {
        if (data) {
            this.alertMaps = this.extractAlertMapData(data);
            this.isAlertMapLoaded = true;
            this.processAllData();
        } else if (errors) {
            this.handleError(errors, 'Failed to load alerts');
        }
    }

    // ===== Data processing =====

    extractAlertMapData(graphqlData) {
        const edges = graphqlData?.uiapi?.query?.AlertMap?.edges || [];
        return edges.map(({ node }) => {
            const alert = node.Alert__r || {};
            const startDateRaw = alert.StartDate__c?.value || null;
            const endDateRaw = alert.EndDate__c?.value || null;
            return {
                id: node.Id,
                alertId: node.Alert__c?.value,
                type: alert.Type__c?.value || '',
                category: alert.Category__c?.value || '',
                subcategory: alert.SubCategory__c?.value || '',
                note: node.Notes__c?.value || alert.Notes__c?.value || '',
                startDateRaw: startDateRaw,
                startDate: this.formatDate(startDateRaw),
                endDate: this.formatDate(endDateRaw)
            };
        });
    }

    processAllData() {
        if (this.isConfigLoaded && this.isAlertMapLoaded) {
            try {
                this.categories = groupAlerts(this.alertMaps, this.configs, {
                    canView: () => true,
                    canViewNotes: (config) => this.hasNotes(config),
                    iconFor: (iconName) => this.getIconUrl(iconName)
                });
                this.showEmptyState = this.categories.length === 0;
                this.hasError = false;
                this.isLoading = false;
                this.ensureSelectionStillExists();
            } catch (error) {
                this.handleError(error, 'Failed to process alert data');
            }
        }
    }

    ensureSelectionStillExists() {
        if (this.view !== VIEW_GROUPS && !this.selectedCategory) {
            this.showGroups();
        } else if (this.view === VIEW_NOTES && !this.selectedSubCategory) {
            this.view = VIEW_SUBMENU;
        }
    }

    // Whether this alert sub category has a notes view ("Notes Expected" in AlertConfig__mdt).
    hasNotes(config) {
        return Boolean(config.ShowNotesToFSDispatchers__c || config.ShowNotesToFSResource__c);
    }

    getIconUrl(iconName) {
        const name = iconName || 'General_alert';
        return name.includes(':')
            ? { iconPath: name, isStandardIcon: true }
            : { iconPath: `${ALERT_ICONS}/${name}.png`, isStandardIcon: false };
    }

    formatDate(dateString) {
        let formatted = '';
        if (dateString) {
            const date = new Date(dateString);
            formatted = Number.isNaN(date.getTime())
                ? dateString
                : date.toLocaleDateString('en-GB', { day: '2-digit', month: '2-digit', year: 'numeric', timeZone: 'UTC' });
        }
        return formatted;
    }

    handleError(error, defaultMessage) {
        let message = defaultMessage;
        if (Array.isArray(error) && error.length) {
            message = error.map((e) => e.message).join(', ');
        } else if (error?.body?.message) {
            message = error.body.message;
        } else if (error?.message) {
            message = error.message;
        }
        console.error(defaultMessage, error);
        this.errorMessage = message;
        this.hasError = true;
        this.isLoading = false;
    }

    // ===== View state =====

    get hasData() {
        return this.categories.length > 0 && !this.isLoading && !this.hasError;
    }

    get showCategoryView() {
        return this.view === VIEW_GROUPS;
    }

    get showSubCategoryView() {
        return this.view === VIEW_SUBMENU && !!this.selectedCategory;
    }

    get showNoteView() {
        return this.view === VIEW_NOTES && !!this.selectedSubCategory;
    }

    get selectedCategory() {
        return this.categories.find((category) => category.key === this.selectedCategoryKey);
    }

    get selectedSubCategory() {
        return this.selectedCategory?.subCategories.find((row) => row.key === this.selectedSubCategoryKey);
    }

    // ===== Navigation =====

    handleCategoryClick(event) {
        this.selectedCategoryKey = event.currentTarget.dataset.key;
        this.selectedSubCategoryKey = null;
        this.view = VIEW_SUBMENU;
        this.focusHeadingAfterRender();
    }

    handleSubCategoryClick(event) {
        const { key, category } = event.currentTarget.dataset;
        if (category) {
            this.selectedCategoryKey = category;
        }
        const row = this.selectedCategory?.subCategories.find((sub) => sub.key === key);
        if (row?.isNoteVisible) {
            this.selectedSubCategoryKey = key;
            this.view = VIEW_NOTES;
            this.focusHeadingAfterRender();
        }
    }

    handleIconClick(event) {
        event.stopPropagation();
        this.handleSubCategoryClick(event);
    }

    handleBackToSubmenu() {
        this.selectedSubCategoryKey = null;
        this.view = VIEW_SUBMENU;
        this.focusHeadingAfterRender();
    }

    handleBackToGroups() {
        this.showGroups();
        this.focusHeadingAfterRender();
    }

    showGroups() {
        this.selectedCategoryKey = null;
        this.selectedSubCategoryKey = null;
        this.view = VIEW_GROUPS;
    }

    focusHeadingAfterRender() {
        this.pendingFocus = true;
    }

    renderedCallback() {
        if (this.pendingFocus) {
            this.pendingFocus = false;
            const heading = this.template.querySelector('[data-view-heading]');
            if (heading) {
                heading.focus();
            }
        }
    }

    // ===== GraphQL =====

    get accountQuery() {
        return this.recordId ? AlertAccountService.getContactQuery() : undefined;
    }

    get accountContextVariables() {
        return { recordId: this.recordId };
    }

    get varContactId() {
        return { contactId: this.contactId };
    }

    get alertMapQuery() {
        return this.contactId
            ? gql`
                  query GetAlertMap($contactId: ID) {
                      uiapi {
                          query {
                              AlertMap: AlertMap__c(
                                  first: 1000
                                  where: {
                                      Contact__c: { eq: $contactId }
                                      Alert__r: {
                                          IsActive__c: { eq: true }
                                          Type__c: { in: ["Person", "Property", "Tenancy"] }
                                      }
                                  }
                                  orderBy: { Alert__r: { StartDate__c: { order: DESC } } }
                              ) {
                                  edges {
                                      node {
                                          Id
                                          Alert__c {
                                              value
                                          }
                                          Alert__r {
                                              Id
                                              Type__c @category(name: "record") {
                                                  value
                                              }
                                              Category__c @category(name: "record") {
                                                  value
                                              }
                                              SubCategory__c @category(name: "record") {
                                                  value
                                              }
                                              Notes__c @category(name: "record") {
                                                  value
                                              }
                                              StartDate__c @category(name: "record") {
                                                  value
                                              }
                                              EndDate__c @category(name: "record") {
                                                  value
                                              }
                                          }
                                          Notes__c @category(name: "record") {
                                              value
                                          }
                                      }
                                  }
                              }
                          }
                      }
                  }
              `
            : undefined;
    }
}