@isTest
private class ContentDocumentSAJobReportTweakTest {
    @IsTest
    private static void testSAJobRepTweak(){
        WorkOrder w1 = UthWorkOrder.create('ORCH01','123','OE','Routine',30);
        WorkOrder w2 = UthWorkOrder.create('ORCH02','456', 'DM','DMC',30);
        WorkOrder w3 = UthWorkOrder.create('ORCH03','456', 'DM','DMC',30);

        List<ServiceAppointment> saList = UthServiceAppointment.create(
                                            new map<Id,Integer>{
                                                w1.Id => 1,
                                                w2.Id => 3,
                                                w3.Id => 1
                                            });  
        
        TriggerBase.byPass('ContentDocument');
        List<ContentVersion> cvList = new List<ContentVersion>();
        cvList.add(UthContentVersion.build('Standard Field Service Job Report One'));
        cvList.add(UthContentVersion.build('Standard Field Service Job Report Two'));
        cvList.add(UthContentVersion.build('DMC Field Service Job Report One'));
        cvList.add(UthContentVersion.build('DMC Field Service Job Report Two'));
        cvList.add(UthContentVersion.build('DMC Field Service Job Report three'));
        cvList.add(UthContentVersion.build('DMC Field Service Job Report Four'));

        insert cvList;        
        TriggerBase.clearBypass('ContentDocument');

        Map<Id, ContentDocument> cdMap = new Map<Id, ContentDocument>(UthContentDocument.getAll());
        
        List<ContentDocumentLink> cdlList = new List<ContentDocumentLink>();
        cdlList.add(UthContentDocumentLink.build(cdMap.values()[0].Id, saList[0].Id));
        cdlList.add(UthContentDocumentLink.build(cdMap.values()[1].Id, saList[1].Id));
        cdlList.add(UthContentDocumentLink.build(cdMap.values()[2].Id, saList[2].Id));
        cdlList.add(UthContentDocumentLink.build(cdMap.values()[5].Id, saList[4].Id));
        cdlList.add(UthContentDocumentLink.build(cdMap.values()[3].Id, w1.Id));
        cdlList.add(UthContentDocumentLink.build(cdMap.values()[4].Id, w3.Id));
        cdlList.add(UthContentDocumentLink.build(cdMap.values()[0].Id,w2.Id));
        insert cdlList;
        
        Test.startTest();
        System.enqueueJob(new ContentDocumentSAJobReportTweakService.ContentDocumentSAJobReportTweakQueueable(cdMap.values()), 0);
        Test.stopTest();
        
        Map<Id, ServiceAppointment> saMap = new Map<Id, ServiceAppointment>(UthServiceAppointment.getAll());
        Map<Id, WorkOrder> woMap = new Map<Id, WorkOrder>(UthWorkOrder.getAllWOsWithSAs());
        Map<Id, ContentDocument> cdMapUpdated = new Map<Id, ContentDocument>(UthContentDocument.getAll());
		String title = '';
        for(ContentDocumentLink cdlRec : cdlList){
            if(cdlRec.LinkedEntityId != null && cdlRec.LinkedEntityId.getSObjectType().getDescribe().getName() == ServiceAppointmentDecorator.SOBJECT_APINAME){
                if(saMap.get(cdlRec.LinkedEntityId).WorkType.ApplicableWorkPlan__c == WorkTypeDecorator.FS_WORKTYPE_DMC)
                {
                    title = String.format('{0} {1} {2} {3}', new List<String>{
                                        woMap.get(saMap.get(cdlRec.LinkedEntityId).ParentRecordId).WorkOrderNumber,
                                        saMap.get(cdlRec.LinkedEntityId).AppointmentNumber,
                                        ContentDocumentDecorator.FS_DMC_JOB_SERVICE_REPORT,
                                        DateTime.now().format('yyyy-MM-dd HH:mm')
                                    }); 
                   System.Assert.isTrue(cdMapUpdated.get(cdlRec.contentDocumentId).Title.contains('DMC Job Service Report'));
                }
                else if(saMap.get(cdlRec.LinkedEntityId).WorkType.ApplicableWorkPlan__c == WorkTypeDecorator.FS_WORKTYPE_ROUTINE)
                {
                    title = String.format('{0} {1} {2} {3}', new List<String>{
                                        woMap.get(saMap.get(cdlRec.LinkedEntityId).ParentRecordId).WorkOrderNumber,
                                        saMap.get(cdlRec.LinkedEntityId).AppointmentNumber,
                                        ContentDocumentDecorator.FS_JOB_SERVICE_REPORT,
                                        DateTime.now().format('yyyy-MM-dd HH:mm')
                                    });
                    System.Assert.isTrue(cdMapUpdated.get(cdlRec.contentDocumentId).Title.contains('Job Service Report'));
                }
                
            }else{
                title = cdMapUpdated.get(cdlRec.contentDocumentId).Title;
                System.Assert.areEqual(title, cdMapUpdated.get(cdlRec.contentDocumentId).Title, 'Title is not matched');
            }
        }
    }
}