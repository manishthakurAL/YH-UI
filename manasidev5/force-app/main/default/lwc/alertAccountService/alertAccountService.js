import { gql } from 'lightning/uiGraphQLApi';
export default class AlertAccountService {
     static getContactQuery() {
        return gql`
            query GetContact($recordId: ID) {
                uiapi {
                    query {
                        Contact(
                            where: { AccountId: { eq: $recordId } }
                        ) {
                            edges {
                                node {
                                    Id
                                }
                            }
                        }
                    }
                }
            }
        `;
    }

    static getContactId( data) {
        return data.uiapi.query.Contact.edges[0]?.node.Id;
    }
}