public with sharing class PricebookSORService {
    private static final String SORT_BY_DESC = 'DESC';
    
    private Set<String> productCodes;
    private String sortField;
    private String sortDirection;


    public PricebookSORService( Set<String> productCodes, String sortField, String sortDirection ) {
        this.productCodes = productCodes;
        this.sortField = sortField;
        this.sortDirection = sortDirection;
    }

    public List<PricebookEntry> getPricebookEntries() {
        List<PricebookEntry> pricebookEntries = new List<PricebookEntry>();
        
        if (productCodes != null && !productCodes.isEmpty()) {
            QueryBuilder queryBuilder = new QueryBuilder(PricebookEntry.SObjectType).addFields(
                                            new List<String>{ PricebookEntryDecorator.FIELD_ID,
                                                            PricebookEntryDecorator.FIELD_PRICEBOOK_ID,
                                                            PricebookEntryDecorator.FIELD_PRODUCT_ID,
                                                            PricebookEntryDecorator.FIELD_PRODUCT_CODE,
                                                            PricebookEntryDecorator.FIELD_UOM,
                                                            PricebookEntryDecorator.FIELD_UNIT_PRICE
                                                            }
                                                        );

            queryBuilder.addConditions().add(new QueryBuilder.CompareCondition(PricebookEntryDecorator.FIELD_IS_ACTIVE).eq(true))
                                        .add( new QueryBuilder.InCondition( PricebookEntryDecorator.FIELD_PRODUCT_CODE ).inCollection(productCodes) )
                                        .add( new QueryBuilder.CompareCondition(PricebookEntryDecorator.FIELD_PRICEBOOK_RELATIONSHIP+ '.' + PricebookEntryDecorator.FIELD_PRICEBOOK_IS_STANDARD).eq(false) )
                                        .endConditions();

        if (String.isNotBlank(sortField)) {
                QueryBuilder.Order sortOrder = new QueryBuilder.Order(sortField).setNullsOrderLast();
                QueryBuilder.Order idOrder = new QueryBuilder.Order( PricebookEntryDecorator.FIELD_ID);

                if (sortDirection == SORT_BY_DESC) {
                    sortOrder.setSortingOrderDesc();
                    idOrder.setSortingOrderDesc();
                } else {
                    sortOrder.setSortingOrderAsc();
                    idOrder.setSortingOrderAsc();
                }
                queryBuilder.addOrder( new QueryBuilder.Order[]{ sortOrder, idOrder } );
            }

            for (SObject record : queryBuilder.toList()) {
                pricebookEntries.add( (PricebookEntry) record );
            }
        }
        return pricebookEntries;
    }
}