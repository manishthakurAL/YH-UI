public with sharing class PricebookEntryDecorator {
    public static String FIELD_ID {
        get {
            if(FIELD_ID == null ){
                FIELD_ID = PricebookEntry.Id.getDescribe().getName();
            }
            return FIELD_ID;
        }
        private set;
    }

    public static String FIELD_PRICEBOOK_ID {
        get {
            if(FIELD_PRICEBOOK_ID == null){
                FIELD_PRICEBOOK_ID = PricebookEntry.Pricebook2Id.getDescribe().getName();
            }
            return FIELD_PRICEBOOK_ID;
        }
        private set;
    }

    public static String FIELD_PRODUCT_ID {
        get {
            if (FIELD_PRODUCT_ID == null) {
                FIELD_PRODUCT_ID = PricebookEntry.Product2Id.getDescribe().getName();
            }
            return FIELD_PRODUCT_ID;
        }
        private set;
    }

    public static String FIELD_PRODUCT_CODE {
        get {
            if (FIELD_PRODUCT_CODE == null) {
                FIELD_PRODUCT_CODE = PricebookEntry.ProductCode.getDescribe().getName();
            }
            return FIELD_PRODUCT_CODE;
        }
        private set;
    }

    public static String FIELD_UOM {
        get {
            if (FIELD_UOM == null) {
                FIELD_UOM = PricebookEntry.UOM__c.getDescribe().getName();
            }
            return FIELD_UOM;
        }
        private set;
    }

    public static String FIELD_UNIT_PRICE {
        get {
            if(FIELD_UNIT_PRICE == null){
                FIELD_UNIT_PRICE = PricebookEntry.UnitPrice.getDescribe().getName();
            }
            return FIELD_UNIT_PRICE;
        }
        private set;
    }

    public static String FIELD_IS_ACTIVE {
        get {
            if (FIELD_IS_ACTIVE == null) {
                FIELD_IS_ACTIVE = PricebookEntry.IsActive.getDescribe().getName();
            }
            return FIELD_IS_ACTIVE;
        }
        private set;
    }
        
    public static String FIELD_PRICEBOOK_RELATIONSHIP {
        get {
            if (FIELD_PRICEBOOK_RELATIONSHIP == null) {
                FIELD_PRICEBOOK_RELATIONSHIP = PricebookEntry.Pricebook2Id.getDescribe().getRelationshipName(); 
            }
            return FIELD_PRICEBOOK_RELATIONSHIP;
        }
        private set;
    }
    
    public static String FIELD_PRICEBOOK_IS_STANDARD {
        get {
            if (FIELD_PRICEBOOK_IS_STANDARD == null) {
                FIELD_PRICEBOOK_IS_STANDARD = Pricebook2.IsStandard.getDescribe().getName();
            }
            return FIELD_PRICEBOOK_IS_STANDARD;
        }
        private set;
    }
}