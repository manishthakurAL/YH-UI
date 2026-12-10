public with sharing class SObjectRecordChangeDetectorWorkOrderImpl extends SObjectRecordChangeDetector {
    private List<String> woStatusChangesToSynch = new List<String>{WorkOrderDecorator.STATUS_COMPLETED, 
                    WorkOrderDecorator.STATUS_NOTCOMPLETED, WorkOrderDecorator.STATUS_CANCELED, WorkOrderDecorator.STATUS_CLOSED};
    

    private Set<String> orchardToSFDataPoints {
        get{
            if(this.orchardToSFDataPoints == null){
                this.orchardToSFDataPoints = new Set<String>{
                    WorkOrderDecorator.ACCESS_FIELD, WorkOrderDecorator.JOB_PHONE_NUMBER_FIELD, WorkOrderDecorator.SUBJECT_FIELD, WorkOrderDecorator.JOB_LOCATION_FIELD, WorkOrderDecorator.MAIN_TRADE_FIELD, WorkOrderDecorator.PRIORITY_FROM_ORCHARD_FIELD,
                    WorkOrderDecorator.EXPENSE_TYPE_CODE_FROM_ORCHARD_FIELD, WorkOrderDecorator.EXPENSE_TYPE_FROM_ORCHARD_FIELD, WorkOrderDecorator.PRIORITY_CODE_FROM_ORCHARD_FIELD,
                    WorkOrderDecorator.CONTRACTOR_CODE_FROM_ORCHARD_FIELD, WorkOrderDecorator.CONTRACTOR_FIELD, WorkOrderDecorator.OVERALL_TARGET_DATE_FROM_ORCHARD_FIELD,
                    WorkOrderDecorator.PROPERTY_NUMBER_FIELD, WorkOrderDecorator.REPORTED_BY_FIELD, WorkOrderDecorator.REPORTED_DATE_FIELD,
                    WorkOrderDecorator.JOB_UDC_FIELD};
            }
            return this.orchardToSFDataPoints;
        }
        set;
    }

    public override void identifyChanges(Sobject newRecord, Sobject oldRecord){
            SObjectChangeDetectionSettingService sObjChngeDetectionSvc = new SObjectChangeDetectionSettingService(
                                                                                String.valueOf(newRecord.getSObjectType()));
            if(sObjChngeDetectionSvc.sObjectFieldChangeDetectionSettings != null){
                for(SObjectFieldChangeDetectionSetting__mdt fieldChngDetSetting: 
                                            sObjChngeDetectionSvc.sObjectFieldChangeDetectionSettings){
                    Boolean hasChanges = false;
                    String woNewtatus;
                    String woOldStatus;
                    String newSynchDirection = (String) newRecord.get(SObjectRecordChangeDetectorDecorator.LAST_SYNCH_DIRECTION);
                    if(oldRecord == null || 
                            newRecord.get(fieldChngDetSetting.FieldAPIName__c) != oldRecord.get(fieldChngDetSetting.FieldAPIName__c)){
                        if(fieldChngDetSetting.FieldAPIName__c == SObjectRecordChangeDetectorDecorator.WORK_ORDER_STATUS_FIELD){
                            woNewtatus = (String)newRecord.get(fieldChngDetSetting.FieldAPIName__c);
                            woOldStatus = (String)(oldRecord?.get(fieldChngDetSetting.FieldAPIName__c));
                            if( newSynchDirection == null ){
                                if( woStatusChangesToSynch.contains(woNewtatus)){
                                    hasChanges = true;
                                }  
                            }
                            else if(newSynchDirection == SobjectRecordChangeDetectorDecorator.LAST_SYNCH_DIRECTION_EXTERNAL_TO_SF 
                                    && oldRecord != null 
                                    && woNewtatus == WorkOrderDecorator.STATUS_NEW
                                    && woOldStatus == WorkOrderDecorator.STATUS_COMPLETED
                                    && oldRecord.get(SobjectRecordChangeDetectorDecorator.INTEGRATION_STATUS_FIELD) ==
                                                SobjectRecordChangeDetectorDecorator.INTEGRATION_STATUS_READY){
                                    carryFurtherChecksForStatusChange(oldRecord, newRecord);
                            } 
                        }else if(fieldChngDetSetting.FieldAPIName__c == WorkOrderDecorator.JOB_ISSUED_STATUS_FIELD){
                            if( oldRecord  != null 
                                && (String)newRecord.get(fieldChngDetSetting.FieldAPIName__c) != (String)oldRecord.get(fieldChngDetSetting.FieldAPIName__c)
                                && String.isBlank((String)newRecord.get(WorkOrderDecorator.ORCHARD_JOB_NUMBER_FIELD)) 
                                && (String)newRecord.get(fieldChngDetSetting.FieldAPIName__c) == WorkOrderDecorator.JOB_STATUS_ISSUED){
                                hasChanges = true;
                            }
                        }
                        else if(newSynchDirection == null){
                            hasChanges = true;
                        }
                    }
                    if(hasChanges){
                        this.setIntegrationStatusOnRecord(newRecord, oldRecord);
                        break;
                    }  
                }      
            }
    }
    

    private void carryFurtherChecksForStatusChange(Sobject oldRecord, Sobject newRecord){
        if(newRecord.get(SobjectRecordChangeDetectorDecorator.INTEGRATION_STATUS_FIELD) == SobjectRecordChangeDetectorDecorator.INTEGRATION_STATUS_SYNCHED){
            Boolean hasOtherChanges = false;
            for(String aField : orchardToSFDataPoints){
                if(oldRecord.get(aField) != newRecord.get(aField)){
                    hasOtherChanges = true;
                    break;
                }
            }
            if( !hasOtherChanges){
                newRecord.put(SObjectRecordChangeDetectorDecorator.WORK_ORDER_STATUS_FIELD, WorkOrderDecorator.STATUS_COMPLETED);
                newRecord.put(SObjectRecordChangeDetectorDecorator.LAST_SF_INT_STATUS_TS_IN_MS_FIELD, (Decimal)System.currentTimeMillis());
            }
        }
    }
    public override void setCreatedInSystemOnInsert(Sobject newRecord){
        this.setCreatedInSystem(newRecord);
        if(newRecord.get(SObjectRecordChangeDetectorDecorator.CREATED_IN_SYSTEM) == SObjectRecordChangeDetectorDecorator.CREATED_IN_SYSTEM_SALESFORCE){
            newRecord.put(WorkOrderDecorator.JOB_ISSUED_STATUS_FIELD, WorkOrderDecorator.JOB_STATUS_NOT_ISSUED);
        }else if(newRecord.get(SObjectRecordChangeDetectorDecorator.CREATED_IN_SYSTEM) == SObjectRecordChangeDetectorDecorator.CREATED_IN_SYSTEM_ORCHARD){
            newRecord.put(WorkOrderDecorator.JOB_ISSUED_STATUS_FIELD, WorkOrderDecorator.JOB_STATUS_ISSUED);
        }
    }

    public override void syncIntegrationStatus(Sobject newRecord, Sobject oldRecord){
        this.syncIntegrationStatusOnUpdate(newRecord, oldRecord);
        this.syncIntegrationStatusOnClaimedSynch(newRecord, oldRecord);
    }

    private void syncIntegrationStatusOnClaimedSynch(Sobject newRecord, Sobject oldRecord){
        if(oldRecord != null && 
                newRecord.get(SObjectRecordChangeDetectorDecorator.LAST_SYNCH_DIRECTION) ==
                                SObjectRecordChangeDetectorDecorator.LAST_SYNCH_DIRECTION_SF_TO_EXTERNAL_ASYNC_CLAIMED && 
                newRecord.get(SobjectRecordChangeDetectorDecorator.INTEGRATION_STATUS_FIELD) ==
                                SobjectRecordChangeDetectorDecorator.INTEGRATION_STATUS_SYNCHED && 
                isOrchardJobNumberSaved(newRecord, oldRecord)
                && woStatusChangesToSynch.contains((String)newRecord.get(SObjectRecordChangeDetectorDecorator.WORK_ORDER_STATUS_FIELD))
            ){
                newRecord.put(SobjectRecordChangeDetectorDecorator.INTEGRATION_STATUS_FIELD,
                                SobjectRecordChangeDetectorDecorator.INTEGRATION_STATUS_READY);
                newRecord.put(SobjectRecordChangeDetectorDecorator.LAST_SF_INT_STATUS_TS_IN_MS_FIELD, (Decimal)System.currentTimeMillis());
        }
    }

    private Boolean isOrchardJobNumberSaved(Sobject newRecord, Sobject oldRecord){
        String newJobNumber = (String)newRecord.get(WorkOrderDecorator.ORCHARD_JOB_NUMBER_FIELD);
        return String.isNotBlank(newJobNumber)
                && newJobNumber != (String)oldRecord.get(WorkOrderDecorator.ORCHARD_JOB_NUMBER_FIELD);
    }

    public override void clearLastSynchDirectionOnRecord(Sobject newRecord){
        this.clearLastSynchDirection(newRecord);
    }
}