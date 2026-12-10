@isTest
private class PopulateServiceTerritoryInSAServiceTest {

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

        WorkType wtRec = UthWorkType.create('WT-01', ServiceTerritoryDecorator.TERRITORYGROUP_ELECTRICAL, 20);
        FSL.GlobalAPIS.addStatusTransition(ServiceAppointmentDecorator.STATUS_NONE, ServiceAppointmentDecorator.STATUS_DISPATCHED);
        FSL.GlobalAPIS.addStatusTransition(ServiceAppointmentDecorator.STATUS_NONE, ServiceAppointmentDecorator.STATUS_SCHEDULED);
        FSL.GlobalAPIS.addStatusTransition(ServiceAppointmentDecorator.STATUS_SCHEDULED, ServiceAppointmentDecorator.STATUS_DISPATCHED);
        FSL.GlobalAPIS.addStatusTransition(ServiceAppointmentDecorator.STATUS_DISPATCHED, ServiceAppointmentDecorator.STATUS_NONE);
        FSL.GlobalAPIS.addStatusTransition(ServiceAppointmentDecorator.STATUS_DISPATCHED, ServiceAppointmentDecorator.STATUS_ACCEPTED);
        UthFieldService.basicSetup();
        TriggerBase.bypass('WorkOrder');
        WorkOrder woRec = UthWorkOrder.create('OR-12345', '3386', 'WT-01', '53.60128', '-1.92219');
        TriggerBase.clearBypass('WorkOrder');
        
        TriggerBase.bypass('ServiceAppointment');
        ServiceAppointment saRec = UthServiceAppointment.create(woRec.Id);
        UthAssignedResource.create(new set<Id>{saRec.Id}, UthServiceResource.getAll()[0].Id); 
        saRec.Status = ServiceAppointmentDecorator.STATUS_DISPATCHED;
        saRec.AssignedOperativeOrchardIdInFS__c = 'T001';
        database.update(saRec, AccessLevel.SYSTEM_MODE);
        TriggerBase.clearBypass('ServiceAppointment');
    }

    @isTest
    static void serviceTerritoryPositive() {

        ServiceAppointment saRec = UthServiceAppointment.getAll()[0];
        saRec.Status = ServiceAppointmentDecorator.STATUS_NONE;
        
        Test.startTest();
        database.update(saRec, AccessLevel.SYSTEM_MODE);
        Test.stopTest();

        Id st01Id;

        for(ServiceTerritory stRec : UthServiceTerritory.getAll()){
            if(stRec.name == 'st01'){
                st01Id = stRec.Id;
            }
        }

        for(WorkOrder woR : UthWorkOrder.getAllWOsWithSAs()){
            system.assertEquals(null, woR.ServiceTerritoryId, 'Service Territory should not be set in WO');
            for(ServiceAppointment saR : woR.ServiceAppointments){
            	system.assertEquals(st01Id, saR.ServiceTerritoryId, 'Service Territory is not set correctly');
        	}
        }

    }

    @isTest
    static void serviceTerritoryNegative() {

        ServiceAppointment saRec = UthServiceAppointment.getAll()[0];
        saRec.Status = ServiceAppointmentDecorator.STATUS_ACCEPTED;
        
        Test.startTest();
        database.update(saRec, AccessLevel.SYSTEM_MODE);
        Test.stopTest();

        Id st01Id;

        for(ServiceTerritory stRec : UthServiceTerritory.getAll()){
            if(stRec.name == 'st01'){
                st01Id = stRec.Id;
            }
        }

        for(WorkOrder woR : UthWorkOrder.getAllWOsWithSAs()){
            system.assertEquals(null, woR.ServiceTerritoryId, 'Service Territory should not be set in WO');
            for(ServiceAppointment saR : woR.ServiceAppointments){
            	system.assertEquals(null, saR.ServiceTerritoryId, 'Service Territory should not be set in SA');
        	}
        }

    }

    @isTest
    static void serviceTerritoryChangeInST() {

        Id st01Id;
        Id st02Id;

        for(ServiceTerritory stRec : UthServiceTerritory.getAll()){
            if(stRec.name == 'st01'){
                st01Id = stRec.Id;
            }
            if(stRec.name == 'st02'){
                st02Id = stRec.Id;
            }
        }

        TriggerBase.bypass('WorkOrder');
        WorkOrder woRec = UthWorkOrder.create('OR-123456', '3386', 'WT-01', '53.60128', '-1.92219');
        woRec.ServiceTerritoryId = st01Id;
        database.update(woRec, AccessLevel.SYSTEM_MODE);
        TriggerBase.clearBypass('WorkOrder');
        
        TriggerBase.bypass('ServiceAppointment');
        ServiceAppointment saRec = UthServiceAppointment.create(woRec.Id);
        UthAssignedResource.create(new set<Id>{saRec.Id}, UthServiceResource.getAll()[0].Id); 
        saRec.Status = ServiceAppointmentDecorator.STATUS_DISPATCHED;
        saRec.AssignedOperativeOrchardIdInFS__c = 'T001';
        saRec.ServiceTerritoryId = st02Id;
        database.update(saRec, AccessLevel.SYSTEM_MODE);
        TriggerBase.clearBypass('ServiceAppointment');

        ServiceAppointment saRecToUpdate = new ServiceAppointment();
        saRecToUpdate.Status = ServiceAppointmentDecorator.STATUS_NONE;
        saRecToUpdate.Id = saRec.Id;
        
        Test.startTest();
        database.update(saRecToUpdate, AccessLevel.SYSTEM_MODE);
        Test.stopTest();

        for(WorkOrder woR : UthWorkOrder.getAllWOsWithSAs()){
            if(woR.Id == woRec.Id){
                for(ServiceAppointment saR : woR.ServiceAppointments){
                    system.assertEquals(st01Id, saR.ServiceTerritoryId, 'Service Territory is not set correctly');
                }
            }
        }

    }

    
}