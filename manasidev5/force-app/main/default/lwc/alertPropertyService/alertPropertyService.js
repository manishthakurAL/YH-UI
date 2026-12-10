import { gql } from 'lightning/uiGraphQLApi';

export default class AlertPropertyService {

    static getObjectName(recordId) {
        if (!recordId) {
            return null;
        }

        const prefix = recordId.substring(0, 3);

        switch (prefix) {
            case '0WO':
                return 'WorkOrder';

            case '500':
                return 'Case';

            default:
                return null;
        }
    }

    static getQuery(recordId) {
        const objectName = this.getObjectName(recordId);

        switch (objectName) {
            case 'WorkOrder':
                return this.workOrderQuery;

            case 'Case':
                return this.caseQuery;

            default:
                return undefined;
        }
    }

    static getPropertyId(recordId, data) {
        const objectName = this.getObjectName(recordId);

        switch (objectName) {
            case 'WorkOrder':
                return data.uiapi.query.WorkOrder.edges[0]?.node.Property__c?.value;

            case 'Case':
                const caseRecord = data.uiapi.query.Case.edges[0]?.node;
                return caseRecord?.Property__c?.value
                ? caseRecord.Property__c.value
                : caseRecord?.Tenancy__r?.Property__c?.value;

            default:
                return null;
        }
    }

    static get workOrderQuery() {
        return gql`
            query GetWorkOrder($recordId: ID) {
                uiapi {
                    query {
                        WorkOrder(
                            where: { Id: { eq: $recordId } }
                        ) {
                            edges {
                                node {
                                    Id
                                    Property__c {
                                        value
                                    }
                                }
                            }
                        }
                    }
                }
            }
        `;
    }

    static get caseQuery() {
        return gql`
            query GetCase($recordId: ID) {
                uiapi {
                    query {
                        Case(
                            where: { Id: { eq: $recordId } }
                        ) {
                            edges {
                                node {
                                    Id
                                    Property__c {
                                        value
                                    }
                                    Tenancy__r {
                                        Property__c {
                                            value
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }
        `;
    }
}