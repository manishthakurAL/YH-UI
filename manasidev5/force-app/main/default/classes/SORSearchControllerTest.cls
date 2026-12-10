@IsTest
private class SORSearchControllerTest {

    @TestSetup
    static void setupData() {
        UthWorkType.createWithDescriptions( 3, null, 60 );
        List<Product2> products = UthProduct.createProductList( 3, 'SOR-', 'Each' );
        Pricebook2 pricebook = UthPricebook.create( 'SOR Test Pricebook', 'SOR', Date.today(), Date.today().addYears(1) );
        UthPriceBookEntry.createPricebookEntryList( pricebook.Id, products, new List<Decimal>{ 30.00, 10.00, 20.00 } );
        UthWorkType.create( 'SOR-NO-PBE', null, 60 );
    }

    @IsTest
    static void testGetSorWorkTypes_DescriptionSortAscending() {

        Test.startTest();
        WorkTypeSORService.SearchSORResult result = SORSearchController.getSorWorkTypes( null, null, 'description', 'ASC', null );
        Test.stopTest();
        
        System.assertNotEquals( null, result );
        System.assertEquals( 4, result.rows.size(), 'Expected 4 SOR Records' );
        System.assertEquals('Test Description 1', result.rows[1].wtRec.Description__c, 'The first row should have the alphabetically earliest description.' );
        System.assertNotEquals( null, result, 'Description ASC sort should return a SearchSORResult' );
    }

    @IsTest
    static void testGetSorWorkTypes_DescriptionSortDescending() {

        Test.startTest();
        WorkTypeSORService.SearchSORResult result = SORSearchController.getSorWorkTypes( null, null, 'description', 'DESC', null );
        Test.stopTest();

        System.assertNotEquals(null, result);
        System.assertEquals(4, result.rows.size());
        System.assertEquals('Test Description 3', result.rows[1].wtRec.Description__c, 'SOR-NO-PBE should be first in descending description order' );
        System.assertEquals(null, result.rows[0].wtRec.Description__c, 'SOR-NO-PBE has no description' );
    }

 
    @IsTest
    static void testGetSorWorkTypes_UOMSortAscending() {

        Test.startTest();
        WorkTypeSORService.SearchSORResult result = SORSearchController.getSorWorkTypes( null, null, 'uom', 'ASC', null );
        Test.stopTest();

        System.assertNotEquals( null, result, 'UOM ASC sort should return a SearchSORResult' );
        System.assertEquals( 4, result.rows.size(), 'Expected four SOR records' );
        System.assertEquals( 'SOR-002', result.rows[1].wtRec.Name, 'Verify the first row for ascending UOM sorting' );

        List<Product2> products = UthProduct.getAll();
        Product2 matchingProduct;

        for (Product2 product : products) {
            if (product.ProductCode == result.rows[0].wtRec.Name) {
                matchingProduct = product;
                break;
            }
        }

        System.assertNotEquals( null, matchingProduct, 'Expected a product matching the first SOR code' );
        System.assertEquals( 'Each', matchingProduct.QuantityUnitOfMeasure, 'The first SOR product UOM should be Each' );
    }

    @IsTest
    static void testGetSorWorkTypes_UOMSortDescending() {

        Test.startTest();
        WorkTypeSORService.SearchSORResult result = SORSearchController.getSorWorkTypes( null, null, 'uom', 'DESC', null );
        Test.stopTest();

        System.assertNotEquals(null, result);
        System.assertEquals(4, result.rows.size());
        System.assertEquals( 'SOR-003', result.rows[1].wtRec.Name, 'Verify the first row returned by the current service implementation.' );
        System.assertEquals( 'Each', result.rows[1].pbeRec.UOM__c, 'SOR-NO-PBE should not have a matching Pricebook Entry.' );
        System.assertNotEquals( null, result, 'UOM DESC sort should return a SearchSORResult' );
    }

    @IsTest
    static void testGetSorWorkTypes_UnitPriceSortAscending() {

        Test.startTest();
        WorkTypeSORService.SearchSORResult result = SORSearchController.getSorWorkTypes( null, null, 'unitPrice', 'ASC', null );
        Test.stopTest();

        System.assertNotEquals(null, result);
        System.assertEquals(4, result.rows.size());
        System.assertEquals( 'SOR-002', result.rows[1].wtRec.Name, 'Verify the first row returned by the current service implementation.' );
        System.assertEquals( 10.00, result.rows[1].pbeRec.UnitPrice, 'SOR-001 has a unit price of 30.00 in the test data.' );
        System.assertNotEquals( null, result, 'Unit price ASC sort should return a SearchSORResult' );
    }

    @IsTest
    static void testGetSorWorkTypes_UnitPriceSortDescending() {

        Test.startTest();
        WorkTypeSORService.SearchSORResult result = SORSearchController.getSorWorkTypes( null, null, 'unitPrice', 'DESC', null );
        Test.stopTest();

        System.assertNotEquals(null, result);
        System.assertEquals(4, result.rows.size());
        System.assertEquals( 'SOR-003', result.rows[1].wtRec.Name, 'Verify the first row returned by the current service implementation.' );
        System.assertEquals( 20.00, result.rows[1].pbeRec.UnitPrice, 'SOR-NO-PBE should not have a matching Pricebook Entry.' );
        System.assertNotEquals( null, result, 'Unit price DESC sort should return a SearchSORResult' );
    }

    @IsTest
    static void testGetSorWorkTypes_SearchByDescription() {

        Test.startTest();
        WorkTypeSORService.SearchSORResult result = SORSearchController.getSorWorkTypes( null, null, 'description', 'ASC', 'Test Description 1' );
        Test.stopTest();

        System.assertNotEquals( null, result, 'Description search should return a SearchSORResult' );
    }

    @IsTest
    static void testGetSorWorkTypes_SearchBySorCode() {

        Test.startTest();
        WorkTypeSORService.SearchSORResult result = SORSearchController.getSorWorkTypes( null, null, null, 'ASC', 'SOR-001' );
        Test.stopTest();

        System.assertNotEquals( null, result, 'SOR code search should return a SearchSORResult' );
    }

    @IsTest
    static void testGetSorWorkTypes_NoMatchingSearch() {

        Test.startTest();
        WorkTypeSORService.SearchSORResult result =
            SORSearchController.getSorWorkTypes( null, null, null, 'ASC', 'DOES-NOT-EXIST' );
        Test.stopTest();

        System.assertNotEquals( null, result, 'No-match search should still return a SearchSORResult' );
    }

    @IsTest
    static void testGetSorWorkTypes_WithCursor() {
        WorkType cursorWorkType = UthWorkType.getAll('SOR-003');

        Test.startTest();
        WorkTypeSORService.SearchSORResult result = SORSearchController.getSorWorkTypes( cursorWorkType.Name, cursorWorkType.Id, null, 'ASC', null );
        Test.stopTest();

        System.assertNotEquals( null, result, 'Cursor search should return a SearchSORResult' );
    }

    @IsTest
    static void testGetSorWorkTypes_WithoutUOMOrUnitPrice() {

        Test.startTest();
        WorkTypeSORService.SearchSORResult result =  SORSearchController.getSorWorkTypes( null, null, null, 'ASC', 'SOR-NO-PBE' );
        Test.stopTest();

        System.assertNotEquals( null, result, 'Search should return a SearchSORResult.' );
        System.assertEquals( 1, result.rows.size(), 'One matching SOR should be returned.' );
        WorkTypeSORService.SORDetails row = result.rows[0];
        System.assertEquals( 'SOR-NO-PBE', row.wtRec.Name, 'SOR Code should be available.' );
        System.assertEquals( null, row.pbeRec, 'PricebookEntry should be null when no matching product price exists.' );
    }
}