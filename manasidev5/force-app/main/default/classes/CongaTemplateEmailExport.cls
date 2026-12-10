public with sharing class CongaTemplateEmailExport {

    public class ExportRow {
        public Id recordId;
        public String name;
        public String key;
        public String ext;
        public String fileName;
        public String fileDownloadUrl;
    }

    public static void sendTemplateReportByEmail() {
        List<ExportRow> results = new List<ExportRow>();

        String baseUrl = 'https://yorkshirehousing--sit.sandbox.my.salesforce.com/';

        List<APXTConga4__Conga_Template__c> templates = [
            SELECT Id, Name, APXTConga4__Key__c,
                (SELECT 
                    ContentDocumentId, 
                    ContentDocument.Title,
                 	ContentDocument.FileExtension,
                    ContentDocument.LatestPublishedVersionId 
                 FROM ContentDocumentLinks 
                 ORDER BY ContentDocument.CreatedDate DESC 
                 LIMIT 1)
            FROM APXTConga4__Conga_Template__c
        ];

        for (APXTConga4__Conga_Template__c template : templates) {
            ExportRow row = new ExportRow();
            row.recordId = template.Id;
            row.name = template.Name;
            row.key = template.APXTConga4__Key__c;
            

            if (!template.ContentDocumentLinks.isEmpty()) {
                ContentDocumentLink link = template.ContentDocumentLinks[0];
                row.fileName = link.ContentDocument.Title;
                row.ext = link.ContentDocument.FileExtension;
                row.fileDownloadUrl = baseUrl +
                    '/sfc/servlet.shepherd/version/download/' +
                    link.ContentDocument.LatestPublishedVersionId;
            }

            results.add(row);
        }

        // Generate CSV string
        String csv = 'Template ID,Name,Key,Ext,File Name,Download URL\n';
        for (ExportRow row : results) {
            csv += '"' + row.recordId + '","' + row.name + '","' + row.ext + '","' + row.key + '","' +
                   (row.fileName != null ? row.fileName : '') + '","' +
                   (row.fileDownloadUrl != null ? row.fileDownloadUrl : '') + '"\n';
        }

        // Create CSV attachment
        Messaging.EmailFileAttachment attachment = new Messaging.EmailFileAttachment();
        attachment.setFileName('CongaTemplatesReport.csv');
        attachment.setBody(Blob.valueOf(csv));
        attachment.setContentType('text/csv');

        // Send the email
        Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
        mail.setToAddresses(new String[] { 'Mohammad.Ramees@Yorkshirehousing.co.uk' });
        mail.setSubject('Conga Template Export with Attached Files');
        mail.setPlainTextBody('Please find attached a report of Conga templates with latest attached files.');
        mail.setFileAttachments(new Messaging.EmailFileAttachment[] { attachment });

        Messaging.sendEmail(new Messaging.SingleEmailMessage[] { mail });
    }
}