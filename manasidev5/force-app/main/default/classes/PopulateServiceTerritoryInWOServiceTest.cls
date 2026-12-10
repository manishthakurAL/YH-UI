@isTest
private class PopulateServiceTerritoryInWOServiceTest {

    @TestSetup
    static void setupData() {

        YH_Property__c propRec01 = UthProperty.buildPropertyWithAddress('Bradford', null, 'E08000032', null, null, 'Huddersfield', 'HD7 6EL');
        propRec01.YH_OrchardPropertyReferenceNumberOPRN__c = '3386';
        insert propRec01;

        OperatingHours opHRec = UthOperatingHours.create('OperatingHourOne');

        ServiceTerritory stRec01 = UthServiceTerritory.create('st01', ServiceTerritoryDecorator.TERRITORYGROUP_ELECTRICAL, opHRec.Id);
        ServiceTerritory stRec02 = UthServiceTerritory.create('st02', ServiceTerritoryDecorator.TERRITORYGROUP_DMC, opHRec.Id);

        FSL__Polygon__c polygonRec01 = UthPolygon.create(stRec01.Id, ServiceTerritoryDecorator.TERRITORYGROUP_ELECTRICAL, UthPolygon.kml01);
        FSL__Polygon__c polygonRec02 = UthPolygon.create(stRec02.Id, ServiceTerritoryDecorator.TERRITORYGROUP_DMC, UthPolygon.kml01);
    }

    @isTest
    static void serviceTerritoryPositive() {

        WorkType wtRec = UthWorkType.create('WT-01', ServiceTerritoryDecorator.TERRITORYGROUP_ELECTRICAL, 20);
        
        WorkOrder woRec = UthWorkOrder.create('OR-12345', '3386', 'WT-01');

        woRec.latitude = double.valueOf(53.60128);
        woRec.longitude = double.valueOf(-1.92219);
        Test.startTest();
        update woRec;
        Test.stopTest();

        Id st01Id;

        for(ServiceTerritory stRec : UthServiceTerritory.getAll()){
            if(stRec.name == 'st01'){
                st01Id = stRec.Id;
            }
        }

        for(WorkOrder woR : UthWorkOrder.getAllWOsWithSAs()){
            system.assertEquals(st01Id, woR.ServiceTerritoryId, 'Service Territory is not set correctly');
        }

    }

    @isTest
    static void serviceTerritoryPositiveBulkified() {

        WorkType wtRec1 = UthWorkType.create('WT-01', ServiceTerritoryDecorator.TERRITORYGROUP_ELECTRICAL, 20);
        WorkType wtRec2 = UthWorkType.create('WT-02', ServiceTerritoryDecorator.TERRITORYGROUP_DMC, 20);
        
        List<WorkOrder> woList = new List<WorkOrder>();
        woList.add(UthWorkOrder.create('OR-12345', '3386', 'WT-01'));
        woList.add(UthWorkOrder.create('OR-01234', '3386', 'WT-02'));

        for(WorkOrder wo : woList){
            wo.latitude = double.valueOf(53.60128);
            wo.longitude = double.valueOf(-1.92219);
        }

        Test.startTest();
        update woList;
        Test.stopTest();

        Id st01Id;
        Id st02Id;

        for(ServiceTerritory stRec : UthServiceTerritory.getAll()){
            if(stRec.name == 'st01'){
                st01Id = stRec.Id;
            }else if(stRec.name == 'st02'){
                st02Id = stRec.Id;

            }
        }

        for(WorkOrder woR : UthWorkOrder.getAllWOsWithSAs()){
            if(woR.OrchardJobNumber__c == 'OR-12345'){
                system.assertEquals(st01Id, woR.ServiceTerritoryId, 'Service Territory is not set correctly');
            }else if(woR.OrchardJobNumber__c == 'OR-01234'){
                system.assertEquals(st02Id, woR.ServiceTerritoryId, 'Service Territory is not set correctly');
            }
        }

    }

    @isTest
    static void serviceTerritoryNegative() {

        WorkType wtRec1 = UthWorkType.create('WT-01', ServiceTerritoryDecorator.TERRITORYGROUP_ELECTRICAL, 20);
        WorkType wtRec2 = UthWorkType.create('WT-02', ServiceTerritoryDecorator.TERRITORYGROUP_DMC, 20);
        
        List<WorkOrder> woList = new List<WorkOrder>();
        woList.add(UthWorkOrder.create('OR-12345', '3386', 'WT-01'));
        woList.add(UthWorkOrder.create('OR-01234', '3386', 'WT-02'));

        for(WorkOrder wo : woList){
            wo.latitude = double.valueOf(65.60128);
            wo.longitude = double.valueOf(-1.92219);
        }

        Test.startTest();
        update woList;
        Test.stopTest();

        Id st01Id;
        Id st02Id;

        for(ServiceTerritory stRec : UthServiceTerritory.getAll()){
            if(stRec.name == 'st01'){
                st01Id = stRec.Id;
            }else if(stRec.name == 'st02'){
                st02Id = stRec.Id;

            }
        }

        for(WorkOrder woR : UthWorkOrder.getAllWOsWithSAs()){
            if(woR.OrchardJobNumber__c == 'OR-12345'){
                system.assertEquals(null, woR.ServiceTerritoryId, 'Service Territory should not be set');
            }else if(woR.OrchardJobNumber__c == 'OR-01234'){
                system.assertEquals(null, woR.ServiceTerritoryId, 'Service Territory should not be set');
            }
        }

    }

    @isTest
    static void serviceTerritoryMixed() {

        WorkType wtRec1 = UthWorkType.create('WT-01', ServiceTerritoryDecorator.TERRITORYGROUP_ELECTRICAL, 20);
        WorkType wtRec2 = UthWorkType.create('WT-02', ServiceTerritoryDecorator.TERRITORYGROUP_DMC, 20);
        
        List<WorkOrder> woList = new List<WorkOrder>();
        woList.add(UthWorkOrder.create('OR-12345', '3386', 'WT-01'));
        woList.add(UthWorkOrder.create('OR-01234', '3386', 'WT-02'));

        for(WorkOrder wo : woList){
            if(wo.OrchardJobNumber__c == 'OR-12345'){
                wo.latitude = double.valueOf(53.60128);
                wo.longitude = double.valueOf(-1.92219);
            }else{
                wo.latitude = double.valueOf(65.60128);
                wo.longitude = double.valueOf(-1.92219);
            }
        }

        Test.startTest();
        update woList;
        Test.stopTest();

        Id st01Id;
        Id st02Id;

        for(ServiceTerritory stRec : UthServiceTerritory.getAll()){
            if(stRec.name == 'st01'){
                st01Id = stRec.Id;
            }else if(stRec.name == 'st02'){
                st02Id = stRec.Id;
            }
        }

        for(WorkOrder woR : UthWorkOrder.getAllWOsWithSAs()){
            if(woR.OrchardJobNumber__c == 'OR-12345'){
                system.assertEquals(st01Id, woR.ServiceTerritoryId, 'Service Territory is not set correctly');
            }else if(woR.OrchardJobNumber__c == 'OR-01234'){
                system.assertEquals(null, woR.ServiceTerritoryId, 'Service Territory should not be set');
            }
        }

    }

    

    @isTest
    static void serviceTerritoryLatLongNotPopulated() {

        WorkType wtRec1 = UthWorkType.create('WT-01', ServiceTerritoryDecorator.TERRITORYGROUP_ELECTRICAL, 20);
        WorkType wtRec2 = UthWorkType.create('WT-02', ServiceTerritoryDecorator.TERRITORYGROUP_DMC, 20);
        
        List<WorkOrder> woList = new List<WorkOrder>();
        woList.add(UthWorkOrder.create('OR-12345', '3386', 'WT-01'));
        woList.add(UthWorkOrder.create('OR-01234', '3386', 'WT-02'));

        for(WorkOrder wo : woList){
            wo.latitude = null;
            wo.longitude = null;
        }

        Test.startTest();
        update woList;
        Test.stopTest();

        Id st01Id;
        Id st02Id;

        for(ServiceTerritory stRec : UthServiceTerritory.getAll()){
            if(stRec.name == 'st01'){
                st01Id = stRec.Id;
            }else if(stRec.name == 'st02'){
                st02Id = stRec.Id;

            }
        }

        for(WorkOrder woR : UthWorkOrder.getAllWOsWithSAs()){
            if(woR.OrchardJobNumber__c == 'OR-12345'){
                system.assertEquals(null, woR.ServiceTerritoryId, 'Service Territory should not be set');
            }else if(woR.OrchardJobNumber__c == 'OR-01234'){
                system.assertEquals(null, woR.ServiceTerritoryId, 'Service Territory should not be set');
            }
        }

    }

    

    @isTest
    static void serviceTerritoryLatLongRemoved() {

        WorkType wtRec1 = UthWorkType.create('WT-01', ServiceTerritoryDecorator.TERRITORYGROUP_ELECTRICAL, 20);
        WorkType wtRec2 = UthWorkType.create('WT-02', ServiceTerritoryDecorator.TERRITORYGROUP_DMC, 20);
        
        List<WorkOrder> woList = new List<WorkOrder>();
        woList.add(UthWorkOrder.create('OR-12345', '3386', 'WT-01'));
        woList.add(UthWorkOrder.create('OR-01234', '3386', 'WT-02'));
        
        for(WorkOrder wo : woList){
            wo.latitude = double.valueOf(53.60128);
            wo.longitude = double.valueOf(-1.92219);
        }
        update woList;
        
        for(WorkOrder wo : woList){
            wo.latitude = null;
            wo.longitude = null;
        }

        Test.startTest();
        update woList;
        Test.stopTest();

        Id st01Id;
        Id st02Id;

        for(ServiceTerritory stRec : UthServiceTerritory.getAll()){
            if(stRec.name == 'st01'){
                st01Id = stRec.Id;
            }else if(stRec.name == 'st02'){
                st02Id = stRec.Id;

            }
        }

        for(WorkOrder woR : UthWorkOrder.getAllWOsWithSAs()){
            if(woR.OrchardJobNumber__c == 'OR-12345'){
                system.assertEquals(null, woR.ServiceTerritoryId, 'Service Territory should not be set');
            }else if(woR.OrchardJobNumber__c == 'OR-01234'){
                system.assertEquals(null, woR.ServiceTerritoryId, 'Service Territory should not be set');
            }
        }

    }
    
    @isTest
    static void serviceTerritoryWorkTypeRemoved() {

        WorkType wtRec1 = UthWorkType.create('WT-01', ServiceTerritoryDecorator.TERRITORYGROUP_ELECTRICAL, 20);
        WorkType wtRec2 = UthWorkType.create('WT-02', ServiceTerritoryDecorator.TERRITORYGROUP_DMC, 20);
        
        List<WorkOrder> woList = new List<WorkOrder>();
        woList.add(UthWorkOrder.create('OR-12345', '3386', 'WT-01'));
        woList.add(UthWorkOrder.create('OR-01234', '3386', 'WT-02'));

        for(WorkOrder wo : woList){
            wo.latitude = double.valueOf(53.60128);
            wo.longitude = double.valueOf(-1.92219);
        }
        update woList;
        
        for(WorkOrder wo : woList){
            wo.WorkTypeId = null;
        }

        Test.startTest();
        update woList;
        Test.stopTest();

        Id st01Id;
        Id st02Id;

        for(ServiceTerritory stRec : UthServiceTerritory.getAll()){
            if(stRec.name == 'st01'){
                st01Id = stRec.Id;
            }else if(stRec.name == 'st02'){
                st02Id = stRec.Id;

            }
        }

        for(WorkOrder woR : UthWorkOrder.getAllWOsWithSAs()){
            if(woR.OrchardJobNumber__c == 'OR-12345'){
                system.assertEquals(null, woR.ServiceTerritoryId, 'Service Territory is not set correctly');
            }else if(woR.OrchardJobNumber__c == 'OR-01234'){
                system.assertEquals(null, woR.ServiceTerritoryId, 'Service Territory is not set correctly');
            }
        }

    }


}