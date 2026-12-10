public with sharing class SORSearchController {
    private static final Integer PAGE_SIZE = 50;

    private static final String SORT_DESCRIPTION = 'description';
    private static final String SORT_UOM = 'uom';
    private static final String SORT_UNIT_PRICE = 'unitPrice';

    @AuraEnabled(cacheable=true)
    public static WorkTypeSORService.SearchSORResult getSorWorkTypes( String cursorSorCode, Id cursorRecordId, String sortField, 
                                                                      String sortDirection, String searchTerm ) { 
        String workTypeSortField = getWorkTypeSortField(sortField);
        String pricebookSortField = getPricebookSortField(sortField);

        WorkTypeSORService wtSOR = new WorkTypeSORService( PAGE_SIZE, cursorSorCode, cursorRecordId, workTypeSortField, 
                                                   pricebookSortField, sortDirection, searchTerm  );
        return wtSOR.getSorWorkTypes();
    }

    private static String getWorkTypeSortField(String sortField) {
        String workTypeSortField = WorkTypeDecorator.FIELD_NAME;
        if (sortField == SORT_DESCRIPTION) {
            workTypeSortField = WorkTypeDecorator.FIELD_DESCRIPTION_CUSTOM;
        }

        return workTypeSortField;
    }

    private static String getPricebookSortField(String sortField) {
        String pricebookSortField;
        if (sortField == SORT_UOM) {
            pricebookSortField = PricebookEntryDecorator.FIELD_UOM;
        } else if (sortField == SORT_UNIT_PRICE) {
            pricebookSortField = PricebookEntryDecorator.FIELD_UNIT_PRICE;
        }

        return pricebookSortField;
    }
}