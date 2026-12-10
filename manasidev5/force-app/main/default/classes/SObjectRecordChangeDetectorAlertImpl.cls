public with sharing class SObjectRecordChangeDetectorAlertImpl extends SObjectRecordChangeDetector{
   public override void identifyChanges(Sobject newRecord, Sobject oldRecord){
            SObjectChangeDetectionSettingService sObjChngeDetectionSvc = new SObjectChangeDetectionSettingService(
            String.valueOf(newRecord.getSObjectType()).removeEnd('__c'));
            String newSynchDirection = (String) newRecord.get(SObjectRecordChangeDetectorDecorator.LAST_SYNCH_DIRECTION);
            if( newSynchDirection == null ){     
                    if(sObjChngeDetectionSvc.sObjectFieldChangeDetectionSettings != null){
                
                        for(SObjectFieldChangeDetectionSetting__mdt fieldChngDetSetting: 
                                                    sObjChngeDetectionSvc.sObjectFieldChangeDetectionSettings){
                            Boolean hasChanges = false;
                            if(oldRecord == null ||newRecord.get(fieldChngDetSetting.FieldAPIName__c) != oldRecord.get(fieldChngDetSetting.FieldAPIName__c)){
                                if(fieldChngDetSetting.FieldAPIName__c == AlertDecorator.IS_ACTIVE_VALUE){
                                    Boolean oldIsActiveValue = (Boolean)oldRecord?.get(AlertDecorator.IS_ACTIVE_VALUE);
                                    Boolean newIsActiveValue = (Boolean)newRecord.get(AlertDecorator.IS_ACTIVE_VALUE);
                                    Boolean isHazardAwaabsLawHouseholdVulnerabilities = new AlertService((Alert__c)newRecord).canSynchWithOrchard();
                                    if(isHazardAwaabsLawHouseholdVulnerabilities){           
                                        if(oldRecord == null && newIsActiveValue == true){
                                                hasChanges = true;
                                        }
                                        if(oldRecord != null && oldIsActiveValue != newIsActiveValue){
                                                hasChanges = true;
                                        }
                                        
                                        if(hasChanges){
                                            this.setIntegrationStatusOnRecord(newRecord, oldRecord);
                                            break;
                                        }  
                                    }
                                }
                            }
                        }    
                    }  
                }
    }
    
    public override void setCreatedInSystemOnInsert(Sobject newRecord){
        this.setCreatedInSystemOnInsert(newRecord);
    }

    public override void syncIntegrationStatus(Sobject newRecord, Sobject oldRecord){
        this.syncIntegrationStatusOnUpdate(newRecord, oldRecord);
    }

    public override void clearLastSynchDirectionOnRecord(Sobject newRecord){
        this.clearLastSynchDirection(newRecord);
    }
}