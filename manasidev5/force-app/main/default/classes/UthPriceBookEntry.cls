public with sharing class UthPriceBookEntry {
    public static  PricebookEntry  create (Id pricebookId, Id productId) {      
        
        Id stdPbId = Test.getStandardPricebookId(); 
        PricebookEntry stdPbe = new PricebookEntry(
            Pricebook2Id = stdPbId,
            Product2Id   = productId,
            UnitPrice    = 100.00,
            IsActive     = true
        );
        insert stdPbe;

        PricebookEntry customPbe = new PricebookEntry(
            Pricebook2Id = pricebookId,
            Product2Id = productId,
            UnitPrice = 95.00, // discounted in custom PB
            IsActive = true,
            UseStandardPrice = false
        );
        insert customPbe;
        return customPbe;
    }

    public static List<PricebookEntry> getAll(){
        return Database.query('SELECT '+
            String.join(new List<String>(PricebookEntry.getSObjectType().getDescribe().fields.getMap().keySet()), ',') +
                        //add more feilds from related object as and wehn required
            ' FROM PricebookEntry WHERE Pricebook2.IsStandard = FALSE  '
        );
    }

    public static List<PricebookEntry> createPricebookEntryList( Id pricebookId, List<Product2> products, List<Decimal> unitPrices ) {
        List<PricebookEntry> standardPricebookEntries = new List<PricebookEntry>();
        List<PricebookEntry> customPricebookEntries = new List<PricebookEntry>();
        Id standardPricebookId = Test.getStandardPricebookId();

        for (Integer i = 0; i < products.size(); i++) {
            standardPricebookEntries.add( new PricebookEntry(
                                                Pricebook2Id = standardPricebookId,
                                                Product2Id = products[i].Id,
                                                UnitPrice = 100.00,
                                                IsActive = true
                                            )
                                        );

            customPricebookEntries.add( new PricebookEntry(
                                                Pricebook2Id = pricebookId,
                                                Product2Id = products[i].Id,
                                                UnitPrice = unitPrices[i],
                                                IsActive = true,
                                                UseStandardPrice = false
                                            )
                                        );
        }

        insert standardPricebookEntries;
        insert customPricebookEntries;

        return customPricebookEntries;
    }
}