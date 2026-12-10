public with sharing class WorkTypeSORService {
    private static final String SORT_BY_DESC = 'DESC';

    private Integer pageSize;
    private String cursorValue;
    private Id cursorRecordId;
    private String workTypeSortField;
    private String pricebookSortField;
    private String sortDirection; 
    private String searchTerm;

    public WorkTypeSORService(Integer pageSize, String cursorValue, Id cursorRecordId, String workTypeSortField,
                              String pricebookSortField, String sortDirection, String searchTerm ){
        this.pageSize = pageSize;
        this.cursorValue = cursorValue;
        this.cursorRecordId = cursorRecordId;
        this.workTypeSortField = workTypeSortField;
        this.pricebookSortField = pricebookSortField;
        this.sortDirection = sortDirection;
        this.searchTerm =  searchTerm;                      
    }

    public SearchSORResult getSorWorkTypes() {
        SearchSORResult result = new SearchSORResult();
        List<WorkType> workTypes = getWorkTypes();
        result.hasMore = workTypes.size() >= pageSize;
        if (!workTypes.isEmpty()) {
            Set<String> productCodes = new Set<String>();
            Map<String, WorkType> workTypesByProductCode = new Map<String, WorkType>();

            for (WorkType workType : workTypes) {
                if (String.isNotBlank(workType.Name)) {
                    productCodes.add(workType.Name);
                    workTypesByProductCode.put( workType.Name, workType );
                }
            }

            PricebookSORService pricebookService = new PricebookSORService( productCodes, pricebookSortField, sortDirection );
            List<PricebookEntry> pricebookEntries = pricebookService.getPricebookEntries();

            Map<String, PricebookEntry> pricebookEntriesByProductCode = new Map<String, PricebookEntry>();

            for (PricebookEntry pricebookEntry : pricebookEntries) {
                if (String.isNotBlank( pricebookEntry.ProductCode ) ) {
                    pricebookEntriesByProductCode.put( pricebookEntry.ProductCode, pricebookEntry );
                }
            }

            for (WorkType workType : workTypes) {
                PricebookEntry pricebookEntry = pricebookEntriesByProductCode.get( workType.Name );

                if (pricebookEntry != null) {
                    result.rows.add( new SORDetails( workType, pricebookEntry));
                } else {
                    result.rows.add( new SORDetails( workType, null));
                }
            }

            WorkType lastRecord = workTypes[workTypes.size() - 1];
            result.cursorValue = getCursorValue( lastRecord );
            result.cursorRecordId = lastRecord.Id;
        }

        return result;
    }

    private List<WorkType> getWorkTypes() {
        QueryBuilder queryBuilder = new QueryBuilder( WorkType.SObjectType ).addFields( new List<String>{
                                                                                                WorkTypeDecorator.FIELD_ID,
                                                                                                WorkTypeDecorator.FIELD_NAME,
                                                                                                WorkTypeDecorator.FIELD_DESCRIPTION,
                                                                                                WorkTypeDecorator.FIELD_DESCRIPTION_CUSTOM
                                                                                            }
                                                                                        )
                                                                                        .setLimit( pageSize);

        List<QueryBuilder.Condition> conditions = new List<QueryBuilder.Condition>();
        conditions.add( new QueryBuilder.CompareCondition( WorkTypeDecorator.FIELD_TERRITORY_GROUP ).eq('') );

        if (String.isNotBlank(searchTerm)) {
            String searchValue =  searchTerm.trim() ;
            QueryBuilder.ComplexCondition searchCondition = new QueryBuilder.ComplexCondition().startCondition(
                                                                        new QueryBuilder.LikeCondition( WorkTypeDecorator.FIELD_NAME ).likeAnyBoth(searchValue) ).orCondition(
                                                                        new QueryBuilder.LikeCondition( WorkTypeDecorator.FIELD_DESCRIPTION_CUSTOM).likeAnyBoth(searchValue)
                                                                    );
            conditions.add(searchCondition);
        }
        
        if (String.isNotBlank(cursorValue) && cursorRecordId != null) {
            String escapedCursorValue = '\'' + String.escapeSingleQuotes( cursorValue ) + '\'';
            String escapedCursorRecordId = '\'' + String.escapeSingleQuotes( String.valueOf( cursorRecordId ) ) + '\'';

            QueryBuilder.Condition sortComparison;
            QueryBuilder.Condition idComparison;

            if (sortDirection == SORT_BY_DESC ) {
                sortComparison = new QueryBuilder.LiteralCondition( workTypeSortField ).lt( escapedCursorValue );
                idComparison = new QueryBuilder.LiteralCondition(  WorkTypeDecorator.FIELD_ID ).lt(  escapedCursorRecordId );
            } else {
                sortComparison = new QueryBuilder.LiteralCondition( workTypeSortField ).gt( escapedCursorValue );
                idComparison = new QueryBuilder.LiteralCondition(  WorkTypeDecorator.FIELD_ID ).gt( escapedCursorRecordId );
            }

            QueryBuilder.ComplexCondition sameValueCondition = new QueryBuilder.ComplexCondition().startCondition( new QueryBuilder.CompareCondition( workTypeSortField ).eq( cursorValue ) ).andCondition( idComparison );
            QueryBuilder.ComplexCondition cursorCondition = new QueryBuilder.ComplexCondition().startCondition( sortComparison ).orCondition( sameValueCondition );
            conditions.add( cursorCondition );
        }

        if (!conditions.isEmpty()) {
            queryBuilder.addConditions().add(conditions).endConditions();
        }

        if (sortDirection == SORT_BY_DESC ) {
            queryBuilder.addOrderDesc(workTypeSortField).addOrderDesc( WorkTypeDecorator.FIELD_ID);
        } else {
            queryBuilder.addOrderAsc(workTypeSortField).addOrderAsc( WorkTypeDecorator.FIELD_ID);
        }

        List<WorkType> workTypes = new List<WorkType>();
        for ( SObject record : queryBuilder.toList() ) {
            workTypes.add( (WorkType) record );
        }

        return workTypes;
    }

    private String getCursorValue( WorkType workType ) {
        String result;
        Object value = workType.get(workTypeSortField);
        if (value != null) {
            result = String.valueOf(value);
        }
        return result;
    }

    public class SearchSORResult {
        @AuraEnabled public List<SORDetails> rows { get; set; }
        @AuraEnabled public String cursorValue { get; set; }
        @AuraEnabled public Id cursorRecordId { get; set; }
        @AuraEnabled public Boolean hasMore { get; set; }

        public SearchSORResult() {
            rows = new List<SORDetails>();
            hasMore = false;
        }
    }

    public class SORDetails {
        @AuraEnabled public WorkType wtRec;
        @AuraEnabled public PricebookEntry pbeRec;   
        
        public SORDetails(WorkType wtRec, PricebookEntry pbeRec){
            this.wtRec = wtRec;
            this.pbeRec = pbeRec;
        }
    }
}