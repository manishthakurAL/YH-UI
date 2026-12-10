@isTest
public with sharing class UthAsyncApexJob {

    public static List<AsyncApexJob> getJob(String jobType){
        return [SELECT Id, Status, JobType 
                    FROM AsyncApexJob 
                    WHERE JobType = :jobType
                    ORDER BY CreatedDate DESC LIMIT 1];
    }
}