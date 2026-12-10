@isTest
public with sharing class UthProduct {
    public static  Product2 create () {
        Product2 product = new Product2(
            Name = 'Test Widget',
            ProductCode = 'TW-001',
            IsActive = true
        );
        insert product;
        return product;
    }

    public static List<Product2> getAll(){
        return Database.query('SELECT '+
            String.join(new List<String>(Product2.getSObjectType().getDescribe().fields.getMap().keySet()), ',') +' FROM Product2 ');
    }

    public static List<Product2> buildProductList( Integer count, String productCodePrefix, String uom ) {
        List<Product2> result = new List<Product2>();
        for (Integer i = 1; i <= count; i++) {
            String numberValue = String.valueOf(i).leftPad(3, '0');
            result.add( new Product2( Name = 'Test Product ' + numberValue, ProductCode = productCodePrefix + numberValue, QuantityUnitOfMeasure = uom, IsActive = true ) );
        }
        return result;
    }

    public static List<Product2> createProductList( Integer count, String productCodePrefix, String uom ) {
        List<Product2> result = buildProductList( count, productCodePrefix, uom );
        insert result;
        return result;
    }
}